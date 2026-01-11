# MCP-Probe Architecture

> An automated testing framework for validating MCP server correctness, protocol compliance, and functional behavior.

---

## Testing Philosophy

### Approach: Grey-Box Testing

MCP-Probe uses a **grey-box testing** approach that combines knowledge of server internals with black-box execution:

| Phase | Knowledge Used | Execution Method |
|-------|----------------|------------------|
| **Test Generation** | Server source code + MCP client discovery | LLM-driven analysis |
| **Test Execution** | None (black-box) | MCP client interface only |
| **Result Evaluation** | Ground truth from generation phase | Deterministic assertions + LLM oracle |

### Determinism Guarantees

- All test **execution** happens through the standard MCP client interface
- Test cases are stored as static BDD Behave scenarios (reproducible across runs)
- LLM oracles are used **only** in specific `THEN` assertion clauses for semantic relevancy checks
- Oracle outputs are strictly binary (pass/fail) against pre-defined ground truth

---

## Repositories

| Repository | Purpose | Status |
|------------|---------|--------|
| `mcp-probe-service` | Web application for storing tests and viewing test run outcomes (Docker container) | To implement |
| `mcp-probe-pilot` | Test generator, executor, and report generator | To implement |
| `mcp-probe-test-server` | Test server with injectable defects for framework validation | Implemented |

---

## Component Architecture

### System Overview Diagram

```mermaid
flowchart TD
    subgraph generation [Stage 1: Test Generation Phase]
        SRC[Server Source Code] --> SCG[Source Code Generator]
        CLI[MCP Client Discovery] --> CCG[Client Generator]
        SCG -->|scenarios + ground truth| JUDGE[Test Case Judge]
        CCG -->|scenarios + ground truth| JUDGE
        JUDGE --> FUZZ[Fuzzing Module]
        FUZZ --> IMP[Test Implementor]
        IMP --> BDD[BDD Behave Tests]
        FUZZ --> GT[Ground Truth Store]
        JUDGE --> GT
    end
    
    subgraph execution [Stage 2: Test Execution Phase]
        BDD --> RUNNER[Test Runner]
        RUNNER -->|MCP Protocol| SERVER[MCP Server Under Test]
        SERVER --> MW[Compliance Middleware]
        MW --> RUNNER
        RUNNER -->|THEN clauses| ORACLE[LLM Oracle]
        GT --> ORACLE
        ORACLE -->|binary pass/fail| RUNNER
    end
    
    subgraph reporting [Stage 4: Reporting Phase]
        RUNNER --> EVAL[Result Evaluator]
        MW --> COMPLIANCE[Compliance Results]
        EVAL --> REPORT[HTML Report]
        COMPLIANCE --> REPORT
        REPORT --> SERVICE[mcp-probe-service]
    end
```

### LLM Component Responsibilities

| Component | Phase | Input | Output | Description |
|-----------|-------|-------|--------|-------------|
| **Source Code Test Generator** | Generation | Server source code | Test scenarios (Gherkin) + Ground truth | Analyzes implementation to create comprehensive test scenarios including edge cases and **multi-step workflow scenarios** that chain multiple MCP features together, with expected outputs |
| **Client Test Generator** | Generation | MCP discovery results (tools, resources, prompts) | Test scenarios (Gherkin) + Ground truth | Creates single-feature scenarios and **multi-step workflow scenarios** that chain multiple MCP features together, with expected outputs |
| **Test Case Judge** | Generation | Both scenario sets with ground truth | Merged/prioritized scenarios + ground truth | Deduplicates, prioritizes, and validates combined test scenarios while preserving ground truth |
| **Test Implementor** | Generation | BDD scenarios + ground truth | Executable Behave tests | Converts Gherkin scenarios into Python Behave step implementations |
| **Test Result Evaluator** | Execution | Actual output + ground truth | Binary pass/fail | Used in `THEN` clauses for semantic relevancy checks only |

### Non-LLM Components

| Component | Purpose | Input | Output |
|-----------|---------|-------|--------|
| **mcp-probe-service** | Web UI for test storage and result viewing | Test cases, reports | Visual dashboard |
| **Compliance Middleware** | Protocol validation interceptor | All MCP request/response pairs | Compliance violations log |
| **Test Runner** | BDD test executor | Behave test files | Test execution results |
| **Report Generator** | Human-readable output creator | Test results + compliance results | HTML report |

