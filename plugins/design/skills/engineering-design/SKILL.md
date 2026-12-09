---
name: engineering-design
description: Use when designing the technical solution or architecture of a feature, bug fix or refactoring, before writing code.
---

# Engineering design

Scale the design discussion to the change.

## Design principles

- **KISS and YAGNI:** Choose the smallest maintainable solution. Justify added complexity against the simpler option.
  Prefer the language's standard library; add dependencies only for a proven need.
- **DDD and vertical slices:** Draw bounded contexts around the problem's subdomains, not around technical layers.
  Name code with the domain's own terms, one meaning per term within a context; the same word may mean something else in another context.
  Put each use case in the context that owns it, as a vertical slice; a context can own several slices.
- **Command/query separation:** Separate state-changing commands from information-returning queries in the codebase.
  Queries return information without side effects: they do not mutate state, enqueue work, publish events or trigger actions.
  Commands change state and return no information by default, apart from indicating success or failure.
  Returning information from a command, such as a newly created identifier alongside success, is an exception.
  Justify each exception for the specific use case, make it visible in the command's signature, and return only what is needed.
  Prefer a separate query for business information or read models rather than adding them to a command's result for convenience.
  A command that returns information remains a command; flag the mixed behavior explicitly during design review.
- **Business cohesion:** Group by responsibility and reasons to change, then split technically only for clarity.
  Keep code that changes together close together.
- **Deep modules:** Hide real complexity behind shallow public APIs. Keep simple code at its parent level; extract a
  module for a cohesive domain responsibility. Hide implementation decisions and state; enforce invariants in their owner.
  Add interfaces only at real boundaries; minimize shared knowledge across expensive boundaries.
- **Functional core:** Keep domain rules, policies, and algorithms pure, using explicit domain types where supported.
  Put I/O and side effects in adapters or the imperative shell.
- **Context boundaries:** Expose public contracts and keep dependencies between contexts explicit and controlled.
  Distinguish supporting modules from business contexts.
- **Data boundaries:** Where applicable, preserve immutable source data, auditable and idempotent imports, reconciliation,
  and tenant isolation. Map storage records and external payloads through adapter/service contracts into independent
  consumer models.
- **Tracer bullets:** For large features, start with the thinnest valuable vertical slice crossing the relevant layers.
- **CQS (Command-Query Separation)** is a method-design principle: a method should either mutate state (a command) or return data (a query), but not both. It is useful almost everywhere because it makes APIs more predictable, reduces hidden side effects, and makes caching, testing, and authorization clearer.
- **CQRS (Command-Query Responsibility Segregation)** applies that separation at the architectural level, using separate write/command and read/query models—potentially with separate handlers, DTOs, or data stores. It is useful when reads and writes have very different needs, such as complex business rules on writes, specialized UI/reporting views, or independently scalable read traffic; it adds complexity and may introduce eventual consistency, so it should not be a default for simple CRUD systems.

## Verification alongside design

Read the project's testing guidance and suite documentation before design changes.
Sketch public test seams before testing; reuse existing seams and exact coverage before adding proof.
Test observable behaviour with only necessary collaborators/infrastructure:

- Unit: deep module's shallow API and collaborating pure components; extract a child module for independently complex logic.
- Integration: external adapters with controlled dependencies or mock provider servers.
- E2E: complete workflow entry point, real controlled infrastructure, mocked providers.
- Property: meaningful pure invariants or input breadth beyond examples.

End each design discussion with one consolidated checklist in the chat, carrying forward relevant earlier requirements. Cover:

- [ ] Observable behaviours and invariants, with public test seams and expected results.
- [ ] Queries leave state unchanged and trigger no actions; commands return only success/failure unless an exception is justified.
      Cover the minimal result and failure behavior of each command-return exception through its public contract.
- [ ] Relevant boundary cases, invalid inputs, and failure scenarios.
- [ ] Applicable data-integrity, idempotency, reconciliation, and tenant-isolation guarantees.
- [ ] Existing proof reused, remaining gaps, and the least costly tests that establish each guarantee.
