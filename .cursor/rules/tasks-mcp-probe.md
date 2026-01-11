# MCP-Probe Implementation Tasks

> Implementation task list for mcp-probe-pilot and mcp-probe-service based on [architecture_v2.md](../architecture_v2.md)

---

## Relevant Files

### mcp-probe-pilot

- `mcp-probe-pilot/pyproject.toml` - Project configuration and dependencies
- `mcp-probe-pilot/README.md` - Project documentation
- `mcp-probe-pilot/src/mcp_probe_pilot/__init__.py` - Package initialization
- `mcp-probe-pilot/src/mcp_probe_pilot/cli.py` - Command-line interface entry point
- `mcp-probe-pilot/src/mcp_probe_pilot/config.py` - Configuration management
- `mcp-probe-pilot/src/mcp_probe_pilot/discovery/__init__.py` - MCP client discovery module
- `mcp-probe-pilot/src/mcp_probe_pilot/discovery/client.py` - MCP client for server discovery
- `mcp-probe-pilot/src/mcp_probe_pilot/discovery/models.py` - Discovery data models
- `mcp-probe-pilot/src/mcp_probe_pilot/discovery/README.md` - Discovery module documentation
- `mcp-probe-pilot/src/mcp_probe_pilot/generators/__init__.py` - Test generators package
- `mcp-probe-pilot/src/mcp_probe_pilot/generators/README.md` - Generators module documentation
- `mcp-probe-pilot/src/mcp_probe_pilot/generators/source_code_generator.py` - LLM-based source code test generator
- `mcp-probe-pilot/src/mcp_probe_pilot/generators/client_generator.py` - LLM-based client discovery test generator
- `mcp-probe-pilot/src/mcp_probe_pilot/generators/test_case_judge.py` - LLM-based test case merger and prioritizer
- `mcp-probe-pilot/src/mcp_probe_pilot/generators/test_implementor.py` - LLM-based BDD test implementor
- `mcp-probe-pilot/src/mcp_probe_pilot/fuzzing/__init__.py` - Fuzzing module package
- `mcp-probe-pilot/src/mcp_probe_pilot/fuzzing/strategies.py` - Fuzzing strategy implementations
- `mcp-probe-pilot/src/mcp_probe_pilot/fuzzing/generators.py` - Fuzz input generators
- `mcp-probe-pilot/src/mcp_probe_pilot/fuzzing/README.md` - Fuzzing module documentation
- `mcp-probe-pilot/src/mcp_probe_pilot/ground_truth/__init__.py` - Ground truth store package
- `mcp-probe-pilot/src/mcp_probe_pilot/ground_truth/store.py` - Ground truth storage and retrieval
- `mcp-probe-pilot/src/mcp_probe_pilot/ground_truth/models.py` - Ground truth data models
- `mcp-probe-pilot/src/mcp_probe_pilot/ground_truth/README.md` - Ground truth module documentation
- `mcp-probe-pilot/src/mcp_probe_pilot/compliance/__init__.py` - Compliance middleware package
- `mcp-probe-pilot/src/mcp_probe_pilot/compliance/middleware.py` - Protocol validation interceptor
- `mcp-probe-pilot/src/mcp_probe_pilot/compliance/jsonrpc_validator.py` - JSON-RPC 2.0 validation
- `mcp-probe-pilot/src/mcp_probe_pilot/compliance/mcp_schema_validator.py` - MCP schema validation
- `mcp-probe-pilot/src/mcp_probe_pilot/compliance/README.md` - Compliance module documentation
- `mcp-probe-pilot/src/mcp_probe_pilot/runner/__init__.py` - Test runner package
- `mcp-probe-pilot/src/mcp_probe_pilot/runner/executor.py` - BDD Behave test executor
- `mcp-probe-pilot/src/mcp_probe_pilot/runner/server_manager.py` - MCP server lifecycle management
- `mcp-probe-pilot/src/mcp_probe_pilot/runner/README.md` - Runner module documentation
- `mcp-probe-pilot/src/mcp_probe_pilot/oracle/__init__.py` - LLM oracle package
- `mcp-probe-pilot/src/mcp_probe_pilot/oracle/evaluator.py` - Semantic assertion evaluator
- `mcp-probe-pilot/src/mcp_probe_pilot/oracle/README.md` - Oracle module documentation
- `mcp-probe-pilot/src/mcp_probe_pilot/results/__init__.py` - Result evaluation package
- `mcp-probe-pilot/src/mcp_probe_pilot/results/classifier.py` - Failure classification logic
- `mcp-probe-pilot/src/mcp_probe_pilot/results/models.py` - Result data models
- `mcp-probe-pilot/src/mcp_probe_pilot/results/verifier.py` - Test verification and re-execution loop
- `mcp-probe-pilot/src/mcp_probe_pilot/results/README.md` - Results module documentation
- `mcp-probe-pilot/src/mcp_probe_pilot/reporting/__init__.py` - Report generation package
- `mcp-probe-pilot/src/mcp_probe_pilot/reporting/generator.py` - HTML report generator
- `mcp-probe-pilot/src/mcp_probe_pilot/reporting/templates/` - HTML report templates directory
- `mcp-probe-pilot/src/mcp_probe_pilot/reporting/README.md` - Reporting module documentation
- `mcp-probe-pilot/tests/` - Unit tests directory
- `mcp-probe-pilot/tests/conftest.py` - Pytest fixtures
- `mcp-probe-pilot/tests/test_discovery.py` - Tests for discovery module
- `mcp-probe-pilot/tests/test_generators.py` - Tests for generator modules
- `mcp-probe-pilot/tests/test_fuzzing.py` - Tests for fuzzing module
- `mcp-probe-pilot/tests/test_compliance.py` - Tests for compliance middleware
- `mcp-probe-pilot/tests/test_runner.py` - Tests for test runner
- `mcp-probe-pilot/tests/test_oracle.py` - Tests for LLM oracle
- `mcp-probe-pilot/tests/test_results.py` - Tests for result classification
- `mcp-probe-pilot/tests/test_verifier.py` - Tests for test verification and re-execution
- `mcp-probe-pilot/tests/test_reporting.py` - Tests for report generation