---

## MCP Spec Compliance Engine

The compliance engine validates all MCP server responses against official specifications.

### Validation Layers

| Layer | Checks | Example Violation |
|-------|--------|-------------------|
| **JSON-RPC 2.0** | Protocol structure | Missing `jsonrpc: "2.0"` field |
| **JSON-RPC 2.0** | Error format | Error object without `code` field |
| **MCP Schema** | Tool response format | `content` not an array |
| **MCP Schema** | Content types | Unknown content type |
| **MCP Schema** | URI format | Invalid resource URI |
| **MCP Schema** | Required fields | Tool result missing `content` |

### Middleware Operation

The compliance middleware intercepts all communication between the test runner and the MCP server:

1. Captures every request/response pair
2. Validates against JSON-RPC 2.0 specification
3. Validates against MCP schema
4. Logs all violations with request context
5. Passes results to report generator

---

## Failure Classification

Test failures are categorized to distinguish between server issues and test implementation problems.

| Classification | Definition | Server Response Behavior |
|----------------|------------|--------------------------|
| **Graceful Failure** | Server correctly handles invalid input | Returns proper JSON-RPC error code (e.g., `-32602 Invalid params`) |
| **Critical Failure** | Server cannot handle the condition | Crashes, times out, returns stack trace, or hangs |
| **Schema Violation** | Response structure is invalid | Missing required fields, wrong types, malformed content |
| **Functional Failure** | Logic error in server implementation | Incorrect output for valid input |

> **Reference**: See `fault-taxonomy.md` for detailed fault category definitions and attributes.

---

## Fuzzing Strategy

Fuzzing techniques are applied **after** the Test Case Judge unifies source-based and client-based test scenarios. This reduces overhead by avoiding duplicate fuzz cases across the two generation paths.

### Fuzzing Techniques

| Technique | Description | Example |
|-----------|-------------|---------|
| **Invalid Type Injection** | Provide wrong data types for parameters | String where integer expected |
| **Boundary Values** | Test limits of acceptable values | Empty strings, `MAX_INT`, negative numbers |
| **Null/Missing Values** | Omit required parameters or pass null | `{"name": null}` or missing field |
| **Malformed JSON** | Invalid JSON in tool arguments | Unclosed braces, invalid escape sequences |
| **Overflow Values** | Exceed expected size limits | 10MB string for name field |

### Expected Outcomes

- **Valid fuzz inputs**: Server should return appropriate JSON-RPC error codes
- **Invalid server behavior**: Crashes, stack traces, or unhandled exceptions indicate Critical Failures

---

## Ground Truth Concept

Ground truth is established during test generation to enable deterministic evaluation during execution.

### Ground Truth Components

| Component | Description | Example |
|-----------|-------------|---------|
| **Expected Output Schema** | Structure of valid response | `{"type": "object", "properties": {...}}` |
| **Expected Value Ranges** | Acceptable output values | `temperature >= 0 AND temperature <= 100` |
| **Semantic Reference** | Natural language description of correct behavior | "Should return current weather for specified city" |
| **Sample Valid Output** | Concrete example of correct response | `{"city": "London", "temp": 15, "unit": "celsius"}` |

### Usage in Assertions

```gherkin
Scenario: Get weather returns valid data
  Given the MCP server is running
  When I call tool "get_weather" with arguments {"city": "London"}
  Then the response should contain a "temp" field
  And the response should be semantically relevant to "current weather in London"
```

- Line 4: Deterministic assertion (schema check)
- Line 5: LLM oracle assertion (binary relevancy check against ground truth)

---

## Workflow Scenario Generation

Beyond single-feature test scenarios, the Client Test Generator produces **workflow scenarios** that chain multiple MCP features together to test realistic usage patterns.

### Workflow Characteristics

| Aspect | Description |
|--------|-------------|
| **Multi-step execution** | Scenarios involve 2+ MCP calls in sequence |
| **Data dependencies** | Output from one step feeds into subsequent steps (e.g., auth token used in later calls) |
| **Cross-feature testing** | Combines tools, resources, prompts, sampling, and elicitation in single scenarios |
| **Failure propagation** | Tests that workflows fail gracefully when early steps fail |

