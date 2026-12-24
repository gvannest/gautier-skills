---
name: feature-design-approach
description: Use when planning a project, feature, technical change or refactoring with coding agents. Walk through this human engineering playbook from shared problem to release. Agree on the problem before suggesting solutions, then adapt design, verification and human review to the risk.
---

# Feature design approach

**Design at the feature level. Delegate implementation in vertical slices. Define correctness independently of implementation.**

Use this as a reminder, not a form to fill in. Walk through the steps in order, skip what clearly doesn't apply and revisit earlier decisions when you learn something. For a trivial, unambiguous fix, reproduce it, agree on the expected result, fix it and check for regression.

After we agree on the problem, an agent can draft the design. Spend human attention on uncertainty, consequential trade-offs and what would convince us the result is right. Reuse application defaults. Keep the design in one feature specification rather than producing a document per step.

```mermaid
flowchart TD
    A["1–3. Agree on the problem, choose a solution and scope the work"]
    B["4–7. Design behavior, architecture, data and failure handling"]
    C["8–10. Decide what to verify, observe and protect"]
    D["11. Build, merge and release"]
    E["12. Review and improve the codebase continuously"]
    A --> B --> C --> D
    D --> E
    E --> C
```

## 1. Reach a shared understanding of the problem

Who is affected? What happens today? What evidence do we have? What would a good outcome look like, and what is out of scope? Identify constraints on data, security, cost, hosting and people.

Ask one question at a time (`grill-me` can help). Write a short problem note **without proposing a solution**. Confirm it together before exploring options. This matters for technical work too: “replace the queue” is a proposed solution; “jobs disappear after a worker restarts” is a problem we can investigate.

## 2. Choose the simplest solution that works

Compare genuinely different options where they exist, including changing an existing process rather than building software. Weigh benefits, costs, risks and reversibility. Recommend the simplest option that meets today's need. Don't invent alternatives to reach a quota.

Check assumptions against the existing system and current primary documentation, especially vendor limits, versions and release status. Identify what still needs a real-world experiment. Record the choice and why in a solution note separate from the problem.

## 3. Scope one feature at a time

List the project's capabilities in priority order. Design the next one; leave the others as one-line outlines until their turn. A feature is an outcome a user can name. For technical work, name the improvement and what must remain unchanged.

A **vertical slice** delivers one independently verifiable increment across the layers it needs. It is the agent's unit of execution, not another design session for us. Leave the breakdown until step 11. A small change may be one slice. No intermediate tickets required.

## 4. Specify behavior, design and risk

- **Outcome:** walk through the important use cases. What can someone do or see afterwards? Write reproducible acceptance criteria, exclusions and open questions. For a refactor, capture existing behavior before changing it.
- **Experience:** where useful, design in a dedicated tool. Link approved screens, components and tokens. Cover interactions, accessibility, responsive layouts, empty, loading, failure and recovery states. Identify missing design decisions rather than letting each agent invent a variant.
- **Invariants:** what must always hold, even across retries, interruptions and concurrent operations? For example, fetching a month of ledger entries does not make it reporting-ready. A failed import must preserve previously confirmed coverage.
- **Risk:** how much harm could a mistake cause, how quickly would we notice and how hard would it be to undo? For routine work, confirm the expected result and reuse defaults. For consequential changes, work through failure, recovery and independent evidence in depth.

Identify **one-way doors** now. Require human approval of design and merge for database schema and migrations, authentication and authorization, sensitive data and secrets, consequential client writes or financial figures, and changes to protected checks. Flag infrastructure and dependency changes that introduce significant privileges, exposure or lock-in.

## 5. Design the architecture

Read the affected code, public interfaces, conventions and dependencies first. Sketch how the feature fits if a diagram clarifies the decision. `engineering-design` can help.

- Which module owns each responsibility? Extend an existing one or introduce a new boundary? Favor small public interfaces that hide substantial behavior.
- Which seams must be stable for independent implementation, substitution or testing? Agree on inputs, outputs, errors and compatibility. Leave internal abstractions to the implementation agent.
- Which architectural style fits the actual complexity? A simple database operation and a financial calculation engine need not share one pattern. Justify new dependencies.
- Which boundaries matter enough to enforce with import rules, types or architecture tests? Check both an allowed use and a forbidden one.

## 6. Design data and storage

Read the current model and migration tooling. Draw relationships when useful.

- Name the source of truth, owners, readers and writers. Define keys, types, relationships, constraints and the queries that justify indexes. Make invalid states impossible to store where practical.
- Consider history, retention, deletion and sensitive fields. Define the shape and compatibility of persisted documents, events and messages.
- Justify additional storage. For example, what makes a cache stale, and what happens when it's empty?
- Plan migration, backfill, compatibility during deployment, validation and recovery from partial failure. Know what cannot be rolled back.

## 7. Design failure handling and security

Walk the design from entry point to final side effect. At each external call, write, trust boundary or asynchronous step, consider timeouts, bad responses, quotas, interruptions, duplicate or reordered work and concurrency.

- **Consistency:** what can fail halfway? Define transaction boundaries, idempotency, checkpoints and safe retries. How do we return to a consistent state?
- **Containment:** limit what else can fail. Use explicit errors, timeouts, bounded retries and isolation where warranted. What does the user see and what can they do next?
- **Security:** who may do what, on whose data? Enforce access on the server. Consider misuse, cross-client access and where secrets could escape through storage, responses, diagnostics or evidence.

Prioritize likely failures and harmful ones, even if rare. For each retained risk, agree on the response, a check and how to detect it in production. Escalate unresolved material risks for explicit acceptance, not routine choices already covered by defaults.

## 8. Define the verification strategy

### 8.1. Operational verification — how can an agent demonstrate the result now?

