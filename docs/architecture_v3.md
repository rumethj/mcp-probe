# MCP-Probe Architecture v3

> An automated, deterministic BDD testing framework for validating any Model Context Protocol (MCP) server's correctness, protocol compliance, and functional behavior.

---

## Testing Philosophy

### Approach: Grey-Box Testing

MCP-Probe uses a **grey-box testing** approach that combines knowledge of server internals during test *generation* with pure black-box *execution*:

| Phase | Knowledge Used | Execution Method |
|-------|----------------|------------------|
| **Discovery** | MCP protocol handshake + AST source analysis | MCP client + Python AST parser |
| **Test Planning** | Discovered schemas + server capabilities | LLM-driven structured output |
| **Test Generation** | Scenario plans + ChromaDB code context + canonical step library | LLM-driven Gherkin synthesis |
| **Validation** | Canonical step registry + normalization rules | Programmatic regex matching + fuzzy match |
| **Step Implementation** | Prebuilt step library + AST deduplication | LLM-driven code synthesis |
| **Test Execution** | None (black-box) | MCP client interface only |

### Determinism Guarantees (v3)

- All test **execution** is fully deterministic — no LLM calls at runtime
- Tests exercise the MCP server exclusively through the standard MCP client protocol
- Test cases are stored as static Gherkin `.feature` files (reproducible across runs)
- All assertion steps use deterministic checks (JSON field matching, error detection, content type verification)
- **LLM dependency removed from test runtime** (v3 change): semantic assertions and agentic `process_query` workflows eliminated from prebuilt steps
- Integration tests use explicit MCP call chaining with saved context variables instead of LLM-driven tool selection

---

## System Overview

```
┌─────────────────────────────────────────────────────────────────┐
│                        mcp-probe-pilot                          │
│                     (CLI + Orchestrator)                         │
│                                                                 │
│  ┌──────────┐  ┌──────────┐  ┌──────────┐  ┌──────────────┐   │
│  │ Discover  │→ │  Plan    │→ │ Generate │→ │   Validate   │   │
│  │          │  │          │  │          │  │              │    │
│  │ • MCP    │  │ • Unit   │  │ • Feature│  │ • Canonical  │   │
│  │ • AST    │  │ • Integ. │  │ • Steps  │  │   compliance │   │
│  └──────────┘  └──────────┘  └──────────┘  └──────────────┘   │
│       │              │             │               │            │
│       │              │             │               ▼            │
│       │              │             │        ┌──────────────┐   │
│       │              │             │        │   Execute    │   │
│       │              │             │        │  (behave)    │   │
│       │              │             │        └──────────────┘   │
│       │              │             │                            │
│       ▼              ▼             ▼                            │
│  ┌─────────────────────────────────────┐                       │
│  │        mcp-probe-service            │                       │
│  │  (ChromaDB + Prebuilt Scaffolding)  │                       │
│  └─────────────────────────────────────┘                       │
│                                                                 │
│                    Target: Any MCP Server                        │
│                    (e.g. mcp-probe-test-server)                  │
└─────────────────────────────────────────────────────────────────┘
```

---

## Repositories

| Component | Path | Purpose |
|-----------|------|---------|
| `mcp-probe-pilot` | `mcp-probe-pilot/` | CLI tool that orchestrates the full pipeline: discovery → planning → generation → validation → execution |
| `mcp-probe-service` | `mcp-probe-service/` | Dockerised FastAPI backend providing ChromaDB-backed code search and prebuilt test scaffolding |
| `mcp-probe-test-server` | `mcp-probe-test-server/` | Reference MCP server (task management domain) used as the default test target with optional defect injection |

---

## Pipeline Stages

The pipeline is orchestrated by `MCPProbeOrchestrator` and driven by the `mcp-probe-pilot` CLI. Each stage builds on the outputs of the previous one.

### Stage 1: Discovery (3 sub-steps)

#### 1.1 MCP Server Discovery

**Problem:** We need to know what tools, resources, and prompts the target server exposes before generating any tests.

**Solution:** Connect to the server via MCP stdio transport, perform the protocol handshake, and enumerate all primitives.