### mcp-probe-service

- `mcp-probe-service/pyproject.toml` - Project configuration and dependencies
- `mcp-probe-service/README.md` - Project documentation
- `mcp-probe-service/Dockerfile` - Docker container configuration
- `mcp-probe-service/docker-compose.yml` - Docker Compose configuration
- `mcp-probe-service/src/mcp_probe_service/__init__.py` - Package initialization
- `mcp-probe-service/src/mcp_probe_service/main.py` - FastAPI application entry point
- `mcp-probe-service/src/mcp_probe_service/config.py` - Service configuration
- `mcp-probe-service/src/mcp_probe_service/api/__init__.py` - API routes package
- `mcp-probe-service/src/mcp_probe_service/api/projects.py` - Project management endpoints
- `mcp-probe-service/src/mcp_probe_service/api/tests.py` - Test case endpoints
- `mcp-probe-service/src/mcp_probe_service/api/reports.py` - Report endpoints
- `mcp-probe-service/src/mcp_probe_service/api/README.md` - API module documentation
- `mcp-probe-service/src/mcp_probe_service/models/__init__.py` - Data models package
- `mcp-probe-service/src/mcp_probe_service/models/project.py` - Project data model
- `mcp-probe-service/src/mcp_probe_service/models/test_case.py` - Test case data model
- `mcp-probe-service/src/mcp_probe_service/models/report.py` - Report data model
- `mcp-probe-service/src/mcp_probe_service/models/README.md` - Models module documentation
- `mcp-probe-service/src/mcp_probe_service/storage/__init__.py` - Storage layer package
- `mcp-probe-service/src/mcp_probe_service/storage/database.py` - Database connection management
- `mcp-probe-service/src/mcp_probe_service/storage/repositories.py` - Data access layer
- `mcp-probe-service/src/mcp_probe_service/storage/README.md` - Storage module documentation
- `mcp-probe-service/src/mcp_probe_service/dashboard/__init__.py` - Dashboard package
- `mcp-probe-service/src/mcp_probe_service/dashboard/views.py` - Dashboard view handlers
- `mcp-probe-service/src/mcp_probe_service/dashboard/README.md` - Dashboard module documentation
- `mcp-probe-service/src/mcp_probe_service/static/` - Static assets directory
- `mcp-probe-service/src/mcp_probe_service/templates/` - Jinja2 templates directory
- `mcp-probe-service/tests/` - Unit tests directory
- `mcp-probe-service/tests/conftest.py` - Pytest fixtures
- `mcp-probe-service/tests/test_api.py` - API endpoint tests
- `mcp-probe-service/tests/test_storage.py` - Storage layer tests
- `mcp-probe-service/tests/test_models.py` - Data model tests

