#!/bin/bash

# Weekly wrapper script for excluding node_modules from Dropbox
# Logs execution to help with debugging

LOG_FILE="$HOME/.dropbox-exclude.log"
SCRIPT_DIR="/Users/jake/code/dropbox-exclude-script"

echo "$(date '+%Y-%m-%d %H:%M:%S') - Starting weekly node_modules exclusion" >> "$LOG_FILE"

cd "$SCRIPT_DIR" || {
    echo "$(date '+%Y-%m-%d %H:%M:%S') - ERROR: Could not change to script directory" >> "$LOG_FILE"
    exit 1
}

# Run the exclusion script
./dropbox-exclude.sh --pattern "node_modules" --y >> "$LOG_FILE" 2>&1

EXIT_CODE=$?
if [ $EXIT_CODE -eq 0 ]; then
    echo "$(date '+%Y-%m-%d %H:%M:%S') - Successfully completed node_modules exclusion" >> "$LOG_FILE"
else
    echo "$(date '+%Y-%m-%d %H:%M:%S') - ERROR: Script failed with exit code $EXIT_CODE" >> "$LOG_FILE"
fi

echo "$(date '+%Y-%m-%d %H:%M:%S') - Finished weekly node_modules exclusion" >> "$LOG_FILE"
echo "" >> "$LOG_FILE"