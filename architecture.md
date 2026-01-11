# Repositories and Project Set Up

## Repositories
### mcp-probe-service
stand alone docker container capable of storing tests and showing results

### mcp-probe-pilot
the actual test generator(stored in the mcp-probe-service), executor and test run report generator(the report will be sent to mcp-probe-service).

### mcp-probe-test-server (already implemented)
A test server with injectable defects used to test this testing framework itself

# Components

- mcp-probe-service: web app where the tests are stored and test run outcomes can be viewed.
- Source Code Based Test Case Generator (LLM)
- Client Based Test Case Generator (LLM)
- Test Case Judge (LLM)
- Test Implementor (Coding proficient LLM)
- Test Result Evaluator (LLM)
- MCP Spec Compliance engine
    Layer	Checks	Example Violation
    JSON-RPC 2.0	Protocol structure	Missing jsonrpc: "2.0" field
    JSON-RPC 2.0	Error format	Error without code field
    MCP Schema	Tool response format	content not an array
    MCP Schema	Content types	Unknown content type
    MCP Schema	URI format	Invalid resource URI
    MCP Schema	Required fields	Tool result missing content

# Process Flow

## Stage 0: Prepare and Start Up mcp-probe-service

- This will be similar to Sonar how it allows repositories to create projects and the code quality can be checked from a place hosted by sonar
- For testing the MCP server, each server will have its own project in the mcp-probe-service (service will be hosted in local docker container)
- this set up should be very simplistic and striaght forward
- start up the container and register the server
- create mcp-probe-service-properties.json in the mcp server source code. The project code specified in this json will map to the project in the mcp-probe-service


## Stage 1: Test Case Generation

-  Source Code Test Generator: If test cases have not yer been generated, the LLM generates descriptive test "scenarios" based on provided MCP server source code.
    - Understand context, create complex workflows of tests
- Start the MCP server and generates test cases based on what is visible/known by the MCP-probe-pilot client.
- Comparison and analysis of both generated test cases.
- Finalize test cases and create BDD Gherkin format feature tests
- Implement and Save Python Behave tests in mcp-probe-service for this mcp-probe-service project.
- The behave tests should be able to perform advanced operations such as if the MCP server creates a file or takes screenshot to be able to validate the content of the screenshot etc... 
- An AI oracle can be used when required, to give a binary output to check if a produced result is accurate and relevant against a ground truth generated when creating the test cases.

## Stage 2: Execute Tests

- Tests will be executed again live running MCP server

## Stage 3: Verify Results

- Evaluate wether the test errors are because of bad test code implementation or real MCP server source code error.
- If the test case implementation itself is wrong then the specific failing tests should be re-validated and processed again as in Stage 1.

## MiddleWare Process

- There will be a middle ware process collecting information between the mcp-probe-client and the test server. This will in structured manner: log all the reponses per test case.
- these logs should be passed to the compliance engine to check if the mcp server is compliant for MCP and Json RPC Schema per test case

## Stage 4: Report Generation

- It will take test results and compliance engine results, create an HTML human-readable report and send to mcp-probe-service.
- User can then go to the service and find their test run results.


# Notes

- The tests should cover all features expected to be used by the MCP server to complete request including all its primitives resources, tools, prompts. And in addition it should check if correct usage of client primitives are used such as sampling, roots, elicitation.
- For the current implementation lets focus on MCP server which can connect through stdio and are written in python
- The tests should be run on a Tekton pipeline, which implies that the mcp-prove-service should run in a kubernetes cluster and expose an endpoint to view the test report.


# Development Guidelines

### Code Management
- Use a version control system (e.g., Git)
- Use uv for python project management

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