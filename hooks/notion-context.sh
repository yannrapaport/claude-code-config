#!/bin/bash

# Notion Context Hook for Claude Code
# This script fetches content from Notion pages and provides it as context

# Load configuration from external file
CONFIG_FILE="$HOME/.config/claude-code/notion-config.sh"

if [ ! -f "$CONFIG_FILE" ]; then
    echo "Error: Configuration file not found at $CONFIG_FILE"
    echo "Please copy notion-config.example.sh to $CONFIG_FILE and configure it."
    exit 1
fi

# Source the configuration
source "$CONFIG_FILE"

# Load the Notion library functions
LIB_FILE="$HOME/.config/claude-code/hooks/notion-lib.sh"
if [ ! -f "$LIB_FILE" ]; then
    echo "Error: Notion library not found at $LIB_FILE"
    exit 1
fi

source "$LIB_FILE"

# Main execution
main() {
    # Marker file to track if context was already loaded in this conversation
    MARKER_FILE="/tmp/claude-code-notion-context-$$"

    # Check if context was already loaded in this conversation
    if [ -f "$MARKER_FILE" ]; then
        # Context already loaded, exit silently
        exit 0
    fi

    # Check if jq is installed
    if ! command -v jq &> /dev/null; then
        echo "Error: jq is required but not installed. Please install it with: brew install jq"
        exit 1
    fi

    # Check if API key is set
    if [ "$NOTION_API_KEY" = "YOUR_NOTION_API_KEY_HERE" ]; then
        echo "Warning: Notion API key not configured in ~/.config/claude-code/hooks/notion-context.sh"
        exit 0
    fi

    # Check if page IDs are configured
    if [ ${#PAGE_IDS[@]} -eq 0 ]; then
        echo "Info: No Notion page IDs configured yet in ~/.config/claude-code/hooks/notion-context.sh"
        exit 0
    fi

    # Output status header that will be visible in context
    echo "SessionStart:startup hook success: Loading context from Notion..."
    echo ""

    # Fetch each configured page
    for page_id in "${PAGE_IDS[@]}"; do
        # Remove quotes and hyphens from page ID
        page_id=$(echo "$page_id" | tr -d '"' | tr -d '-')

        fetch_notion_blocks "$page_id"
        echo ""
    done

    # Create marker file to prevent loading again in this conversation
    touch "$MARKER_FILE"
}

main