### Detected Workflow Patterns

The generator analyzes server capabilities to identify chainable patterns:

| Pattern | Description | Example |
|---------|-------------|---------|
| **Authentication chains** | Login → use token for subsequent operations | `auth_login` → `create_project` |
| **Create-then-use** | Create entity → perform operations on it | `create_project` → `add_task` |
| **Read-then-act** | Read resource → use data in tool call | read config → configure system |
| **Sampling workflows** | Tools that trigger LLM sampling through client | `generate_summary` (with sampling) |
| **Elicitation workflows** | Tools requiring user confirmation | `delete_project` (with elicitation) |

### Workflow Scenario Example

```gherkin
Feature: Workflow - Authentication and Project Creation
  # Ground Truth ID: gt_workflow_auth_and_project_creation

  Scenario: Complete authentication and project creation workflow
    Given the MCP server is running
    # Step 1: Authenticate
    When I call tool "auth_login" with arguments {"username": "admin", "password": "secret"}
    And I store the "token" from the result as "auth_token"
    # Step 2: Create project using auth token
    When I call tool "create_project" with arguments {"token": "{auth_token}", "name": "Test Project"}
    And I store the "project_id" from the result as "new_project_id"
    # Step 3: Add task to project
    When I call tool "add_task" with arguments {"token": "{auth_token}", "project_id": "{new_project_id}", "title": "First Task"}
    Then the workflow should complete successfully
    And all steps should match ground truth "gt_workflow_auth_and_project_creation"

  Scenario: Workflow fails gracefully on invalid authentication
    Given the MCP server is running
    When I call tool "auth_login" with arguments {"username": "invalid", "password": "wrong"}
    Then the workflow should fail at step 1
    And subsequent steps should not execute
```

### Workflow Ground Truth

Workflow ground truth captures expected behavior across the entire chain:

| Component | Description |
|-----------|-------------|
| **Step sequence** | Ordered list of expected steps with action types |
| **Data flow** | Expected data passed between steps |
| **Success criteria** | Conditions for workflow completion |
| **Failure modes** | Expected behavior when specific steps fail |

---

## Process Flow

### Stage 0: Prepare and Start Up mcp-probe-service

| Step | Action | Artifact |
|------|--------|----------|
| 0.1 | Start mcp-probe-service Docker container | Running service |
| 0.2 | Register MCP server project | Project entry in service |
| 0.3 | Create `mcp-probe-service-properties.json` in server source | Configuration file |

**Configuration File**: `mcp-probe-service-properties.json`
```json
{
  "project_code": "my-mcp-server",
  "server_command": "python -m my_server",
  "transport": "stdio",
  "regenerate_tests": false
}
```

### Test Generation Lifecycle

| Scenario | Behavior |
|----------|----------|
| **First Run** | Framework automatically generates and stores test cases |
| **Subsequent Runs** | Uses existing stored test cases (no regeneration) |
| **New Features Added** | Set `"regenerate_tests": true` to trigger full test regeneration |
| **One-Time Regeneration** | Flag is auto-reset to `false` after regeneration completes |

**Alternative**: Users can also trigger regeneration via CLI flag or API endpoint without modifying the config file.

### Stage 1: Test Case Generation

> **Note**: This stage only runs on first execution or when `regenerate_tests` is enabled. Otherwise, stored tests are used directly.

| Step | Component | Action | Output |
|------|-----------|--------|--------|
| 1.1 | Source Code Test Generator | Analyze server source code | Test scenarios (source-based) + ground truth |
| 1.2 | Client Test Generator | Connect to server, discover capabilities | Test scenarios (client-based) + ground truth |
| 1.3 | Test Case Judge | Compare and merge scenario sets | Unified scenario set + merged ground truth |
| 1.4 | Fuzzing Module | Apply fuzzing to unified scenarios | Unified + fuzz scenarios (with fuzz ground truth) |
| 1.5 | Test Implementor | Convert scenarios to BDD Behave tests | Python test files |
| 1.6 | mcp-probe-service | Store test cases and ground truth | Persisted tests + ground truth store |

