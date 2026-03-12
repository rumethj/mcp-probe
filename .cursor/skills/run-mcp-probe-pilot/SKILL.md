---
name: run-mcp-probe-pilot
description: Run the mcp-probe-pilot CLI against an MCP server for test generation and execution. Use when the user asks to run mcp-probe, run the probe pilot, test an MCP server, or generate tests for an MCP server.
---

# Run MCP-Probe Pilot

Run the mcp-probe-pilot pipeline against a target MCP server. This involves ensuring the backend service is running, installing the CLI tool, and executing the probe.

## Paths

| Component            | Path                                                                                     |
|----------------------|------------------------------------------------------------------------------------------|
| Workspace root       | `/Users/ruwanjayasinghe/Documents/Rumeth/UCL/mcp-probe`                                  |
| Virtual environment  | `/Users/ruwanjayasinghe/Documents/Rumeth/UCL/mcp-probe/.venv`                            |
| mcp-probe-service    | `/Users/ruwanjayasinghe/Documents/Rumeth/UCL/mcp-probe/mcp-probe-service`                |
| mcp-probe-pilot      | `/Users/ruwanjayasinghe/Documents/Rumeth/UCL/mcp-probe/mcp-probe-pilot`                  |
| mcp-probe-test-server| `/Users/ruwanjayasinghe/Documents/Rumeth/UCL/mcp-probe/mcp-probe-test-server`            |

## Workflow

Follow these steps **in order**. Track progress with a checklist.

```
Task Progress:
- [ ] Step 1: Ensure mcp-probe-service is running
- [ ] Step 2: Install mcp-probe-pilot into the venv
- [ ] Step 3: Run mcp-probe-pilot against the target server
```

### Step 1: Ensure mcp-probe-service is running

Check whether the Docker container `mcp_probe_service` is up:

```bash
docker ps --filter "name=mcp_probe_service" --format "{{.Names}} {{.Status}}"
```

- **If output is non-empty** (container running) → proceed to Step 2.
- **If output is empty** (container not running) → start it:

```bash
cd /Users/ruwanjayasinghe/Documents/Rumeth/UCL/mcp-probe/mcp-probe-service
docker compose up -d --build
```

After starting, verify it is healthy:

```bash
docker ps --filter "name=mcp_probe_service" --format "{{.Names}} {{.Status}}"
```

The service listens on `http://localhost:8080`. Wait a few seconds and confirm it responds:

```bash
curl -s -o /dev/null -w "%{http_code}" http://localhost:8080/health || echo "not ready yet"
```

### Step 2: Install mcp-probe-pilot

Activate the workspace venv and install the pilot package in editable mode:

```bash
source /Users/ruwanjayasinghe/Documents/Rumeth/UCL/mcp-probe/.venv/bin/activate
cd /Users/ruwanjayasinghe/Documents/Rumeth/UCL/mcp-probe/mcp-probe-pilot
uv pip install -e .
```

Verify the CLI is available:

```bash
mcp-probe-pilot --help
```

### Step 3: Run mcp-probe-pilot

Execute the probe against the target server. The argument is the **path to the server repository root** (which must contain an `mcp-probe-service-properties.json` config file).

**Default target (mcp-probe-test-server):**

```bash
mcp-probe-pilot /Users/ruwanjayasinghe/Documents/Rumeth/UCL/mcp-probe/mcp-probe-test-server
```

If the user specifies a different server path, substitute it instead.

**Optional flags:**

| Flag              | Purpose                                     |
|-------------------|---------------------------------------------|
| `--generate-new`  | Regenerate test files, overwriting existing  |
| `--debug`         | Enable verbose debug logging                 |

### Troubleshooting

- **Service unreachable**: Check `docker logs mcp_probe_service` for errors.
- **Import errors after install**: Ensure the `.venv` from the workspace root is activated, not a per-project venv.
- **Pipeline failures**: Check `mcp-probe.log` in the target server directory for detailed logs.
