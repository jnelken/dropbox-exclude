#!/bin/bash

# Weekly wrapper script for excluding directories from Dropbox based on .dropboxignore
# Logs execution to help with debugging

LOG_FILE="$HOME/.dropbox-exclude.log"
SCRIPT_DIR="/Users/jake/code/dropbox-exclude-script"
DROPBOXIGNORE_FILE="$SCRIPT_DIR/.dropboxignore"

echo "$(date '+%Y-%m-%d %H:%M:%S') - Starting weekly Dropbox exclusion" >> "$LOG_FILE"

cd "$SCRIPT_DIR" || {
    echo "$(date '+%Y-%m-%d %H:%M:%S') - ERROR: Could not change to script directory" >> "$LOG_FILE"
    exit 1
}

# Check if .dropboxignore exists
if [ ! -f "$DROPBOXIGNORE_FILE" ]; then
    echo "$(date '+%Y-%m-%d %H:%M:%S') - ERROR: .dropboxignore file not found" >> "$LOG_FILE"
    exit 1
fi

# Read patterns from .dropboxignore and process each one
OVERALL_SUCCESS=true
while IFS= read -r pattern || [[ -n "$pattern" ]]; do
    # Skip empty lines and comments
    if [[ -z "$pattern" || "$pattern" =~ ^[[:space:]]*# ]]; then
        continue
    fi
    
    # Remove leading/trailing whitespace
    pattern=$(echo "$pattern" | sed 's/^[[:space:]]*//;s/[[:space:]]*$//')
    
    echo "$(date '+%Y-%m-%d %H:%M:%S') - Processing pattern: $pattern" >> "$LOG_FILE"
    
    # Run the exclusion script for this pattern
    ./dropbox-exclude.sh --pattern "$pattern" --y >> "$LOG_FILE" 2>&1
    
    if [ $? -ne 0 ]; then
        echo "$(date '+%Y-%m-%d %H:%M:%S') - ERROR: Failed to process pattern: $pattern" >> "$LOG_FILE"
        OVERALL_SUCCESS=false
    fi
    
done < "$DROPBOXIGNORE_FILE"

if [ "$OVERALL_SUCCESS" = true ]; then
    echo "$(date '+%Y-%m-%d %H:%M:%S') - Successfully completed all exclusions" >> "$LOG_FILE"
else
    echo "$(date '+%Y-%m-%d %H:%M:%S') - WARNING: Some exclusions failed" >> "$LOG_FILE"
fi

echo "$(date '+%Y-%m-%d %H:%M:%S') - Finished weekly Dropbox exclusion" >> "$LOG_FILE"
echo "" >> "$LOG_FILE"