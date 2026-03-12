# Generator functionality explanation
_Exported on 28/02/2026 at 15:34:32 GMT+5:30 from Cursor (2.5.20)_

---

**User**

@mcp-probe-pilot/src/mcp_probe_pilot/generators Please explain how the generator works. First start by giving a high level explaination then get into the details of what code was implemented.

---

**Cursor**

Let me read through all the generator files to give you a thorough explanation.

## High-Level Overview

The `generators` module is an **LLM-powered BDD (Behavior-Driven Development) test generation system** for MCP (Model Context Protocol) servers. Its job is to take the results of an MCP server discovery (the tools, resources, and prompts that a server exposes) and automatically produce **Gherkin `.feature` files** that can be used to test that server.

The core pipeline works like this:

1. **Receive discovery results** -- a structured description of every tool, resource, and prompt an MCP server exposes.
2. **Enrich with codebase context** -- query a ChromaDB vector store (via a service client) to find relevant source code snippets that give the LLM more context about how those capabilities are implemented.
3. **Build a prompt from a template** -- combine the MCP schema info + code context into a structured prompt using `string.Template`.
4. **Call an LLM** -- send the prompt to OpenAI, Anthropic, or Gemini to generate Gherkin feature file content.
5. **Clean and package the output** -- strip markdown fences, count scenarios, and wrap the result in typed Pydantic models.

There are two generation strategies:
- **Unit test generation**: one `.feature` file per tool, resource, or prompt, each testing that single capability in isolation.
- **Integration test generation**: a single `.feature` file containing multi-step workflow scenarios that exercise combinations of capabilities together.

---

## Detailed Breakdown

### 1. Data Models (`models.py`)

This file defines the structured output types using Pydantic:

- **`WorkflowType`** -- an enum with three integration test workflow patterns:
  - `PROMPT_DRIVEN`: prompt -> fill args -> LLM -> tool call
  - `RESOURCE_AUGMENTED`: tool call -> returns resource URI -> read resource
  - `CHAIN_OF_THOUGHT`: tool A output -> tool B input

- **`GeneratedFeatureFile`** -- represents a single `.feature` file output, holding the `filename`, raw Gherkin `content`, `target_name`/`target_type` (what MCP capability it tests), `scenario_count`, and an optional `workflow_type`.

- **`GenerationResult`** -- the aggregate result of a full generation run. Contains all `feature_files`, counts of what was covered (`tools_covered`, `resources_covered`, etc.), and an `errors` list for any capabilities that failed to generate.

### 2. Prompt Templates (`prompts.py`)

All LLM prompt templates are defined here using `${variable}` syntax (Python `string.Template` to avoid conflicts with JSON braces):

- **`SYSTEM_PROMPT`** -- a shared system prompt that establishes the LLM as an expert BDD test engineer. It sets hard rules: output only valid Gherkin, no markdown, every scenario starts with `Given the MCP server is running`, include `@happy-path`/`@error-case`/`@edge-case` tags, etc.

- **Unit test templates** -- one per MCP capability type:
  - `UNIT_TEST_TOOL_PROMPT` -- takes `${tool_name}`, `${input_schema}`, `${code_context}` and instructs the LLM to generate at least 3 scenarios covering happy path, error, and edge cases using `When I call tool "..." with arguments {...}` syntax.
  - `UNIT_TEST_RESOURCE_PROMPT` -- similar structure for resources, using `When I read resource "..."` syntax.
  - `UNIT_TEST_PROMPT_PROMPT` -- for MCP prompts, using `When I get prompt "..." with arguments {...}` syntax.

- **Integration test templates**:
  - `WORKFLOW_IDENTIFICATION_PROMPT` -- asks the LLM to analyze all capabilities and source code to identify workflow patterns, returning a JSON array of workflows.
  - `INTEGRATION_TEST_PROMPT` -- given the identified workflows, generates a single feature file with multi-step scenarios using workflow-specific Gherkin patterns.

### 3. LLM Client Abstraction (`llm_client.py`)

This provides a provider-agnostic interface for LLM calls:

- **`BaseLLMClient`** (ABC) -- defines the contract: `generate(prompt, system_prompt) -> LLMResponse` and a convenience `generate_json()` method that parses JSON from the LLM response (stripping markdown fences first). API keys are lazily loaded from `LLMConfig`.

- **Concrete implementations**:
  - `OpenAIClient` -- wraps `openai.AsyncOpenAI`, sends chat completions with system/user messages.
  - `AnthropicClient` -- wraps `anthropic.AsyncAnthropic`, maps system prompt to the Anthropic `system` parameter.
  - `GeminiClient` -- wraps `google.genai.Client`, uses the `aio.models.generate_content` async interface with `system_instruction`.

  All three lazily import their respective SDK packages so the system doesn't fail at import time if a provider's package isn't installed.

- **`create_llm_client(config)`** -- factory function that inspects `config.provider` and returns the appropriate client.

