This is the Master Repository for MCP Probe. This is to be used for the management and development of mcp probe.

## Sub-repositories
- mcp-probe-pilot
- mcp-probe-service
- mcp-probe-test-server

Clone these into the root of the mcp-probe master repository for easier development

# Usage - Local


## Build & Start Up mcp-probe-service

```bash
cd mcp-probe-service
docker compose up --build mcp-probe-service
```

## Install mcp-probe-pilot cli tool

First create a virtual environment
```bash
uv venv
```

Install the cli
```bash
cd mcp-probe-pilot
uv pip install -e .
```

5. Run mcp-probe-pilot

IMPORTANT: Set GEMINI_API_KEY before execution
```bash
export GEMINI_API_KEY=<api_key>
```

```bash
mcp-probe-pilot /path/to/your/mcp/server/source/code/ --generate-new
```