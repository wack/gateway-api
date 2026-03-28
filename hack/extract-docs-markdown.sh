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

# Assembles all generated and static documentation markdown into a single
# output directory. This produces the same content that mkdocs would use
# to build the HTML site, but stops before the HTML conversion step.
#
# Prerequisites (run via `make extract-docs-markdown`):
#   - make update-geps      (generates geps/landing/*.md)
#   - make api-ref-docs     (generates site-src/reference/{version}/spec.md)
#
# This script then:
#   1. Copies all static markdown from site-src/
#   2. Copies GEP markdown files from geps/
#   3. Generates conformance comparison tables

set -o errexit
set -o nounset
set -o pipefail

SCRIPT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")"/.. && pwd)"
OUTPUT_DIR="${1:-${SCRIPT_ROOT}/docs-markdown}"
# Resolve to absolute path so cd's within the script don't break it
OUTPUT_DIR="$(cd "${SCRIPT_ROOT}" && mkdir -p "${OUTPUT_DIR}" && cd "${OUTPUT_DIR}" && pwd)"

echo "Assembling documentation markdown into ${OUTPUT_DIR}"

# Clean and create output directory
rm -rf "${OUTPUT_DIR}"
mkdir -p "${OUTPUT_DIR}"

# 1. Copy all static/generated content from site-src (the mkdocs source dir),
#    excluding theme overrides (HTML templates, CSS, JS).
echo "Copying site-src/ content..."
cd "${SCRIPT_ROOT}/site-src"
find . -not -path './overrides/*' -not -name 'overrides' | while IFS= read -r item; do
    if [ -d "${item}" ]; then
        mkdir -p "${OUTPUT_DIR}/${item}"
    elif [ -f "${item}" ]; then
        cp "${item}" "${OUTPUT_DIR}/${item}"
    fi
done
cd "${SCRIPT_ROOT}"

# 2. Copy GEP (Gateway Enhancement Proposal) files
echo "Copying GEP files..."
if [ -d "${SCRIPT_ROOT}/geps" ]; then
    mkdir -p "${OUTPUT_DIR}/geps"
    cd "${SCRIPT_ROOT}/geps"
    find . \( -name '*.md' -o -name '*.yaml' -o -name '*.png' -o -name '*.jpg' -o -name '*.svg' \) | while IFS= read -r item; do
        dir=$(dirname "${item}")
        mkdir -p "${OUTPUT_DIR}/geps/${dir}"
        cp "${item}" "${OUTPUT_DIR}/geps/${item}"
    done
    cd "${SCRIPT_ROOT}"
fi

# 3. Generate conformance comparison tables
echo "Generating conformance tables..."
python3 "${SCRIPT_ROOT}/hack/generate-conformance-tables.py" \
    --output-dir "${OUTPUT_DIR}/implementations" \
    || echo "Warning: conformance table generation failed (missing dependencies?). Skipping."

# 4. Copy nav.yml for reference (documents the intended structure)
cp "${SCRIPT_ROOT}/nav.yml" "${OUTPUT_DIR}/nav.yml"

echo ""
echo "Documentation markdown extracted to: ${OUTPUT_DIR}"
echo ""
echo "Directory structure:"
find "${OUTPUT_DIR}" -name '*.md' | sort | head -50
MD_COUNT=$(find "${OUTPUT_DIR}" -name '*.md' | wc -l)
echo "... (${MD_COUNT} markdown files total)"
