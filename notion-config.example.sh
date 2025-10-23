#!/bin/bash

# Notion API Configuration
# Copy this file to ~/.config/claude-code/notion-config.sh and fill in your values

# Your Notion API Key
# Get it from: https://www.notion.so/my-integrations
NOTION_API_KEY="YOUR_NOTION_API_KEY_HERE"

# Notion API Version
NOTION_VERSION="2022-06-28"

# Array of Notion page IDs to fetch
# To find a page ID: open the page in Notion, the URL will be like:
# https://www.notion.so/Page-Title-abc123def456...
# The page ID is the last part (abc123def456...)
PAGE_IDS=(
    # "your-page-id-1"  # Page 1 name
    # "your-page-id-2"  # Page 2 name
    # "your-page-id-3"  # Page 3 name
)