### Notes

- Unit tests should be placed in the `tests/` directory of each repository
- Use `pytest` to run tests: `pytest` or `pytest tests/`
- Use `uv` for Python project management
- Follow PEP 8 style guide with 100 character line limit
- All public functions/classes require Google-style docstrings
- Target 80%+ code coverage

---

## Instructions for Completing Tasks

**IMPORTANT:** As you complete each task, you must check it off in this markdown file by changing `- [ ]` to `- [x]`. This helps track progress and ensures you don't skip any steps.

Example:
- `- [ ] 1.1 Read file` → `- [x] 1.1 Read file` (after completing)

Update the file after completing each sub-task, not just after completing an entire parent task.

---

## Tasks

### MVP Scope Summary

Tasks marked with **[MVP]** are required for the Minimum Viable Product. The MVP focuses on:

| Component | MVP Status | Notes |
|-----------|------------|-------|
| mcp-probe-pilot setup | ✅ Included | Full setup required |
| MCP Client Discovery | ✅ Included | Essential for test generation |
| Client Test Generator | ✅ Included | Primary test generation method |
| Source Code Test Generator | ❌ Excluded | Can use client discovery only |
| Test Case Judge | ❌ Excluded | Not needed with single generator |
| Fuzzing Module | ⚠️ Partial | Core strategies only (3 of 5) |
| Test Implementor | ✅ Included | Essential for BDD tests |
| Ground Truth Store | ✅ Included | Required for assertions |
| Compliance Middleware | ⚠️ Partial | Core validation only |
| Test Runner | ✅ Included | Essential for execution |
| LLM Oracle | ⚠️ Partial | Core evaluation, excludes confidence scoring |
| Result Classification | ⚠️ Partial | Excludes re-execution loop |
| Report Generator | ⚠️ Partial | Local HTML only, no service integration |
| mcp-probe-service | ❌ Excluded | Full Phase 5 deferred |
| CLI | ⚠️ Partial | Core commands only |
| Integration Tests | ⚠️ Partial | Basic tests only |
| Documentation | ⚠️ Partial | README and basic example only |

**Excluded from MVP:** TEST_IMPLEMENTATION_ERROR re-processing loop (Task 13.5)

---

### Phase 1: Project Setup

- [x] 1.0 Initialize mcp-probe-pilot repository structure [MVP]
  - [x] 1.1 Create `pyproject.toml` with project metadata, dependencies (mcp, pydantic, python-dotenv, behave, openai/anthropic), and dev dependencies (pytest, pytest-asyncio, ruff, black, mypy) [MVP]
  - [x] 1.2 Create `README.md` with project overview, installation instructions, and usage examples [MVP]
  - [x] 1.3 Create source directory structure: `src/mcp_probe_pilot/` with `__init__.py` [MVP]
  - [x] 1.4 Create tests directory structure: `tests/` with `__init__.py` and `conftest.py` [MVP]
  - [x] 1.5 Create `src/mcp_probe_pilot/config.py` for configuration management (loading `mcp-probe-service-properties.json`) [MVP]
  - [x] 1.6 Verify project installs correctly with `uv sync` [MVP]

- [x] 2.0 Initialize mcp-probe-service repository structure
  - [x] 2.1 Create `pyproject.toml` with project metadata and dependencies (fastapi, uvicorn, pydantic, sqlalchemy, jinja2)
  - [x] 2.2 Create `README.md` with project overview and API documentation
  - [x] 2.3 Create source directory structure: `src/mcp_probe_service/` with `__init__.py`
  - [x] 2.4 Create tests directory structure: `tests/` with `__init__.py` and `conftest.py`
  - [x] 2.5 Create `Dockerfile` for containerization
  - [x] 2.6 Create `docker-compose.yml` for local development
  - [x] 2.7 Verify project installs and Docker builds correctly

### Phase 2: mcp-probe-pilot Core Components