| Component | File |
|-----------|------|
| `MCPSession` | `core/mcp_session.py` |
| `MCPDiscoverer` | `discover/discoverer.py` |
| `DiscoveryResult` | `core/models/discover.py` |

**How it works:**
1. `MCPSession` parses the `server_command` (e.g. `uv run mcp-test-server`) into a `StdioServerParameters`, spawns the subprocess, establishes a `ClientSession` over stdio pipes, and calls `session.initialize()`.
2. `MCPDiscoverer` calls `list_tools()`, `list_resources()`, `list_resource_templates()`, and `list_prompts()` on the session.
3. Each MCP primitive is mapped to a Pydantic model:
   - `ToolInfo` — name, description, JSON input schema
   - `ResourceInfo` — URI, name, description, MIME type, is_template flag
   - `PromptInfo` — name, description, list of `PromptArgument` (name, description, required)
4. All primitives are aggregated into a `DiscoveryResult` with lookup helpers (`get_tool()`, `get_resource()`, `get_prompt()`).

**Output:** `DiscoveryResult` with full primitive metadata.

#### 1.2 AST Codebase Indexing

**Problem:** To generate meaningful tests, we need to understand the server's implementation — not just its public interface.

**Solution:** Parse all Python source files via the `ast` module and extract structural entities.

| Component | File |
|-----------|------|
| `ASTIndexer` | `discover/ast_indexer.py` |
| `CodeEntity`, `CodebaseIndex` | `core/models/discover.py` |

**How it works:**
1. Recursively discovers `.py` files, excluding `__pycache__`, `.git`, `venv`, `features`, `tests`, and `__init__.py`.
2. For each file, parses the AST and extracts:
   - Functions (including decorators, docstrings, parameter signatures)
   - Classes and their methods
   - Module-level assignments
3. Each entity becomes a `CodeEntity` with `file_path`, `entity_type`, `name`, `code` (source text), `start_line`, `end_line`, `docstring`, `decorators`, `parent_class`.
4. SHA-256 hashes are computed per-file for incremental indexing.

**Output:** `CodebaseIndex` with all entities and file hashes.

#### 1.3 Codebase Index Upload

**Problem:** Code context needs to be semantically searchable for the generation stage.

**Solution:** Upload all `CodeEntity` records to the mcp-probe-service, which stores them in ChromaDB for vector similarity search.

| Component | File |
|-----------|------|
| `MCPProbeServiceClient` | `core/service_client.py` |
| Codebase routes | `mcp-probe-service/routes/codebase.py` |

**How it works:**
1. The service client POSTs entities to `/api/codebase/index`.
2. The service creates ChromaDB documents with IDs like `file_path::name::start_line`.
3. ChromaDB's default embedding model indexes the code text for semantic search.

---

### Stage 2: Test Planning (2 sub-steps)

#### 2.1 Unit Test Planning

**Problem:** For each MCP primitive, we need a comprehensive set of test scenario titles covering happy paths, edge cases, and error states.

**Solution:** Use an LLM with structured output to generate scenario titles from primitive schemas.

| Component | File |
|-----------|------|
| `Planner` | `plan/planner.py` |
| Planning prompts | `plan/prompts.py` |
| `ScenarioPlan`, `UnitTestPlanResult` | `core/models/plan.py` |
| `LLMClient` | `core/llm_client.py` |

**How it works:**
1. For each discovered tool, resource, and prompt, the planner constructs a `ChatPromptTemplate` with the primitive's schema.
2. The LLM (Gemini 2.5 Flash) is invoked with `.with_structured_output(_ScenarioListOutput)` to return a validated list of scenario titles.
3. Each title becomes a `ScenarioPlan` containing the scenario description and the list of MCP primitives involved.
4. Results are grouped by primitive type in `UnitTestPlanResult` (with `get_scenario_plans(type, name)` for lookup).

**Prompt strategy:**
- System prompts instruct the LLM to act as a "QA Lead" creating test plans.
- Each primitive type has dedicated system/human prompt pairs (`TOOL_UNIT_SYSTEM/HUMAN`, `RESOURCE_UNIT_SYSTEM/HUMAN`, `PROMPT_UNIT_SYSTEM/HUMAN`).
- The LLM outputs only scenario titles, not full Gherkin — this separates planning from generation.

