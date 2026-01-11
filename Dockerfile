FROM python:3.11-slim

WORKDIR /app

# Install uv (and git for versioning if needed)
RUN apt-get update && apt-get install -y git && rm -rf /var/lib/apt/lists/*
RUN pip install uv

# Install python dependencies

# (temporary - Ideally done outside of dockerfile)
COPY mcp-probe-test-server/pyproject.toml mcp-probe-test-server/uv.lock /app/mcp-probe-test-server/
RUN cd /app/mcp-probe-test-server && \
    uv sync --frozen --no-install-project --no-dev

COPY mcp-probe-pilot/pyproject.toml mcp-probe-pilot/uv.lock /app/mcp-probe-pilot/
RUN cd /app/mcp-probe-pilot && \
    uv sync --frozen --no-install-project --no-dev


# Copy server source code (temporary - Ideally done outside of dockerfile)
COPY mcp-probe-test-server /app/mcp-probe-test-server
RUN cd /app/mcp-probe-test-server && uv pip install --system .

# Copy the project
COPY mcp-probe-pilot /app/mcp-probe-pilot
RUN cd /app/mcp-probe-pilot && uv pip install --system .

# Install the project
WORKDIR /app/mcp-probe-pilot

# Set default environment variables
ENV MCP_PROBE_SERVICE_URL="http://mcp-probe-service:8080"
ENV MCP_SOURCE_CODE_PATH="/app/mcp-probe-test-server"

# Entrypoint
ENTRYPOINT ["mcp-probe", "generate"] 
# Optionally we can set ["--mcp-source-code", MCP_SOURCE_CODE_PATH]


# COMMANDS
# docker build -t mcp-pilot:latest .

# run the container on the same network as the mcp-probe-service. (docker network ls)
# docker run --rm -it --network mcp-probe-service_default --env-file ./mcp-probe-pilot/.env mcp-pilot:latest