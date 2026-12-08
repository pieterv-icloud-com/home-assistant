# Agent Instructions

## Home Assistant

- Use the ha-mcp MCP Server whewn working with Home Assistant
- When changing the Home Assistant version, update every tracked pin: the `Image=` tag in `quadlet/homeassistant.container` and `config/.HA_VERSION`. Then run `git grep` for the old version to confirm nothing else pins it.