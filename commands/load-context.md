---
description: Load context from various sources (Notion, local file, or pasted content)
---

Load additional context for this conversation from one of these sources:

**Usage:**
- `/context <notion-url>` - Fetch from a Notion page
- `/context <file-path>` - Read from a local file
- `/context` (no arguments) - Show interactive options

**Your task:**

1. **Determine the source type:**
   - **If called with NO arguments:** Use the AskUserQuestion tool to present these options:
     - "Notion page" - User will provide a Notion URL
     - "Local file" - User will provide a file path
     - "Paste content" - User will paste text directly
   - **If called with an argument:**
     - If it's a Notion URL (contains `notion.so`), extract the page ID and fetch from Notion
     - If it's a file path that exists locally, read the file
     - Otherwise treat it as pasted content

2. **Fetch the content:**
   - **For Notion:**
     - Extract the page ID from the URL (the last 32 hex characters before any `?` parameter)
     - Remove hyphens: `page_id=$(echo "$page_id" | tr -d '-')`
     - Load configuration: `source ~/.config/claude-code/notion-config.sh`
     - Load library: `source ~/.config/claude-code/hooks/notion-lib.sh`
     - Fetch content: `fetch_notion_blocks "$page_id"`
   - **For local files:** Use the Read tool
   - **For pasted content:** Use it directly

3. **Present the context:**
   - Display a clear summary of what was loaded
   - Make this context available for the rest of the conversation

Be concise and efficient. Don't over-explain - just load the context and confirm it's ready.