#### 2.2 Integration Test Planning

**Problem:** Real MCP client interactions chain multiple primitives together. We need scenarios that test cross-primitive workflows.

**Solution:** Present all discovered primitives to the LLM and ask it to identify workflow patterns.

**How it works:**
1. All tools, resources, and prompts are summarised into a capabilities overview.
2. The LLM identifies three workflow patterns:
   - **Chain-of-Calls** — Tool A output feeds Tool B input
   - **Resource-Augmented** — Tool creates data, then a resource is read to verify
   - **Prompt-Driven** — Prompt is retrieved, then a tool is called with prompt context
3. The LLM returns `IntegrationTestPlanResult` with `integration_scenarios`, each containing a scenario title, pattern type, and list of involved primitives.

---

### Stage 3: Feature File Generation

**Problem:** Scenario titles need to be expanded into complete, executable Gherkin feature files using a constrained step vocabulary.

**Solution:** LLM-driven Gherkin synthesis constrained by the Canonical Step Library, with code context from ChromaDB.

| Component | File |
|-----------|------|
| `GherkinFeatureGenerator` | `generate/gherkin_feature_generator.py` |
| Generation prompts | `generate/prompts.py` |
| `CANONICAL_STEP_LIBRARY` | `generate/prompts.py` |

**How it works:**
1. For each primitive, the generator:
   a. Queries ChromaDB for relevant source code context via `service_client.query_codebase()`.
   b. Renders a prompt template (`TOOL_UNIT_HUMAN`, `RESOURCE_UNIT_HUMAN`, `PROMPT_UNIT_HUMAN`, or `INTEGRATION_HUMAN`) with the primitive schema, scenario plans, and code context.
   c. Appends the `CANONICAL_STEP_LIBRARY` — a strict vocabulary of allowed step patterns.
   d. Appends any step patterns already used in previously generated features (for step reuse encouragement).
2. The LLM generates a complete Gherkin feature file.
3. Post-processing:
   - Extracts Gherkin from markdown code blocks.
   - Validates the `[END_OF_FEATURE]` termination marker (trims incomplete scenarios if missing).
   - Validates via the official `gherkin.parser.Parser`.
   - Retries on failure (up to `MAX_RETRIES = 1`).
4. Large scenario lists are batched (`MAX_SCENARIOS_PER_BATCH = 15`) and merged into a single feature file.
5. Features are processed sequentially (not concurrently) to enable step pattern tracking across features.

**Output:** `.feature` files written to `{repo_root}/features/`.

#### The Canonical Step Library

The Canonical Step Library is the **central constraint** that makes the framework work. It defines a fixed set of Gherkin step patterns that:

1. Are all pre-implemented in the prebuilt `steps/steps.py`
2. Cover the full range of MCP client interactions
3. Enable deterministic test execution without LLM dependencies at runtime

**Step categories:**

| Category | Example Pattern | Purpose |
|----------|----------------|---------|
| Setup | `Given the MCP Client is initialized and connected to the MCP Server: "{server_command}"` | Starts server subprocess, establishes MCP session |
| Direct Actions | `When the MCP Client calls the tool "{tool_name}" with parameters` | Direct MCP primitive calls with literal values |
| Saved-Context Actions | `When the MCP Client calls the tool "{tool_name}" with saved parameters` | Chaining: uses values saved from previous call responses |
| Context Variables | `Then I save the response field "{field}" as "{variable}"` | Extract and save data from responses for chaining |
| Response Assertions | `Then the response should be successful` | Deterministic checks on response content |
| Error Assertions | `Then the response should contain an error` | Verify error conditions |
| Field Assertions | `Then the response field "{field}" should be "{expected_value}"` | JSON field-level validation |

---

### Stage 4: Validation and Formatting

**Problem:** LLM-generated Gherkin may use step wording that deviates from the canonical patterns, causing "undefined step" errors at runtime.