- [x] 3.0 Implement MCP Client Discovery module [MVP]
  - [x] 3.1 Create `src/mcp_probe_pilot/discovery/__init__.py` package [MVP]
  - [x] 3.2 Create `src/mcp_probe_pilot/discovery/client.py` with `MCPDiscoveryClient` class [MVP]
  - [x] 3.3 Implement `connect()` method to establish stdio connection to MCP server [MVP]
  - [x] 3.4 Implement `discover_tools()` method to list all available tools with their schemas [MVP]
  - [x] 3.5 Implement `discover_resources()` method to list all available resources [MVP]
  - [x] 3.6 Implement `discover_prompts()` method to list all available prompts [MVP]
  - [x] 3.7 Implement `get_server_info()` method to retrieve server metadata [MVP]
  - [x] 3.8 Create `tests/test_discovery.py` with unit tests for discovery client [MVP]
  - [x] 3.9 Test discovery against mcp-probe-test-server [MVP]
  - [x] 3.10 Create `src/mcp_probe_pilot/discovery/README.md` with module documentation [MVP]

- [ ] 4.0 Implement Source Code Test Generator (LLM component)
  - [ ] 4.1 Create `src/mcp_probe_pilot/generators/__init__.py` package
  - [ ] 4.2 Create `src/mcp_probe_pilot/generators/base.py` with abstract `TestGenerator` base class
  - [ ] 4.3 Create `src/mcp_probe_pilot/generators/source_code_generator.py` with `SourceCodeTestGenerator` class
  - [ ] 4.4 Implement `analyze_source()` method to read and parse server source code
  - [ ] 4.5 Implement `generate_scenarios()` method to produce Gherkin test scenarios from source analysis
  - [ ] 4.6 Design and implement LLM prompt template for source code analysis
  - [ ] 4.7 Implement structured output parsing for generated Gherkin scenarios
  - [ ] 4.8 Implement `generate_workflow_scenarios()` method to produce multi-step chained scenarios (auth chains, create-then-use, read-then-act, sampling/elicitation workflows)
  - [ ] 4.9 Create `tests/test_generators.py` with unit tests for source code generator
  - Note: Module README should be covered by Task 5.8 (generators module)

- [x] 5.0 Implement Client Test Generator (LLM component) [MVP]
  - [x] 5.1 Create `src/mcp_probe_pilot/generators/client_generator.py` with `ClientTestGenerator` class [MVP]
  - [x] 5.2 Implement `generate_scenarios()` method that takes discovery results as input [MVP]
  - [x] 5.3 Design and implement LLM prompt template for generating tests from tool/resource/prompt schemas [MVP]
  - [x] 5.4 Generate test scenarios for each discovered tool including happy path and error cases [MVP]
  - [x] 5.5 Generate test scenarios for each discovered resource [MVP]
  - [x] 5.6 Generate test scenarios for each discovered prompt [MVP]
  - [x] 5.7 Implement `generate_workflow_scenarios()` method to produce multi-step chained scenarios (auth chains, create-then-use, read-then-act, sampling/elicitation workflows) [MVP]
  - [x] 5.8 Add unit tests for client test generator [MVP]
  - [x] 5.9 Create `src/mcp_probe_pilot/generators/README.md` with module documentation [MVP]

- [ ] 6.0 Implement Test Case Judge (LLM component)
  - [ ] 6.1 Create `src/mcp_probe_pilot/generators/test_case_judge.py` with `TestCaseJudge` class
  - [ ] 6.2 Implement `merge_scenarios()` method to combine source-based and client-based scenarios
  - [ ] 6.3 Implement `deduplicate()` method to identify and remove duplicate test scenarios
  - [ ] 6.4 Implement `prioritize()` method to rank scenarios by importance/coverage
  - [ ] 6.5 Design and implement LLM prompt template for scenario comparison and merging
  - [ ] 6.6 Implement `validate_scenarios()` method to ensure Gherkin syntax correctness
  - [ ] 6.7 Add unit tests for test case judge
  - Note: Module README should be covered by Task 5.8 (generators module)

