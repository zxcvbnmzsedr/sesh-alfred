#!/usr/bin/env bash
set -euo pipefail

root_dir="$(cd "$(dirname "$0")" && pwd)"
workflow_dir="${root_dir}/workflow"
output_path="${root_dir}/Sesh.alfredworkflow"

if [[ ! -d "$workflow_dir" ]]; then
  echo "workflow directory not found: $workflow_dir" >&2
  exit 1
fi

rm -f "$output_path"
(
  cd "$workflow_dir"
  zip -r "$output_path" .
)

echo "Created: $output_path"