**Solution:** A two-phase validation pipeline: text normalization followed by canonical compliance checking.

| Component | File |
|-----------|------|
| `GherkinFormatter` | `generate/gherkin_formatter.py` |
| `FeatureValidator` | `validate/validator.py` |

#### Phase 1: Text Normalization (GherkinFormatter)

1. Parses all `.feature` files using the `gherkin-official` Python parser into `GherkinFeatureCollection`.
2. Applies `NORMALIZATION_RULES` — regex-based text transformations that map common LLM variations to canonical forms:
   - `"the response contains a"` → `"the response should contain"`
   - `"the response should be unsuccessful"` → `"the response should be a failure"`
   - `"the response field X should equal"` → `"the response field X should be"`
   - `"the error should indicate"` → `"the error message should indicate"`
3. Normalizes data table headers (e.g. `parameter_name` → `parameter`).
4. Writes the normalized `.feature` files back to disk.

#### Phase 2: Canonical Compliance Validation (FeatureValidator)

1. `CanonicalStepRegistry` converts each canonical step pattern into a compiled regex:
   - `"{placeholder}"` → `"([^"]+)"` (quoted string capture)
   - `{value:d}` → `(\d+)` (integer capture)
   - `{name}` → `(.+)` (bare placeholder capture)
   - Literal `[]` is properly escaped
2. For each step in the feature collection:
   a. **Direct match** against all canonical regex patterns → `COMPLIANT`
   b. **Normalize** using the validator's own `NORMALIZATION_RULES`, then re-match → `NORMALISED` (step text is rewritten in place if `auto_fix=True`)
   c. **Fuzzy match** via token overlap scoring (threshold ≥ 0.4) → provides diagnostic "closest pattern" info
   d. If all fail → `REJECTED` with diagnostic reason
3. Returns `ValidationResult` with per-feature and aggregate statistics:
   - `compliant` / `normalised` / `rejected` counts
   - List of `rejected_steps` with original text and diagnostic reasons
   - `is_valid` property (true when `rejected == 0`)

**Why two phases?** The formatter handles well-known textual variations. The validator handles structural compliance against the canonical library and catches novel deviations the formatter's rules don't cover. Running both maximizes the acceptance rate of LLM-generated steps.

---

### Stage 5: Step Implementation Generation

**Problem:** Even though the canonical step library covers most patterns, the LLM may generate scenarios using step wordings that fall outside the prebuilt implementations.

**Solution:** AST-based deduplication + LLM-driven code generation for missing steps only.

| Component | File |
|-----------|------|
| `StepImplementationGenerator` | `generate/step_implementation_generator.py` |
| Step impl prompts | `generate/prompts.py` |

**How it works:**
1. Download prebuilt scaffolding from mcp-probe-service (via `service_client.download_prebuilts()`):
   - `steps/steps.py` — canonical step implementations
   - `helper/mcp_client.py` — MCP client for BDD tests
   - `environment.py` — behave lifecycle hooks
   - `requirements.txt` — test dependencies
2. Parse the prebuilt `steps.py` via `ast.parse()` to extract all implemented step patterns (decorator patterns → `dict[pattern, keyword]`).
3. For each scenario in the feature collection:
   a. Normalize each step text to a generic pattern using `normalize_step_to_pattern()` (replaces quoted strings with `"{placeholder}"`, integers with `{number}`, JSON arrays with `{json_value}`).
   b. Check if the pattern is implemented using `patterns_match()` — flexible matching that handles `{placeholder}` ≈ `{number}`, quoted vs unquoted, and case-insensitive comparison.
   c. If all steps are implemented → skip.
   d. If missing steps exist → send the scenario to the LLM.
4. LLM generates Python code for missing step definitions:
   - System prompt provides architectural rules (error capture pattern, context management, parameter naming).
   - Lists already-implemented steps to prevent duplication.
   - Validates generated code via `ast.parse()`.
   - Retries up to `MAX_RETRIES = 2` on syntax errors.
5. Appends generated code to `steps.py` (after the prebuilt code).
6. Final validation: re-parses the complete `steps.py` and checks all required patterns are covered.

