#!/usr/bin/env python3

# Copyright 2025 The Kubernetes Authors.
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#     http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.

"""
Standalone conformance table generator.

Generates the same conformance comparison markdown tables as
hack/mkdocs-generate-conformance.py, but without requiring the mkdocs
plugin framework. Outputs markdown files to a specified directory.

Usage:
    python3 hack/generate-conformance-tables.py [--output-dir site-src/implementations]
"""

import argparse
import glob
import os
import re
import sys
from fnmatch import fnmatch
from io import StringIO

import semver
import yaml

try:
    import pandas
except ImportError:
    print("Error: pandas is required. Install with: pip install pandas tabulate", file=sys.stderr)
    sys.exit(1)


def process_feature_name(feature):
    """
    Process feature names by splitting camelCase into space-separated words.
    """
    words = re.findall(r'HTTPRoute|[A-Z]+(?=[A-Z][a-z])|[A-Z][a-z]+|[A-Z\d]+', feature)
    return ' '.join(words)


def load_yaml(name):
    with open(name, 'r') as file:
        return yaml.safe_load(file)


def get_conformance_paths():
    path_template = "conformance/reports/*/"
    versions = sorted(glob.glob(path_template, recursive=True))
    paths = set()
    for v in versions:
        paths.add(v + "**")
    return sorted(list(paths))


def get_yaml(conf_path):
    yamls = []
    for p in glob.glob(conf_path, recursive=True):
        if fnmatch(p, "*.yaml"):
            x = load_yaml(p)
            if 'profiles' in x:
                profiles = pandas.json_normalize(
                    x, record_path=['profiles'], meta=["mode", "implementation"], errors='ignore')
                implementation = pandas.json_normalize(profiles.implementation)
                yamls.append(pandas.concat([implementation, profiles], axis=1))
    if not yamls:
        return pandas.DataFrame()
    return pandas.concat(yamls)


def generate_profiles_report(reports, route, version):
    http_reports = reports.loc[reports["name"] == route]
    http_reports.set_index('organization')
    http_reports.sort_values(['organization', 'version'], inplace=True)

    http_table = pandas.DataFrame(columns=http_reports['organization'])
    http_table = http_reports[['organization', 'project',
                               'version', 'mode', 'core.result', 'extended.supportedFeatures']].T
    http_table.columns = http_table.iloc[0]
    http_table = http_table[1:].T

    for row in http_table.itertuples():
        if row._4 == "success":
            http_table.loc[(row.Index, 'core.result')] = ':white_check_mark:'
        else:
            http_table.loc[(row.Index, 'core.result')] = ':x:'

        if type(row._5) is list:
            for feat in row._5:
                processed_feat = process_feature_name(feat)
                http_table.loc[(http_table.index == row.Index) &
                               (http_table['project'] == row.project) &
                               (http_table['version'] == row.version) &
                               (http_table['mode'] == row.mode), processed_feat] = ':white_check_mark:'

    http_table = http_table.fillna(':x:')
    http_table = http_table.drop(['extended.supportedFeatures'], axis=1)
    http_table = http_table.rename(
        columns={"project": "Project", "version": "Version", "mode": "Mode", "core.result": "Core"})

    if semver.compare(version.removeprefix('v'), '1.4.0') < 0:
        http_table = http_table.drop(columns=["Core"])
    if version == 'v1.0.0':
        http_table = http_table.drop(columns=["Mode"])
    return http_table


DESC = """
The following tables are populated from the conformance reports [uploaded by project implementations](https://github.com/kubernetes-sigs/gateway-api/tree/main/conformance/reports). They are separated into the extended features that each project supports listed in their reports.
Implementations only appear in this page if they pass Core conformance for the resource type, and the features listed should be Extended features. Implementations that submit conformance reports with skipped tests won't appear in the tables.
"""

WARNING_TEXT = """
???+ warning

    This page is under active development and is not in its final form,
    especially for the project name and the names of the features.
    However, as it is based on submitted conformance reports, the information is correct.
"""


def generate_conformance_table(reports, curr_version):
    import warnings
    with warnings.catch_warnings():
        warnings.simplefilter("ignore")
        pandas.options.mode.copy_on_write = True

    gateway_tls_table = pandas.DataFrame()
    gateway_grpc_table = pandas.DataFrame()

    if curr_version != 'v1.0.0':
        gateway_http_table = generate_profiles_report(reports, 'GATEWAY-HTTP', curr_version)
        gateway_grpc_table = generate_profiles_report(reports, 'GATEWAY-GRPC', curr_version)
        gateway_grpc_table = gateway_grpc_table.rename_axis('Organization')
        gateway_tls_table = generate_profiles_report(reports, 'GATEWAY-TLS', curr_version)
        gateway_tls_table = gateway_tls_table.rename_axis('Organization')
        mesh_http_table = generate_profiles_report(reports, 'MESH-HTTP', curr_version)
    else:
        gateway_http_table = generate_profiles_report(reports, "HTTP", curr_version)
        mesh_http_table = generate_profiles_report(reports, "MESH", curr_version)

    gateway_http_table = gateway_http_table.rename_axis('Organization')
    mesh_http_table = mesh_http_table.rename_axis('Organization')

    entries = gateway_http_table.nunique()
    if entries.Project < 3:
        return None

    f = StringIO()
    f.write(DESC)
    f.write("\n\n")
    f.write(WARNING_TEXT)
    f.write("\n\n")
    f.write("## Gateway Profile\n\n")
    f.write("### HTTPRoute\n\n")
    f.write(gateway_http_table.to_markdown() + '\n\n')

    if curr_version != 'v1.0.0':
        f.write('### GRPCRoute\n\n')
        f.write(gateway_grpc_table.to_markdown() + '\n\n')
        f.write('### TLSRoute\n\n')
        f.write(gateway_tls_table.to_markdown() + '\n\n')

    f.write("## Mesh Profile\n\n")
    f.write("### HTTPRoute\n\n")
    f.write(mesh_http_table.to_markdown())

    return f.getvalue()


def main():
    parser = argparse.ArgumentParser(description='Generate conformance comparison tables as markdown')
    parser.add_argument('--output-dir', default='site-src/implementations',
                        help='Directory to write generated markdown files (default: site-src/implementations)')
    args = parser.parse_args()

    os.makedirs(args.output_dir, exist_ok=True)

    vers = get_conformance_paths()
    # Skip pre-1.0 versions (first 3 entries)
    generated = 0
    for v in vers[3:]:
        conf_yamls = get_yaml(v)
        if conf_yamls.empty:
            continue

        release_version = v.split(os.sep)[-2]
        content = generate_conformance_table(conf_yamls, release_version)

        if content:
            version_file = ".".join(release_version.split(".")[:2])
            output_path = os.path.join(args.output_dir, f'{version_file}.md')
            with open(output_path, 'w') as f:
                f.write(content)
            print(f"Generated {output_path}")
            generated += 1

    print(f"Generated {generated} conformance table(s)")


if __name__ == '__main__':
    main()