- [x] 7.0 Implement Fuzzing Module [MVP - core strategies only]
  - [x] 7.1 Create `src/mcp_probe_pilot/fuzzing/__init__.py` package [MVP]
  - [x] 7.2 Create `src/mcp_probe_pilot/fuzzing/strategies.py` with fuzzing strategy classes [MVP]
  - [x] 7.3 Implement `InvalidTypeStrategy` for type mismatch fuzzing (string where int expected, etc.) [MVP]
  - [x] 7.4 Implement `BoundaryValueStrategy` for boundary value testing (empty strings, MAX_INT, negative numbers) [MVP]
  - [x] 7.5 Implement `NullMissingStrategy` for null/missing parameter fuzzing [MVP]
  - [ ] 7.6 Implement `MalformedJsonStrategy` for invalid JSON input fuzzing
  - [ ] 7.7 Implement `OverflowStrategy` for size limit testing (large strings, arrays)
  - [x] 7.8 Create `src/mcp_probe_pilot/fuzzing/generators.py` with `FuzzScenarioGenerator` class [MVP]
  - [x] 7.9 Implement `apply_fuzzing()` method to generate fuzz scenarios from base scenarios [MVP]
  - [x] 7.10 Add unit tests for fuzzing module with expected outcomes [MVP]
  - [x] 7.11 Create `src/mcp_probe_pilot/fuzzing/README.md` with module documentation [MVP]

- [x] 8.0 Implement Test Implementor (LLM component) [MVP]
  - [x] 8.1 Create `src/mcp_probe_pilot/generators/test_implementor.py` with `TestImplementor` class [MVP]
  - [x] 8.2 Implement `generate_feature_files()` method to create Behave `.feature` files from Gherkin scenarios [MVP]
  - [x] 8.3 Implement `generate_step_definitions()` method to create Python step implementation files [MVP]
  - [x] 8.4 Design and implement LLM prompt template for step definition generation [MVP]
  - [x] 8.5 Create reusable step definition templates for common MCP operations (call tool, read resource, etc.) [MVP]
  - [x] 8.6 Implement `generate_environment()` method to create Behave `environment.py` with hooks [MVP]
  - [x] 8.7 Add unit tests for test implementor [MVP]
  - Note: Module README should be covered by Task 5.8 (generators module)

- [x] 9.0 Implement Ground Truth Store [MVP]
  - [x] 9.1 Create `src/mcp_probe_pilot/ground_truth/__init__.py` package [MVP]
  - [x] 9.2 Create `src/mcp_probe_pilot/ground_truth/models.py` with `GroundTruth` data model [MVP]
  - [x] 9.3 Define ground truth schema: expected_output_schema, expected_value_ranges, semantic_reference, sample_valid_output [MVP]
  - [x] 9.4 Create `src/mcp_probe_pilot/ground_truth/store.py` with `GroundTruthStore` class [MVP]
  - [x] 9.5 Implement `save()` method to persist ground truth for a scenario [MVP]
  - [x] 9.6 Implement `load()` method to retrieve ground truth by scenario ID [MVP]
  - [x] 9.7 Implement `update()` method to modify existing ground truth [MVP]
  - [x] 9.8 Implement file-based storage (JSON) for ground truth data [MVP]
  - [x] 9.9 Add unit tests for ground truth store [MVP]
  - [x] 9.10 Create `src/mcp_probe_pilot/ground_truth/README.md` with module documentation [MVP]

### Phase 3: mcp-probe-pilot Execution Components

- [ ] 10.0 Implement Compliance Middleware (JSON-RPC 2.0 + MCP Schema validation) [MVP]
  - [ ] 10.1 Create `src/mcp_probe_pilot/compliance/__init__.py` package [MVP]
  - [ ] 10.2 Create `src/mcp_probe_pilot/compliance/jsonrpc_validator.py` with `JsonRpcValidator` class [MVP]
  - [ ] 10.3 Implement JSON-RPC 2.0 structure validation (jsonrpc field, id, method, params, result, error) [MVP]
  - [ ] 10.4 Implement JSON-RPC error format validation (code, message, data fields) [MVP]
  - [ ] 10.5 Create `src/mcp_probe_pilot/compliance/mcp_schema_validator.py` with `McpSchemaValidator` class [MVP]
  - [ ] 10.6 Implement tool response format validation (content array, content types) [MVP]
  - [ ] 10.7 Implement resource URI format validation
  - [ ] 10.8 Implement required fields validation for all MCP message types
  - [ ] 10.9 Create `src/mcp_probe_pilot/compliance/middleware.py` with `ComplianceMiddleware` class [MVP]
  - [ ] 10.10 Implement request/response interception for all MCP traffic [MVP]
  - [ ] 10.11 Implement violation logging with request context [MVP]
  - [ ] 10.12 Add unit tests for all validators [MVP]
  - [ ] 10.13 Create `src/mcp_probe_pilot/compliance/README.md` with module documentation [MVP]