**Pattern matching algorithm:**
```
normalize_step_to_pattern(step_text):
  1. Replace JSON arrays [...] → {json_value}
  2. Replace {name:d} and {name:int} → {number}
  3. Replace "quoted strings" → "{placeholder}"
  4. Replace bare {name} (non-reserved) → {placeholder}
  5. Replace standalone integers → {number}

patterns_match(impl, required):
  1. Case-insensitive exact match → True
  2. Generic form: {number} → {placeholder}, "{placeholder}" → {placeholder}, {json_value} → {placeholder}
  3. Compare generic forms case-insensitively → True/False
```

---

### Stage 6: Test Execution

**Problem:** Generated tests need to run in an isolated environment against the target MCP server.

**Solution:** Create a dedicated virtual environment, install dependencies, and run behave.

| Component | File |
|-----------|------|
| `TestExecutor` | `execute/executor.py` |
| `TestExecutionResult` | `core/models/execution.py` |

**How it works:**
1. Creates an isolated venv at `{repo_root}/.mcp-probe-venv/` using `uv venv`.
2. Installs accumulated test dependencies via `uv pip install`:
   - Prebuilt requirements (`behave`, `mcp>=1.0.0`)
   - Any additional dependencies discovered during step generation
   - Contents of `features/requirements.txt` if present
3. Runs `behave` inside the venv:
   - Uses `--format json --outfile test-results.json` for structured output
   - Uses `--no-capture` for full output visibility
   - Timeout: 300 seconds per feature
   - Environment variables are inherited (for API keys, etc.)
4. Parses the JSON results into `TestExecutionResult`:
   - Per-scenario status: passed / failed / errored / skipped
   - Aggregate counts and total duration
   - Raw JSON preserved for detailed inspection

**Execution per feature:** The CLI runs each `.feature` file independently, allowing per-feature progress reporting and isolated failure handling.

---

## Prebuilt Test Scaffolding

The prebuilt scaffolding is the runtime component that actually executes the generated tests. It is served by `mcp-probe-service` and written into the target repository's `features/` directory.

### Architecture

```
{repo_root}/features/
├── environment.py          ← Behave lifecycle hooks
├── requirements.txt        ← Test dependencies
├── helper/
│   ├── __init__.py
│   └── mcp_client.py       ← MCP client for BDD tests
└── steps/
    └── steps.py             ← Prebuilt + auto-generated step implementations
```

### MCPClient (`helper/mcp_client.py`)

A self-contained MCP client designed specifically for BDD test environments.

