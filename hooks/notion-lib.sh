#!/bin/bash

# Notion Library for Claude Code
# Reusable functions for fetching Notion content

# Function to fetch a single Notion page metadata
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

    local response=$(curl -s -X GET "https://api.notion.com/v1/blocks/${page_id}/children?page_size=100" \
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