- [ ] 11.0 Implement Test Runner (BDD Behave executor) [MVP]
  - [ ] 11.1 Create `src/mcp_probe_pilot/runner/__init__.py` package [MVP]
  - [ ] 11.2 Create `src/mcp_probe_pilot/runner/server_manager.py` with `ServerManager` class [MVP]
  - [ ] 11.3 Implement `start_server()` method to launch MCP server under test via stdio [MVP]
  - [ ] 11.4 Implement `stop_server()` method for graceful shutdown [MVP]
  - [ ] 11.5 Implement health check and timeout handling for server startup [MVP]
  - [ ] 11.6 Create `src/mcp_probe_pilot/runner/executor.py` with `TestExecutor` class [MVP]
  - [ ] 11.7 Implement `run_tests()` method to execute Behave test suite [MVP]
  - [ ] 11.8 Integrate compliance middleware with test execution [MVP]
  - [ ] 11.9 Implement test result collection and aggregation [MVP]
  - [ ] 11.10 Add unit tests for test runner [MVP]
  - [ ] 11.11 Create `src/mcp_probe_pilot/runner/README.md` with module documentation [MVP]

- [ ] 12.0 Implement LLM Oracle for semantic assertions [MVP]
  - [ ] 12.1 Create `src/mcp_probe_pilot/oracle/__init__.py` package [MVP]
  - [ ] 12.2 Create `src/mcp_probe_pilot/oracle/evaluator.py` with `SemanticEvaluator` class [MVP]
  - [ ] 12.3 Design LLM prompt template for semantic relevancy evaluation [MVP]
  - [ ] 12.4 Implement `evaluate()` method that takes actual output and ground truth, returns binary pass/fail [MVP]
  - [ ] 12.5 Implement response parsing to extract pass/fail decision from LLM response [MVP]
  - [ ] 12.6 Implement confidence scoring for oracle decisions
  - [ ] 12.7 Create Behave step definition: `Then the response should be semantically relevant to "{description}"` [MVP]
  - [ ] 12.8 Add unit tests for oracle evaluator [MVP]
  - [ ] 12.9 Create `src/mcp_probe_pilot/oracle/README.md` with module documentation [MVP]

- [ ] 13.0 Implement Result Evaluator and Failure Classification [MVP]
  - [ ] 13.1 Create `src/mcp_probe_pilot/results/__init__.py` package [MVP]
  - [ ] 13.2 Create `src/mcp_probe_pilot/results/models.py` with result data models [MVP]
  - [ ] 13.3 Define `FailureClassification` enum: GRACEFUL_FAILURE, CRITICAL_FAILURE, SCHEMA_VIOLATION, FUNCTIONAL_FAILURE, TEST_IMPLEMENTATION_ERROR [MVP]
  - [ ] 13.4 Create `src/mcp_probe_pilot/results/classifier.py` with `FailureClassifier` class [MVP]
  - [ ] 13.5 Implement `classify()` method to categorize test failures [MVP]
  - [ ] 13.6 Implement graceful failure detection (proper JSON-RPC error codes like -32602) [MVP]
  - [ ] 13.7 Implement critical failure detection (crashes, timeouts, stack traces, hangs) [MVP]
  - [ ] 13.8 Implement schema violation detection (from compliance middleware results) [MVP]
  - [ ] 13.9 Implement functional failure detection (logic errors with valid output format) [MVP]
  - [ ] 13.10 Implement test implementation error detection (test bug vs server bug classification)
  - [ ] 13.11 Add unit tests for failure classifier [MVP]
  - [ ] 13.12 Create `src/mcp_probe_pilot/results/README.md` with module documentation [MVP]

- [ ] 13.5 Implement Test Verification and Re-execution Loop (Stage 3)
  - [ ] 13.5.1 Create `src/mcp_probe_pilot/results/verifier.py` with `TestVerifier` class
  - [ ] 13.5.2 Implement `analyze_failures()` method to categorize failures as server bug or test bug
  - [ ] 13.5.3 Implement `identify_reprocessable_tests()` method to extract tests with implementation errors
  - [ ] 13.5.4 Implement `trigger_reprocessing()` method to send failed tests back to Test Implementor for correction
  - [ ] 13.5.5 Implement `re_execute_tests()` method to run corrected tests against the server
  - [ ] 13.5.6 Implement retry tracking with configurable max retry limit (default: 2) to prevent infinite loops
  - [ ] 13.5.7 Implement `record_valid_defects()` method to store confirmed server errors
  - [ ] 13.5.8 Add unit tests for test verifier and re-execution loop
  - Note: Module README should be covered by Task 13.12 (results module)