- **`MockLLMClient`** -- a testing utility that returns pre-configured responses in order, tracking `call_history` and `call_count` for assertions.

### 4. Base Generator (`base_generator.py`)

`BaseTestGenerator` is the abstract base class that both unit and integration generators inherit from. It provides five shared capabilities:

- **`_query_codebase(query, n_results)`** -- performs a semantic search against ChromaDB (via `MCPProbeServiceClient`) to retrieve relevant code snippets. Gracefully returns an empty list if no service client is configured.

- **`_generate_gherkin(prompt)`** -- sends a prompt to the LLM with `SYSTEM_PROMPT`, then cleans the response.

- **`_build_prompt(template, context)`** -- performs safe variable substitution on a template string.

- **`_format_code_context(entities)`** -- formats ChromaDB results into a readable markdown string (entity type, name, file path, docstring, and code block) for inclusion in prompts.

- **`_clean_gherkin_output(content)`** -- strips markdown code fences (`\`\`\`gherkin` / `\`\`\``), then extracts content starting from `Feature:` if there's any preamble text.

- **`_count_scenarios(gherkin_content)`** -- regex-counts `Scenario:` and `Scenario Outline:` lines.

- **`generate_all(discovery_result)`** -- the abstract method that subclasses must implement.

### 5. Unit Test Generator (`unit_test_generator.py`)

`UnitTestGenerator` produces **one `.feature` file per MCP capability**:

- **`generate_tool_tests(tool)`** -- queries ChromaDB with the tool name + description, builds a prompt from `UNIT_TEST_TOOL_PROMPT` substituting in the tool's name, description, input schema (as JSON), and code context. Generates Gherkin, counts scenarios, and returns a `GeneratedFeatureFile` named `tool_<sanitized_name>.feature`.

- **`generate_resource_tests(resource)`** -- same pattern for resources, substituting URI, MIME type, and template flag into `UNIT_TEST_RESOURCE_PROMPT`. Output is `resource_<sanitized_name>.feature`.

- **`generate_prompt_tests(prompt_info)`** -- same pattern for prompts, formatting argument info (name, description, required flag) into `UNIT_TEST_PROMPT_PROMPT`. Output is `prompt_<sanitized_name>.feature`.

- **`generate_all(discovery_result)`** -- iterates over all tools, resources, and prompts in the discovery result, calling the appropriate generator method for each. Errors are captured per-capability rather than halting the whole run -- the final `GenerationResult` aggregates all successes and failures.

### 6. Integration Test Generator (`integration_test_generator.py`)

`IntegrationTestGenerator` produces a **single `.feature` file** with multi-step workflow scenarios. It has a two-phase approach to workflow identification:

**Phase 1 -- LLM-based workflow identification** (`_identify_workflows`):
Sends all MCP capabilities and code context to the LLM with `WORKFLOW_IDENTIFICATION_PROMPT`, asking it to return a JSON array of identified workflow patterns.

**Phase 2 -- Heuristic-based workflow identification** (three dedicated methods):

- `_generate_prompt_driven_scenarios()` -- scans for prompts that reference tool names in their description, or whose arguments overlap with tool input parameters.

- `_generate_resource_augmented_scenarios()` -- finds tools whose descriptions mention resource-related keywords (resource, uri, file, etc.) and matches them to discovered resources by keyword overlap.

- `_generate_chain_of_thought_scenarios()` -- pairs tools where either their description words have significant overlap (2+ meaningful common words) or their input parameter names intersect.

The results are **merged**: heuristic workflows supplement the LLM results (by name deduplication). If the LLM call fails entirely, the heuristics serve as a fallback.

**Phase 3 -- Feature file generation** (`_generate_integration_feature`):
The merged workflows list is serialized to JSON and substituted into `INTEGRATION_TEST_PROMPT` along with capability summaries and code context. The LLM generates a single Gherkin feature file named `integration_workflows.feature`.

The `generate_all()` orchestration method ties it all together: query ChromaDB, identify workflows (LLM + heuristics), generate the feature file, and return a `GenerationResult`.

---

### Architecture Summary

```
DiscoveryResult (tools, resources, prompts)
        │
        ▼
┌───────────────────┐     ┌──────────────┐
│  BaseTestGenerator │────▶│  ChromaDB    │  (semantic code search)
│  ├─ UnitTest...    │     └──────────────┘
│  └─ Integration... │
└────────┬──────────┘
         │
         │  builds prompt from template + context
         ▼
┌───────────────────┐
│  BaseLLMClient    │
│  ├─ OpenAI        │
│  ├─ Anthropic     │
│  └─ Gemini        │
└────────┬──────────┘
         │
         ▼
   Gherkin .feature files
   (wrapped in GeneratedFeatureFile / GenerationResult)
```

The design cleanly separates concerns: data models, prompt authoring, LLM abstraction, shared generator logic, and the two generation strategies are each in their own module with well-defined interfaces.

