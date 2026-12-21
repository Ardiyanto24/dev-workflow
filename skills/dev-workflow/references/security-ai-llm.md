# Security Niche Card: AI, LLM & Agent Systems (`dev-reviewer`)

Load **only** when the diff touches LLM prompt assembly, RAG/retrieval, persistent agent memory, tool-calling dispatch, MCP servers/clients, or code consuming model output.

## Core Discipline
- **Prompt injection alone is not a finding** — require a code-level boundary failure (cross-principal context bleed, unauthorized capability, data disclosure, or unsafe sink execution).
- **A system/guardrail prompt is NOT a security boundary.** Count only deterministic code checks, resource-scoped authorization, isolation, binding, and constrained credentials.
- **Model output, memory, tool descriptions, and MCP responses are untrusted inputs.**

## Focused Attack Checks
1. **Context, RAG & Memory Isolation:**
   - **Cross-tenant/session bleed:** Verify tenant & ACL filters in every retrieval query, embedding store, and prompt cache key (a stored `tenant_id` field is not enforcement if an alternate/batch query omits it).
   - **Indirect injection & memory poisoning:** Trace untrusted ingested content (docs, emails, web pages, tool outputs) entering another principal's context or durable memory; ensure low-trust observations cannot become privileged instructions or policy.
   - **Role/provenance confusion:** Check string concatenation or untyped history that lets untrusted text impersonate system messages, tool results, or policy.
2. **Tools, Agency & Action Binding:**
   - **Tool-argument injection:** Validate every model-produced argument in the handler before SQL, shell, file path, URL fetch, or privileged API sinks (JSON schema validates shape, not authorization or path/URL safety).
   - **Confused deputy:** If a tool uses a service credential, verify the handler re-checks the requesting principal's permission on the exact target resource.
   - **Action-confirmation binding:** Confirmation must bind normalized tool name, complete arguments, principal, target, amount, and expiry; retries/resumes must not reuse approval for mutated or duplicate side effects.
   - **Unbounded loops:** Enforce per-request caps on tool iterations, token/API spend, and mutations.
3. **MCP, Sub-Agents & Output Rendering:**
   - **Least authority:** Sub-agents/MCP calls must receive narrowed credentials/scope; treat returned results as untrusted.
   - **MCP identity & metadata:** Route by authenticated connection + request correlation (not model-selected aliases); never treat MCP tool descriptions/metadata as authorization policy.
   - **Output & context disclosure:** Encode/validate model output before HTML/Markdown/template/command sinks; keep secrets, other tenants' data, and privilege-granting config out of assembled prompts.