### Phase 4: mcp-probe-pilot Reporting

- [ ] 14.0 Implement Report Generator (HTML output) [MVP]
  - [ ] 14.1 Create `src/mcp_probe_pilot/reporting/__init__.py` package [MVP]
  - [ ] 14.2 Create `src/mcp_probe_pilot/reporting/generator.py` with `ReportGenerator` class [MVP]
  - [ ] 14.3 Create `src/mcp_probe_pilot/reporting/templates/` directory for HTML templates [MVP]
  - [ ] 14.4 Design HTML report template with sections: summary, test results, compliance results, failure details [MVP]
  - [ ] 14.5 Implement `generate_summary()` method to aggregate test statistics [MVP]
  - [ ] 14.6 Implement `generate_compliance_section()` method for protocol validation results [MVP]
  - [ ] 14.7 Implement `generate_test_section()` method with pass/fail details per scenario [MVP]
  - [ ] 14.8 Implement `generate_html()` method to render final HTML report [MVP]
  - [ ] 14.9 Add CSS styling for professional report appearance [MVP]
  - [ ] 14.10 Implement `save_report()` method to write report.html to disk [MVP]
  - [ ] 14.11 Implement `send_to_service()` method to POST report to mcp-probe-service
  - [ ] 14.12 Add unit tests for report generator [MVP]
  - [ ] 14.13 Create `src/mcp_probe_pilot/reporting/README.md` with module documentation [MVP]

### Phase 5: mcp-probe-service

- [x] 15.0 Design and implement mcp-probe-service API
  - [x] 15.1 Create `src/mcp_probe_service/main.py` with FastAPI application setup
  - [x] 15.2 Create `src/mcp_probe_service/config.py` for service configuration (database URL, host, port)
  - [x] 15.3 Create `src/mcp_probe_service/api/__init__.py` package
  - [x] 15.4 Create `src/mcp_probe_service/api/projects.py` with project CRUD endpoints
  - [x] 15.5 Implement `POST /api/projects` to register a new MCP server project
  - [x] 15.6 Implement `GET /api/projects` to list all registered projects
  - [x] 15.7 Implement `GET /api/projects/{project_code}` to get project details
  - [x] 15.8 Implement `DELETE /api/projects/{project_code}` to remove a project
  - [x] 15.9 Add unit tests for project API endpoints
  - [ ] 15.10 Create `src/mcp_probe_service/api/README.md` with API module documentation

- [x] 16.0 Implement test case storage and retrieval
  - [x] 16.1 Create `src/mcp_probe_service/models/__init__.py` package
  - [x] 16.2 Create `src/mcp_probe_service/models/test_case.py` with TestCase SQLAlchemy model
  - [x] 16.3 Create `src/mcp_probe_service/storage/__init__.py` package
  - [x] 16.4 Create `src/mcp_probe_service/storage/database.py` with database connection setup (SQLite for simplicity)
  - [x] 16.5 Create `src/mcp_probe_service/storage/repositories.py` with TestCaseRepository class
  - [x] 16.6 Create `src/mcp_probe_service/api/tests.py` with test case endpoints
  - [x] 16.7 Implement `POST /api/projects/{project_code}/tests` to store generated test cases
  - [x] 16.8 Implement `GET /api/projects/{project_code}/tests` to retrieve test cases for a project
  - [x] 16.9 Implement `DELETE /api/projects/{project_code}/tests` to clear test cases (for regeneration)
  - [x] 16.10 Add unit tests for test case storage
  - [ ] 16.11 Create `src/mcp_probe_service/models/README.md` with models module documentation
  - [ ] 16.12 Create `src/mcp_probe_service/storage/README.md` with storage module documentation