**Design principles:**
- Uses the lower-level `mcp.client.session.ClientSession` approach (not FastMCP's `Client`) for maximum control over request/response capture and future instrumentation
- No LLM dependencies — purely deterministic MCP protocol interactions
- Full call logging via `call_log` for integration test assertions
- Error state capture via `last_is_error` (from MCP `CallToolResult.isError`) and `last_content_type` (from resource MIME metadata)

**Lifecycle:**
1. `start()` — Parses server command, spawns subprocess via `StdioServerParameters`, establishes `ClientSession`, calls `initialize()`
2. MCP calls — `call_tool()`, `read_resource()`, `get_prompt()`, `list_resources()`, `list_prompts()`
3. `stop()` — Closes the `AsyncExitStack`, shutting down the subprocess

**Error handling strategy (v3):**
- `call_tool()` captures `isError` from `CallToolResult` but does NOT raise on MCP-level tool errors — the response text is returned so assertion steps can inspect it
- Only transport/protocol errors raise exceptions
- Both success and error responses are logged in `call_log`

### Prebuilt Steps (`steps/steps.py`)

All steps follow the **dual error capture pattern**:

```python
@when('the MCP Client calls the tool "{tool_name}" with parameters')
def step_when_call_tool(context, tool_name):
    _reset_response_state(context)       # Clear previous response
    try:
        params = _parse_params_from_table(context.table)
        context.response = context.loop.run_until_complete(
            context.mcp_client.call_tool(tool_name, params)
        )
        context.is_error = context.mcp_client.last_is_error
    except Exception as exc:
        _capture_error(context, exc)      # Sets response, error, is_error
```

Every When step always sets:
- `context.response` — string (even on exception)
- `context.error` — `Exception` or `None`
- `context.is_error` — `bool` (from MCP `isError` flag or exception)
- `context.response_content_type` — string or `None` (resource reads only)

**Step categories implemented:**

| Category | Steps | Count |
|----------|-------|-------|
| Setup | `Given the MCP Client is initialized and connected...` | 1 |
| Direct Actions | `When ... calls the tool`, `reads the resource`, `gets the prompt` (with/without params) | 5 |
| Saved-Context Actions | `When ... with saved parameters`, `with URI from saved`, `with saved arguments` | 3 |
| Context Variables | `Then I save the response field`, `I save the full response` | 2 |
| Success/Failure | `response should be successful`, `should be a failure` | 2 |
| Error Assertions | `should contain an error`, `error message should indicate` | 2 |
| Key Assertions | `should contain "{key}"`, `should contain "{key}" with value` (str + int) | 3 |
| Field Assertions | `field should be` (str, int, null, `[]`, json) | 5 |
| Other | `content type should be`, `should contain prompt messages` | 2 |
| **Total** | | **25** |

### Context Variable Chaining (v3 feature)

For integration tests, the prebuilt steps support explicit data chaining between MCP calls via saved context variables:

```gherkin
@chain-of-calls
Scenario: Create a task then retrieve project tasks
  When the MCP Client calls the tool "add_task" with parameters
    | parameter  | value       |
    | token      | test-token  |
    | project_id | proj-1      |
    | title      | Test Task   |
  Then the response should be successful
  And I save the response field "task_id" as "created_task_id"
  When the MCP Client calls the tool "get_task" with saved parameters
    | parameter | saved_variable  |
    | task_id   | created_task_id |
  Then the response should be successful
  And the response should contain "title" with value "Test Task"
```

The `context.saved` dictionary persists across steps within a scenario and is reset in `before_scenario`.

### Environment Hooks (`environment.py`)

| Hook | Purpose |
|------|---------|
| `before_all` | Creates `asyncio` event loop, sets `context.loop` |
| `before_scenario` | Resets `context.response`, `context.error`, `context.is_error`, `context.response_content_type`, `context.saved` |
| `after_scenario` | Stops MCP client subprocess, clears `context.mcp_client` |
| `after_all` | Closes event loop |

---

## mcp-probe-service

A Dockerised FastAPI backend providing two services:

### 1. ChromaDB Code Search

Provides semantic search over the target server's codebase, used during feature generation to give the LLM relevant code context.

| Endpoint | Method | Purpose |
|----------|--------|---------|
| `/api/codebase/index` | POST | Upsert code entities into ChromaDB |
| `/api/codebase/query` | POST | Semantic search (query text → nearest code entities) |
| `/api/codebase/status` | GET | Entity count |
| `/api/codebase` | DELETE | Clear all indexed data |

**Indexing:** Each `CodeEntity` becomes a ChromaDB document with ID `{file_path}::{name}::{start_line}`. ChromaDB's default embedding model provides semantic similarity search.

### 2. Prebuilt Test Scaffolding

Serves the prebuilt test framework files that are written into the target repository.

| Endpoint | Method | Purpose |
|----------|--------|---------|
| `/api/prebuilts` | GET | Returns all `.py` files and `requirements.txt` dependencies |

### Infrastructure

- Docker image: `python:3.12-slim` with `uv` for package management
- Port: 8080
- Persistent ChromaDB storage at `/app/data`
- Prebuilt files served from `/app/prebuilts`

---

## Key Problems and Solutions

### Problem 1: LLM generates non-deterministic step wordings

**Challenge:** Even with the canonical step library in the prompt, LLMs often generate slight variations like "the response contains" instead of "the response should contain".

**Solution (multi-layered):**
1. **Prompt-level:** The `CANONICAL_STEP_LIBRARY` is appended to every generation prompt with the instruction "USE THESE EXACTLY".
2. **Step reuse tracking:** As features are generated sequentially, extracted step patterns from each feature are fed into subsequent generation prompts.
3. **Text normalization:** The `GherkinFormatter` applies regex-based `NORMALIZATION_RULES` to fix known variations.
4. **Canonical validation:** The `FeatureValidator` checks every step against compiled regex patterns and auto-fixes those that can be normalised.
5. **Step deduplication:** The `StepImplementationGenerator` uses AST-based pattern extraction and flexible `patterns_match()` to avoid generating duplicate implementations.

### Problem 2: Error-case scenarios fail silently

**Challenge (pre-v3):** When an MCP tool call raises an exception, `context.response` was never set, so subsequent `Then` assertion steps had nothing to check.

**Solution (v3):** Dual error capture pattern. Every `When` step wraps the MCP call in `try/except`, always setting `context.response` (even to `str(exc)`), `context.error`, and `context.is_error`. MCP-level errors (`isError=True`) are captured without raising. This allows error-case scenarios to assert on error content:

```gherkin
When the MCP Client calls the tool "add_task" with parameters
  | parameter | value |
  | title     |       |
Then the response should contain an error
And the error message should indicate "title is required"
```

### Problem 3: Integration tests require LLM at runtime (non-deterministic)

**Challenge (pre-v3):** Integration tests used `process_query()` which routed through an LLM to decide which tools to call. This made tests flaky and required API keys during execution.

**Solution (v3):** Replace LLM-driven workflows with explicit MCP call chaining via context variables. The `context.saved` dictionary allows passing data between sequential MCP calls deterministically. New step patterns:

- `Then I save the response field "{field}" as "{variable}"`
- `When the MCP Client calls the tool "{tool_name}" with saved parameters`
- `When the MCP Client reads the resource with URI from saved "{variable}"`

### Problem 4: Content type assertions are unreliable

**Challenge (pre-v3):** The content type step guessed `application/json` vs `text/plain` by attempting `json.loads()`.

**Solution (v3):** The `MCPClient.read_resource()` captures the actual MIME type from MCP content item metadata into `last_content_type`. The assertion step checks this metadata first, falling back to JSON inference only when metadata is unavailable.

### Problem 5: Ensuring universal MCP server coverage

**Challenge:** How do we ensure the step library covers test scenarios for *any* MCP server, not just the test server?

**Solution:** The step library is designed around MCP protocol primitives, not server-specific behavior:
- Every MCP tool call goes through `call_tool()` regardless of what the tool does
- Every resource read goes through `read_resource()` regardless of the content
- Assertions are generic (JSON field checks, error detection, content type) not domain-specific
- The LLM generates domain-specific parameter values during planning/generation, but the step patterns are server-agnostic

---

## Data Flow Diagram

```
mcp-probe-service-properties.json
           │
           ▼
    ┌─────────────┐
    │  ProbeConfig │  server_command, transport, service_url
    └──────┬──────┘
           │
           ▼
    ┌─────────────┐     stdio      ┌─────────────────┐
    │  MCPSession  │ ◄──────────► │  Target MCP      │
    └──────┬──────┘               │  Server           │
           │                       └─────────────────┘
           ▼
    ┌─────────────┐                ┌─────────────────┐
    │ MCPDiscoverer│                │  ASTIndexer      │
    └──────┬──────┘                └────────┬────────┘
           │                                │
           ▼                                ▼
    DiscoveryResult                  CodebaseIndex
    (tools, resources, prompts)      (entities, hashes)
           │                                │
           │         ┌──────────────┐       │
           │         │ mcp-probe-   │◄──────┘
           │         │ service      │  POST /api/codebase/index
           │         │ (ChromaDB)   │
           │         └──────┬───────┘
           │                │ POST /api/codebase/query
           ▼                ▼
    ┌─────────────┐   Code Context
    │   Planner   │        │
    │   (LLM)     │        │
    └──────┬──────┘        │
           │               │
           ▼               ▼
    ScenarioPlan[]   ┌──────────────────┐
           │         │ GherkinFeature   │
           │─────────│ Generator (LLM)  │
                     └────────┬─────────┘
                              │
                              ▼
                     .feature files
                              │
                     ┌────────┴─────────┐
                     │  GherkinFormatter │  Normalization
                     └────────┬─────────┘
                              │
                     ┌────────┴─────────┐
                     │ FeatureValidator  │  Canonical compliance
                     └────────┬─────────┘
                              │
                              ▼
                     GherkinFeatureCollection
                              │
               ┌──────────────┴──────────────┐
               │ StepImplementationGenerator  │
               │ (LLM + AST deduplication)    │
               └──────────────┬───────────────┘
                              │
                     Prebuilt steps + generated steps
                              │
                     ┌────────┴─────────┐
                     │   TestExecutor    │  uv venv + behave
                     └────────┬─────────┘
                              │
                              ▼
                     TestExecutionResult
                     (passed/failed/errored/skipped)
```

---

## Technology Stack

| Layer | Technology | Purpose |
|-------|-----------|---------|
| CLI | Typer + Rich | Command-line interface with progress indicators |
| Models | Pydantic v2 | Data validation and serialization |
| LLM | Gemini 2.5 Flash (via LangChain) | Test planning, feature generation, step generation |
| MCP SDK | `mcp` Python package | MCP client sessions and protocol handling |
| Gherkin Parsing | `gherkin-official` | Official Gherkin parser for validation |
| BDD Framework | `behave` | Test execution at runtime |
| Code Search | ChromaDB | Vector similarity search over indexed codebase |
| HTTP Backend | FastAPI + Uvicorn | mcp-probe-service API |
| Package Mgmt | `uv` | Fast venv creation and package installation |
| Containerisation | Docker | mcp-probe-service deployment |

---

## Configuration

The target MCP server must provide a `mcp-probe-service-properties.json` file at its repository root:

```json
{
  "project_code": "mcp-test-server",
  "server_command": "uv run mcp-test-server",
  "transport": "stdio",
  "service_url": "http://localhost:8080"
}
```

| Field | Required | Description |
|-------|----------|-------------|
| `project_code` | No | Identifier for the project |
| `server_command` | Yes | Shell command to start the MCP server |
| `transport` | Yes | Transport type (`stdio`) |
| `service_url` | Yes | URL of the mcp-probe-service instance |

---

## Test Target: mcp-probe-test-server

The reference MCP server used for development and validation of the framework.

**Domain:** Task management system with authentication, projects, and tasks.

| Primitive | Name | Description |
|-----------|------|-------------|
| Tool | `add_task` | Add a task to a project (requires auth token, project ID, title; optional priority, description, assignee, due date, tags) |
| Resource | `project://{project_id}/tasks` | List all tasks for a given project (URI template) |
| Prompt | `Task Review` | Multi-turn prompt for reviewing a task by ID |

**Defect injection:** Environment variables (`DEFECT_MISSING_FIELD`, `DEFECT_WRONG_TYPE`, `DEFECT_CRASH`, `DEFECT_TIMEOUT`, etc.) can activate intentional bugs for testing the test framework itself.

---

## Changelog: v2 → v3

| Area | v2 | v3 |
|------|----|----|
| LLM at runtime | Semantic assertions + `process_query` required LLM during test execution | **Fully removed** — all runtime assertions are deterministic |
| Integration tests | LLM-driven agentic workflows via `process_query` | Explicit MCP call chaining with saved context variables |
| Error handling | Tool call exceptions propagated, breaking error-case scenarios | Dual error capture: `context.response` always set, `context.error` + `context.is_error` |
| Assertion strength | Weak: "failure" and "error" steps only checked response is truthy | Strong: MCP `isError` flag, JSON error key detection, actual MIME type metadata |
| Prebuilt dependencies | `behave`, `mcp`, `langchain-core`, `langchain-google-genai` | `behave`, `mcp` only |
| MCPClient | LLM agent loop (`process_query`, `_fetch_tools_for_llm`, chat history) | Pure MCP client with call logging and error state capture |
| Validation | Text normalization only (GherkinFormatter) | Text normalization + canonical compliance validation (FeatureValidator) |
| Content type | Guessed via `json.loads()` | Captured from MCP content metadata with inference fallback |
