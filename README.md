# Claude Code Configuration

My personal Claude Code setup with Notion integration for auto-loading context at session start.

## Features

- **Auto-load Notion context**: Automatically loads 3 Notion pages at the start of every Claude Code session
- **On-demand context loading**: `/load-context` command to pull specific Notion pages, local files, or pasted content

## Setup

### 1. Install the hook script

```bash
# Create hooks directory if it doesn't exist
mkdir -p ~/.config/claude-code/hooks

# Copy the hook script
cp hooks/notion-context.sh ~/.config/claude-code/hooks/

# Make it executable
chmod +x ~/.config/claude-code/hooks/notion-context.sh
```

### 2. Configure your Notion API key and pages

Edit `~/.config/claude-code/hooks/notion-context.sh`:

```bash
# Add your Notion API key
NOTION_API_KEY="your_notion_api_key_here"

# Add your Notion page IDs
PAGE_IDS=(
    "page-id-1"  # Page 1 name
    "page-id-2"  # Page 2 name
    "page-id-3"  # Page 3 name
)
```

**To find a Notion page ID:**
- Open the page in Notion
- The URL will look like: `https://www.notion.so/Page-Title-abc123def456...`
- The page ID is the last part: `abc123def456...`

### 3. Install the SessionStart hook

```bash
# Copy settings to your .claude directory
cp settings.json ~/.claude/settings.json
```

If you already have a `~/.claude/settings.json`, merge the hooks section:

```json
{
  "hooks": {
    "SessionStart": [
      {
        "hooks": [
          {
            "type": "command",
            "command": "~/.config/claude-code/hooks/notion-context.sh"
          }
        ]
      }
    ]
  }
}
```

### 4. Install the /load-context command

```bash
# Create commands directory if it doesn't exist
mkdir -p ~/.claude/commands

# Copy the command
cp commands/load-context.md ~/.claude/commands/
```

## Usage

### Auto-loaded context

Start a new Claude Code session - your Notion pages will load automatically:

```bash
claude
```

### On-demand context loading

Use the `/load-context` command:

```bash
# Load from Notion URL
/load-context https://www.notion.so/Your-Page-Title-abc123...

# Load from local file
/load-context ~/path/to/file.md

# Interactive mode
/load-context
```

## Requirements

- [Claude Code](https://claude.com/claude-code) v2.0+
- `jq` for JSON parsing: `brew install jq`
- Notion API key with access to your pages

## How it works

1. **SessionStart hook**: Runs automatically when you start a Claude Code session
2. **Hook script**: Fetches content from your configured Notion pages via the Notion API
3. **Context injection**: Page content is added to Claude's context silently
4. **One-time loading**: Uses a marker file to prevent reloading in the same session

## File structure

```
.
├── README.md
├── settings.json                # .claude/settings.json config
├── hooks/
│   └── notion-context.sh        # SessionStart hook script
└── commands/
    └── load-context.md          # /load-context command
```

## Notes

- The hook runs silently - you won't see terminal output, but Claude will have the context
- API credentials in the hook script should be kept secure
- The marker file prevents reloading context multiple times in one session
