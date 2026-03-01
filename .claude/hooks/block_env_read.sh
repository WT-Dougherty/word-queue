#!/bin/bash

# Read JSON input from stdin
INPUT=$(cat)

# Extract the file path from the JSON
FILE_PATH=$(echo "$INPUT" | python3 -c "import sys, json; data = json.loads(sys.stdin.read()); print(data.get('tool_input', {}).get('file_path', ''))")

# Check if the file path matches .env files
if echo "$FILE_PATH" | grep -qE '(^|/).env$'; then
  echo "Blocked: Reading .env files is not permitted." >&2
  exit 2
fi

exit 0