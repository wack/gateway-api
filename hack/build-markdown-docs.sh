#!/bin/bash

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

# Assembles the Gateway API specification documentation as a Markdown
# directory tree. Copies the relevant spec, API type, concept, and mesh
# docs from site-src/ into markdown-site/.
#
# Prerequisites: run "make api-ref-docs" first to generate the API reference
# Markdown from Go types (spec.md / specx.md).

set -o errexit
set -o nounset
set -o pipefail

readonly SCRIPT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")"/.. && pwd)"
readonly OUT="${SCRIPT_ROOT}/markdown-site"

# Directories within site-src/ that constitute the spec documentation.
readonly SPEC_DIRS=(
    reference
    api-types
    concepts
    mesh
)

# Clean output directory
rm -rf "${OUT}"
mkdir -p "${OUT}"

# Copy each spec directory, preserving structure but only taking .md files.
for dir in "${SPEC_DIRS[@]}"; do
    src="${SCRIPT_ROOT}/site-src/${dir}"
    if [ ! -d "${src}" ]; then
        echo "warning: ${src} does not exist, skipping" >&2
        continue
    fi
    # Use rsync to copy only .md files while preserving directory structure.
    rsync -a --include='*/' --include='*.md' --exclude='*' \
        "${src}/" "${OUT}/${dir}/"
done

# Resolve {% include 'path' %} directives by inlining YAML examples.
# The MkDocs macros plugin resolves these at build time from the examples/
# directory (configured as include_dir in mkdocs.yml). Since we skip the
# MkDocs build, we inline them here.
readonly EXAMPLES_DIR="${SCRIPT_ROOT}/examples"

resolve_includes() {
    local file="$1"
    local tmpfile="${file}.tmp"
    local has_includes=false

    while IFS= read -r line; do
        # Match {% include 'some/path.yaml' %} or {% include "some/path.yaml" %}
        if [[ "${line}" =~ \{%[[:space:]]*include[[:space:]]+[\'\"]([^\'\"]+)[\'\"][[:space:]]*%\} ]]; then
            local include_path="${BASH_REMATCH[1]}"
            local full_path="${EXAMPLES_DIR}/${include_path}"
            if [ -f "${full_path}" ]; then
                cat "${full_path}" >> "${tmpfile}"
                has_includes=true
            else
                echo "warning: included file not found: ${full_path}" >&2
                echo "${line}" >> "${tmpfile}"
            fi
        else
            echo "${line}" >> "${tmpfile}"
        fi
    done < "${file}"

    if [ "${has_includes}" = true ]; then
        mv "${tmpfile}" "${file}"
    else
        rm -f "${tmpfile}"
    fi
}

for md_file in $(find "${OUT}" -name '*.md'); do
    resolve_includes "${md_file}"
done

# Copy the skill definition into the output directory so markdown-site/ is a
# self-contained Claude skill.
cp "${SCRIPT_ROOT}/SKILL.md" "${OUT}/SKILL.md"

# Print summary
echo "Markdown docs assembled in ${OUT}/"
find "${OUT}" -name '*.md' | sort | while read -r f; do
    echo "  ${f#${OUT}/}"
done