**Ground Truth Generation**: Each generator produces ground truth alongside test scenarios, leveraging the context available during generation (source code analysis or capability discovery). The Judge preserves and merges ground truth when deduplicating scenarios.

**Fuzzing Integration**: Fuzzing is applied in step 1.4 **after** scenarios are unified to reduce overhead and avoid duplicate fuzz cases. The Fuzzing Module generates appropriate ground truth for fuzz test cases (typically expected error responses).

### Stage 2: Execute Tests

| Step | Component | Action | Output |
|------|-----------|--------|--------|
| 2.1 | Test Runner | Start MCP server under test | Running server |
| 2.2 | Test Runner | Execute Behave test suite | Test execution log |
| 2.3 | Compliance Middleware | Intercept and validate all MCP traffic | Compliance log |
| 2.4 | LLM Oracle | Evaluate semantic assertions (THEN clauses) | Binary pass/fail per assertion |

### Stage 3: Verify Results

| Step | Action | Outcome |
|------|--------|---------|
| 3.1 | Analyze test failures | Categorize as server bug or test bug |
| 3.2 | If test implementation error | Re-process those tests and re-execute |
| 3.3 | If server error | Record as valid defect finding |

### Stage 4: Report Generation

| Step | Component | Action | Output |
|------|-----------|--------|--------|
| 4.1 | Report Generator | Aggregate test results | Test summary |
| 4.2 | Report Generator | Aggregate compliance results | Compliance summary |
| 4.3 | Report Generator | Create HTML report | `report.html` |
| 4.4 | mcp-probe-service | Receive and store report | Viewable dashboard |

---

## Evaluation Metrics

### Primary Metrics

| Metric | Definition | Target |
|--------|------------|--------|
| **Fault Detection Ratio** | % of injected/actual bugs successfully identified | > 80% |
| **Operational Coverage** | % of server operations (tools, resources, prompts) exercised | 100% |
| **Answer Relevance** | Binary: Does output match ground truth semantically? | Per-assertion |
| **Answer Format Compliance** | Binary: Is output schema-compliant? | Per-response |

### Secondary Metrics

| Metric | Definition | Purpose |
|--------|------------|---------|
| **Test Generation Time** | Time to generate full test suite | Performance baseline |
| **Execution Time** | Time to run full test suite | CI/CD feasibility |
| **False Positive Rate** | % of reported failures that are test bugs | Quality indicator |

---

## Server Primitive Coverage

The framework must test all MCP primitives:

### Server Primitives

| Primitive | Description | Test Coverage |
|-----------|-------------|---------------|
| **Tools** | Functions the LLM can call | Functional tests, fuzz tests, schema validation |
| **Resources** | Read-only data sources | Access tests, URI validation, content type checks |
| **Prompts** | Pre-built instruction templates | Template validation, parameter substitution |

### Client Primitives (Server-Initiated)

| Primitive | Description | Test Coverage |
|-----------|-------------|---------------|
| **Sampling** | Server requests LLM completions through client | Request format validation, response handling |
| **Roots** | Client specifies accessible directories | Boundary testing, permission validation |
| **Elicitation** | Server requests structured info from users | Schema validation, timeout handling |

---

## Constraints and Scope

### Current Implementation Scope

| Aspect | Scope |
|--------|-------|
| **Transport** | stdio only |
| **Server Language** | Python only |
| **Deployment** | Tekton pipeline on Kubernetes |
| **Service Hosting** | Local Docker container |

### Future Extensions

- SSE transport support
- Multi-language server support (Node.js, Go)
- Cloud-hosted mcp-probe-service

---

## Development Guidelines

### Code Management

- Use Git for version control
- Use `uv` for Python project management

### Code Style

- Follow PEP 8
- Use type hints (Python 3.10+ features)
- Maximum line length: 100 characters

### Testing Requirements

- Unit tests for all modules
- Integration tests for end-to-end flows
- Target: 80%+ code coverage
- All tests must be deterministic

### Documentation

- Google-style docstrings for all public functions/classes
- README.md with quick start guide
- Examples in `examples/` directory

---

## Related Documents

| Document | Purpose |
|----------|---------|
| `fault-taxonomy.md` | Detailed fault category definitions and attributes |
| `mcp-probe-service-api.md` | API specification for the service |
| `test-case-schema.md` | JSON schema for test case format |