Drive the real entry point: browser, API, CLI or job. Describe each journey's starting state, actions, expected observations and cleanup. Check side effects, not just a success response.

- Reuse the project's verification skill (`create-verification-skill` and `maintain-verification-skill` in pstack). Keep one runnable definition per journey. From a clean start, check readiness, run the journey, capture evidence and clean up only resources the run created.
- Use real controlled dependencies, in containers where appropriate. Use provider sandboxes when available. Simulate unavailable behavior and hard-to-reproduce failures with realistic fixtures; check assumptions against the provider contract.
- For UI work, compare browser renders with approved designs at representative sizes. Review the first browser baselines before using them for regression checks. Also exercise keyboard interaction, focus and accessible feedback.
- One command reports **pass, fail or could not run**, expected versus observed results and sanitized evidence. Keep screenshots, requests and resulting state, or exit codes and changed records as appropriate. Link evidence from the change. A blocked run is not a pass.

The agent runs it for feedback. Trusted CI runs it independently on the candidate revision; that verdict counts. Check the checker by deliberately breaking the expected behavior in isolation. For high risk, ask a fresh agent to challenge the result from the specification alone. Reproduce its findings.

### 8.2. Automated testing — what protects against regressions, edge cases and failures?

Choose the lowest level that convincingly exercises the risk. A journey can double as a regression test; don't duplicate it just to fill a category.

- Browser end-to-end for the happy path and critical browser-specific failures. Use API, domain or database tests for permissions, contracts, state transitions and concurrency.
- Exercise retained failure modes and abuse cases, injecting faults when needed. For example, interrupt pagination and verify that confirmed coverage stays unchanged.
- Use property-based tests for meaningful invariants across combinations of inputs or events. Consider fuzzing, mutation testing, model checking or other techniques where they add confidence.
- Derive expected financial results independently, from a trusted source or hand calculation, never from the implementation under test.

Require meaningful assertions, deterministic fixtures and tests of behavior rather than internal calls. Avoid unnecessary mocks and redundant coverage. Decide what must pass before release and where it runs. Defer broader exploration, not protection against serious harm.

## 9. Plan observability

How will we know the feature works in production, not merely that it hasn't crashed? Start with existing conventions, dashboards and alerts.

- Emit one structured summary event per unit of work with safe identifiers, outcome, duration and relevant counts. Trace across boundaries. Add metrics for signals such as saturation and error rates where needed.
- Watch technical health and business correctness separately: a job can finish successfully while importing too little data. Include usage signals that show whether the feature helps.
- For actionable failures, decide who receives the alert, how to investigate and how to recover. Verify the signal and recovery path before relying on them.

## 10. Decide what to encode and protect

Keep prose and diagrams where they suffice. Write code up front when a wrong interpretation would be costly or several agents need the same contract. An agent can prepare it; **review what it guarantees**, not every implementation detail.

Candidates include critical acceptance tests and fixtures, invariants, approved visual baselines, public interfaces, schema constraints, authorization checks and architecture rules. Review consequential changes before they take effect. Use a separate design branch when independent review or reuse warrants it.

- Protect the definition of success, including expected data, test configuration and CI enforcement. Use required human review and trusted repository checks, not instructions alone. Implementers can run checks and propose corrections, but cannot approve their own exceptions.
- Keep ordinary tests and helpers editable by implementers. Avoid freezing internal designs.
- When protected tests precede several slices, track unbuilt cases explicitly as **pending**, not passing. CI verifies the full approved inventory, permits only pending-to-passing transitions during implementation and blocks release while any remain. A previously passing case must never silently disappear.

## 11. Build, merge and release

1. **Decompose.** The orchestrator proposes the thinnest useful slice first, assigns each retained risk and acceptance case to a slice, and maps dependencies when useful. Use one agent for straightforward work; parallelize independent slices with stable interfaces. Adapt the plan as implementation teaches us.
2. **Implement and verify.** Agents build, test, review and integrate. Escalate repeated failures to the orchestrator or a specialist before interrupting a person. Ask for human judgment on consequential ambiguity, changed contracts or unresolved blockers.
3. **Merge.** Require passing CI, applicable approvals and independent review proportional to risk. Use a server-side flag, off by default, when it provides meaningful isolation. Check disabled behavior. A flag cannot undo a migration, disclosure or completed write.
4. **Release.** Confirm all required cases pass, security review is complete where needed, and monitoring and recovery work. Separate deployment from exposure. Use an authorized production check and a pilot client where appropriate. Expand on evidence, stop on adverse signals and remove temporary flags after rollout.

## 12. Garden continuously

Review the riskiest parts of earlier work while agents deliver the next feature. Use `gardening` for architecture, security, resilience, performance and deeper verification. Remove dead code, unused dependencies, stale comments, obsolete flags and unnecessary abstractions.

Turn recurring findings into reusable checks or safer interfaces. If serious findings accumulate faster than we can resolve them, slow delivery. The goal is to improve the next change, not to read every previous diff.

## Appendix: repository defaults

Keep standing conventions in `AGENTS.md` and enforce them in tooling. Favor expressive types, clear boundaries and tooling for safe automated edits. Use strict type checks, lint against escape hatches, dead-code checks and one command for all required checks. Test log redaction with marker strings; record counts and safe identifiers, not content.

For unfamiliar or rapidly changing APIs, consult documentation shipped with the installed version, then official documentation, then a version-matched documentation service. Don't rely on model memory.

## Appendix: when a decision changes

Record consequential decisions where the project keeps them, with the date, the person's words and what they replace. When learning changes the agreement, update the specification before the implementation. Find and reconcile outdated references in shared documentation and checks. Close abandoned planned work as not planned rather than erasing its history.