- [x] 17.0 Implement report storage and dashboard
  - [x] 17.1 Create `src/mcp_probe_service/models/report.py` with Report SQLAlchemy model
  - [x] 17.2 Implement ReportRepository class in repositories.py
  - [x] 17.3 Create `src/mcp_probe_service/api/reports.py` with report endpoints
  - [x] 17.4 Implement `POST /api/projects/{project_code}/reports` to store test run reports
  - [x] 17.5 Implement `GET /api/projects/{project_code}/reports` to list reports for a project
  - [x] 17.6 Implement `GET /api/reports/{report_id}` to get a specific report
  - [x] 17.7 Create `src/mcp_probe_service/dashboard/__init__.py` package
  - [x] 17.8 Create `src/mcp_probe_service/dashboard/views.py` with dashboard view handlers
  - [x] 17.9 Create `src/mcp_probe_service/templates/` directory with Jinja2 templates
  - [x] 17.10 Implement dashboard home page showing all projects and recent test runs
  - [x] 17.11 Implement project detail page with test history and trends
  - [x] 17.12 Implement report detail page showing full HTML report
  - [x] 17.13 Create `src/mcp_probe_service/static/` directory with CSS/JS assets
  - [x] 17.14 Add unit tests for report storage and dashboard
  - [ ] 17.15 Create `src/mcp_probe_service/dashboard/README.md` with dashboard module documentation

- [x] 18.0 Create Docker container configuration
  - [x] 18.1 Create `Dockerfile` with Python base image, dependencies, and application setup
  - [x] 18.2 Configure Dockerfile to run uvicorn with appropriate settings
  - [x] 18.3 Create `docker-compose.yml` for local development with volume mounts
  - [x] 18.4 Add health check endpoint `/health` to FastAPI application
  - [ ] 18.5 Test Docker build and container startup
  - [x] 18.6 Document Docker usage in README.md

### Phase 6: Integration

- [ ] 19.0 Implement CLI interface for mcp-probe-pilot [MVP]
  - [x] 19.1 Create `src/mcp_probe_pilot/cli.py` with Click/Typer CLI framework [MVP]
  - [x] 19.2 Implement `mcp-probe init` command to create mcp-probe-service-properties.json [MVP]
  - [x] 19.3 Implement `mcp-probe generate` command to run test generation (Stage 1) [MVP]
  - [ ] 19.4 Implement `mcp-probe run` command to execute tests (Stage 2) [MVP]
  - [ ] 19.5 Implement `mcp-probe report` command to generate and send report (Stage 4) [MVP]
  - [ ] 19.6 Implement `mcp-probe full` command to run complete pipeline (generate + run + report) [MVP]
  - [ ] 19.7 Add `--regenerate` flag to force test regeneration
  - [ ] 19.8 Add `--service-url` option to specify mcp-probe-service endpoint
  - [x] 19.9 Add progress output and verbose logging options [MVP]
  - [ ] 19.10 Add unit tests for CLI commands [MVP]

- [ ] 20.0 End-to-end integration testing with mcp-probe-test-server [MVP]
  - [ ] 20.1 Create integration test suite in `mcp-probe-pilot/tests/integration/` [MVP]
  - [ ] 20.2 Write test: Generate tests from mcp-probe-test-server source code
  - [ ] 20.3 Write test: Generate tests from mcp-probe-test-server client discovery [MVP]
  - [ ] 20.4 Write test: Execute generated tests against mcp-probe-test-server (no defects) [MVP]
  - [ ] 20.5 Write test: Execute generated tests against mcp-probe-test-server (with injected defects) [MVP]
  - [ ] 20.6 Write test: Verify compliance middleware detects protocol violations [MVP]
  - [ ] 20.7 Write test: Verify failure classification is correct for different defect types [MVP]
  - [ ] 20.8 Write test: Verify report generation and mcp-probe-service storage
  - [ ] 20.9 Calculate and verify fault detection ratio meets >80% target
  - [ ] 20.10 Calculate and verify operational coverage reaches 100%

- [ ] 21.0 Documentation and examples [MVP - basic only]
  - [ ] 21.1 Update mcp-probe-pilot README.md with complete usage guide [MVP]
  - [ ] 21.2 Update mcp-probe-service README.md with API documentation
  - [ ] 21.3 Create `examples/` directory in mcp-probe-pilot
  - [ ] 21.4 Add example: Testing a simple MCP server [MVP]
  - [ ] 21.5 Add example: Custom ground truth configuration
  - [ ] 21.6 Add example: Interpreting test reports
  - [ ] 21.7 Document mcp-probe-service-properties.json configuration options [MVP]
  - [ ] 21.8 Add troubleshooting guide for common issues
  - [ ] 21.9 Create architecture diagram for documentation

