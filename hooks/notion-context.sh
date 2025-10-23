#!/bin/bash

# Notion Context Hook for Claude Code
# This script fetches content from Notion pages and provides it as context

# Configuration
NOTION_API_KEY="YOUR_NOTION_API_KEY_HERE"
NOTION_VERSION="2022-06-28"

# Array of Notion page IDs to fetch (add your page IDs here)
# To find a page ID: open the page in Notion, the URL will be like:
# https://www.notion.so/My-Page-Title-abc123def456...
# The page ID is the last part (abc123def456...)
PAGE_IDS=(
    # "your-page-id-1"  # Page 1 name
    # "your-page-id-2"  # Page 2 name
    # "your-page-id-3"  # Page 3 name
)

# Function to fetch a single Notion page
fetch_notion_page() {
    local page_id="$1"

    # Fetch page content from Notion API
    local response=$(curl -s -X GET "https://api.notion.com/v1/pages/${page_id}" \
        -H "Authorization: Bearer ${NOTION_API_KEY}" \
        -H "Notion-Version: ${NOTION_VERSION}" \
        -H "Content-Type: application/json")

    # Extract title and properties
    echo "$response" | jq -r '
        if .object == "error" then
            "Error fetching page: " + .message
        else
            "Page: " + (.properties | to_entries | map(select(.value.title) | .value.title[0].plain_text) | .[0] // "Untitled") + "\n" +
            (.properties | to_entries | map(.key + ": " + (
                if .value.type == "title" then (.value.title[0].plain_text // "")
                elif .value.type == "rich_text" then (.value.rich_text[0].plain_text // "")
                elif .value.type == "select" then (.value.select.name // "")
                elif .value.type == "multi_select" then (.value.multi_select | map(.name) | join(", "))
                elif .value.type == "date" then (.value.date.start // "")
                elif .value.type == "number" then (.value.number // "" | tostring)
                elif .value.type == "checkbox" then (.value.checkbox | tostring)
                elif .value.type == "url" then (.value.url // "")
                elif .value.type == "email" then (.value.email // "")
                elif .value.type == "phone_number" then (.value.phone_number // "")
                else ""
                end
            )) | join("\n"))
        end
    '
}

# Function to fetch page blocks (content)
fetch_notion_blocks() {
    local page_id="$1"

    local response=$(curl -s -X GET "https://api.notion.com/v1/blocks/${page_id}/children" \
        -H "Authorization: Bearer ${NOTION_API_KEY}" \
        -H "Notion-Version: ${NOTION_VERSION}" \
        -H "Content-Type: application/json")

    echo "$response" | jq -r '
        if .object == "error" then
            "Error fetching blocks: " + .message
        else
            .results[] |
            if .type == "paragraph" then
                (.paragraph.rich_text | map(.plain_text) | join(""))
            elif .type == "heading_1" then
                "# " + (.heading_1.rich_text | map(.plain_text) | join(""))
            elif .type == "heading_2" then
                "## " + (.heading_2.rich_text | map(.plain_text) | join(""))
            elif .type == "heading_3" then
                "### " + (.heading_3.rich_text | map(.plain_text) | join(""))
            elif .type == "bulleted_list_item" then
                "• " + (.bulleted_list_item.rich_text | map(.plain_text) | join(""))
            elif .type == "numbered_list_item" then
                "1. " + (.numbered_list_item.rich_text | map(.plain_text) | join(""))
            elif .type == "to_do" then
                (if .to_do.checked then "[x] " else "[ ] " end) + (.to_do.rich_text | map(.plain_text) | join(""))
            elif .type == "code" then
                "```\n" + (.code.rich_text | map(.plain_text) | join("")) + "\n```"
            else
                ""
            end
        end
    ' | grep -v '^$'
}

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
