---
name: feature-design-approach
description: Use when starting a project or a feature, or planning what to build next. Splits a project into features and the first feature into vertical slices, specifies only the first slice thoroughly (behaviour, use cases, acceptance criteria, technical design), then settles with the person, before any code, the verification strategy, the code design and architecture (and how it is guarded), the data design and storage, the failure modes, the testing strategy and the observability, so an agent develops and reviews the whole slice. No tickets, no waterfall.
---

# Feature design approach

Plan enough to start, never more. The unit of work for an agent is a **vertical slice**, not a ticket:
tickets suited human coding; an agent develops and reviews a whole slice from one thorough
specification. Every step below is a discussion with the person and ends with a decision written down
(where the project keeps decisions), with the date and the person's own words, and with what it
replaces.

```mermaid
flowchart LR
    pb["1. Problem"] --> so["2. Solutions"]
    so --> dc["3. Features → slices"]
    dc --> sp["4. Slice specification"]
    sp --> ve["5. Verification<br/>strategy"]
    ve --> ar["6. Code design<br/>and architecture"]
    ar --> da["7. Data design<br/>and storage"]
    da --> fm["8. Failure modes"]
    fm --> te["9. Testing<br/>strategy"]
    te --> ob["10. Observability"]
    ob --> bu["11. Develop and<br/>review the slice"]
```

## 1. Shared understanding of the problem

Before any solution, reach a shared understanding of the problem with the person: who suffers, what
happens today, what "done" looks like for the user, what is out of scope, the constraints (data,
security, cost, hosting, people). Interview one question at a time (a grilling procedure such as
`grill-me` fits). Write it as a problem note, separate from any solution. Do not propose solutions
until the person confirms the problem statement.

## 2. Solutions: at least three, then the simplest that works

- Propose at least three different solutions, each with pros, cons, cost and risk, and a recommendation.
- KISS: recommend the simplest solution that solves the stated problem. Several may be simple; compare
  them on what the problem needs now, not on a feature that may come later.
- Check every fact a solution rests on (vendor limits, versions, release status) in current
  documentation, and list what is still to test on the real systems.
- Write the chosen solution as a solution note.

## 3. Rolling-wave decomposition, down to the slice

```mermaid
flowchart TB
    P["Project"] --> F1["Feature 1 (first priority):<br/>split into slices"]
    P --> F2["Feature 2: one line"]
    P --> F3["Feature 3: one line"]
    F1 --> S1["Slice 1: specified and designed<br/>(sections 4 to 10)"]
    F1 --> S2["Slice 2: one line"]
    F1 --> S3["Slice 3: one line"]
```

- Project → features → vertical slices. Decomposition stops at the slice: no tickets.
- Take the first feature by priority and split it into slices. Every other feature stays a one-line
  outline.
- Specify and design only the first slice, thoroughly. Every other slice stays a one-line outline.
- Re-plan when a slice is done: specify the next slice (or split the next feature) then, with what
  the previous one taught. Detailed specifications for later work are waste.
- A vertical slice is a usable result for a user, crossing every layer it needs.

## 4. Slice specification: product and technical design

- **Behaviour and use cases:** a user story, what the user can do at the end that they could not
  before, the use cases step by step.
- **Definition of done and acceptance criteria:** "it works if ...", each one provable. A criterion
  that cannot be reproduced on purpose in the real world (a modified or deleted record at a third
  party) becomes an automated test on modified fixtures.
- **Technical design:** how the slice works within the existing system, with a diagram; data model,
  edge cases and errors (their failure modes designed in section 8), what is out of scope. The
  `engineering-design` skill fits.
- **Documentation** the developing agent will need (links checked to resolve, current versions) and
  **open questions**.

Then, before any implementation, six discussions (sections 5 to 10), each written into the slice
specification.

Their outcome can be written in two ways, chosen per slice, alone or together:

- **In natural language and diagrams**, in the slice specification.
- **In code, in files the developing agent cannot change**: the verification setup (harness, mocks,
  journeys); the code design and architecture as types, interfaces, module boundaries and seams; the data
  design as schema and migrations; the failure modes as error types, timeout and retry policies; the testing strategy as tests written up front; the observability as the event schema and
  instrumentation helpers. The agent implements against them. They are protected by
  the means available (for example permission rules of the agent's harness, code owners requiring the
  person's approval, a check that fails when they change), and changing them needs the person's approval.

Code is a possibility, not an obligation.

**Scaffolding.** In each of the six discussions the agent can propose to scaffold what was agreed in
the codebase, or the person can ask for it. The agent then works in a worktree, on a new branch that
becomes the slice branch (created by the first scaffold, reused by the next ones and by the
implementation), and creates or updates what prepares the implementation (folders, types, APIs,
schema, migrations, verification and test files), without implementing the behaviour.

## 5. Verification strategy

How the agent proves that the slice works as expected, by driving it as a user or a client would,
through whatever the slice exposes (for example a browser, an HTTP API, a CLI, a job). As
deterministic as possible. What follows is the approach so far, open to better means.

- A project verification skill, generated with pstack's `create-verification-skill` and kept current
  with `maintain-verification-skill`: set up the environment from empty (and how to know it is
  ready), check it is worth driving, drive it with helpers shipped with the skill, capture evidence,
  clean up only what it started.
- **Journey map:** one file per user journey, so an agent can run a deterministic verification of a
  given journey. The slice adds the files of the journeys it creates.
- **Real dependencies we control** (database, storage, queues) run in containers (Testcontainers).
  **Mocks only for third parties we do not control and that offer no test or sandbox environment:**
  a stateful mock covering only the endpoints used, plus a contract check against the real API.
- **A fresh agent runs the verification:** one that has only the slice specification and the
  verification skill, never the context of the agent that developed the slice. The developing agent
  does not accept its own work.
- **Always a proof**, captured to a dated folder and summarised in the pull request, in the form
  that best shows the result. Examples: a video or screenshots for a UI; recorded requests and
  responses plus the side effects in storage for an API; the command, exit code and changed rows or
  files for a job or CLI.
- Drive the real entry point, never internal functions or test-only endpoints. Never weaken a journey
  to make it pass.
- **Scaffold it, on the agent's proposal or the person's request:** the verification skill, the
  environment setup, the skeleton of the mocks and the journey files with what each must observe, on
  the slice branch (see "Scaffolding" above).

## 6. Code design and architecture

These points are a starting set, not a checklist: raise whatever else the slice needs.

- **Architecture diagram of the slice:** the modules it creates or changes and how they integrate
  with the existing application.
- **Read the existing application first:** its modules, their boundaries, its conventions.
- **Modules:** new module or change to an existing one; boundaries between the elements of the
  slice; the seams (where behaviour can be swapped or tested); the deep modules (small interface,
  much behaviour behind it).
- **Dependencies:** between modules, and with external systems; new libraries or tools, each
  justified, at a current version.
- **Architecture style, per module, chosen for what it does.** The discussion is open: any style
  can fit, including ones not named here. Examples only: a CRUD module straight to the database, a
  functional core with an imperative shell, ports and adapters.
- **Guarding the architecture:** how its correctness is checked deterministically, and how it is
  kept from changing without notice and without a human accepting. Look for the best means
  available for the stack; examples only: dependency and boundary rules checked in CI, architecture
  tests, human approval required on changes to those rules.
- **Scaffold it, on the agent's proposal or the person's request:** folders, types, the public APIs
  and interfaces of the modules, the guard rules, on the slice branch (see "Scaffolding" above).

## 7. Data design and storage

How the slice stores its data: the tables and structures, and, only when the slice needs them,
other storage systems. These points are a starting set, not a checklist.

- **Read the existing data model first:** its tables, naming, conventions and migration tooling.
- **Data model diagram:** the entities the slice creates or changes and their relationships (an ER
  diagram).
- **Tables and structures:** columns and types, keys, constraints that make invalid data impossible
  to store (not null, unique, foreign keys, checks), indexes justified by the queries the slice runs,
  and the shape of any document, event or message the slice writes.
- **Lifecycle of the data:** who writes and reads it, ownership between modules, history or soft
  deletion, retention, personal or sensitive data.
- **Migrations:** how the schema moves from today's state, reversible where possible, and how
  existing data is backfilled.
- **Other storage, only if needed, each justified:** for example a cache (what it holds, its key,
  how it is invalidated, what happens when it is cold or stale), object storage, a search index, a
  queue. Name the source of truth for every piece of data.
- **Scaffold it, on the agent's proposal or the person's request:** the schema and migrations, the
  data types matching them, on the slice branch (see "Scaffolding" above).

## 8. Failure modes

How the slice fails, designed as deliberately as how it works. It comes after the code and data
design, because their diagrams list what can fail, and before testing and observability, which
prove and watch each failure mode. These points are a starting set, not a checklist.

- **Inventory, from the architecture and data diagrams:** for every external call, module boundary,
  write and asynchronous step, what can go wrong. Examples only: a dependency down, slow or
  answering wrongly; a timeout; a crash midway through a multi-step operation; a message duplicated,
  lost or out of order; concurrent writes; invalid or unexpected input; a quota or rate limit; a
  migration or deploy failing halfway.
- **For each failure, decide with the person:** how likely and how harmful; how it is detected; the
  response (fail fast, retry with backoff, degrade, compensate, queue for later, stop and alert);
  what the user sees and can do; how the data returns to a consistent state, automatically or by a
  written manual procedure.
- **Consistency:** the transaction boundaries, the idempotency of every operation that can be
  retried or replayed, and what a partial failure leaves behind.
- **Blast radius:** what else breaks when this slice fails, and what keeps it contained (timeouts on
  every external call, isolation of resources, a circuit breaker where it pays).
- **Failures explicit in the code:** typed errors or result types, so every failure mode is handled
  or passed on on purpose, never swallowed.
- **Rank them:** handle in this slice the likely and the harmful ones; write down the others as
  accepted risks, with the date and the person's words.
- **Hand-off:** each failure mode kept gets a test in the testing strategy (section 9), with fault
  injection where it cannot be reproduced otherwise, and a signal in the observability (section 10),
  with an alert when it needs action.
- **Scaffold it, on the agent's proposal or the person's request:** the error types, the timeout and
  retry policies, the fault-injection hooks, on the slice branch (see "Scaffolding" above).

## 9. Testing strategy

Which kinds of tests make this slice robust, chosen per module and per risk, each with a reason,
what it protects and where it runs. Search widely, including techniques that are new or unfamiliar
to the person, and propose the ones worth their cost. The field is open; examples only: unit,
integration, end-to-end, property-based, fuzzing, metamorphic, mutation testing, formal
verification, model checking.

**Scaffold it, on the agent's proposal or the person's request:** the test harness and the tests named
up front, failing or pending, on the slice branch (see "Scaffolding" above).

## 10. Observability

How the slice is monitored and observed once it runs, technically and for the business. These points
are a starting set, not a checklist.

- **Read what the application already has:** its logging, tracing and metrics tooling and
  conventions, its dashboards and alerts.
- **Wide events (canonical log lines):** one wide event per unit of work (request, job, message),
  with the fields that answer the questions we will ask: identifiers, outcome, durations, counts,
  the slice's key attributes. Counts and identifiers, never content (section 12).
- **Traces:** the spans the slice adds and how context propagates across modules and external
  calls.
- **Metrics:** only those a wide event cannot serve well, such as rates and saturation for alerts.
- **Technical monitoring:** what health looks like (errors, latency, throughput, dependencies,
  queues), the alerts, who receives them, and what to do when one fires.
- **Business monitoring:** the signals that the slice delivers value and is used as expected
  (adoption, conversion, volumes, business errors), and how the person reads them.
- **Scaffold it, on the agent's proposal or the person's request:** the wide event schema, the
  instrumentation helpers, the dashboards and alerts as code where the stack allows, on the slice
  branch (see "Scaffolding" above).

## 11. Develop and review the slice

- An agent develops the whole slice from its specification, verification tools before feature code,
  then the thinnest use case end to end, then the rest; the exact order is for the slice
  specification to decide.
- A fresh agent (section 5) proves the slice with the verification skill and reviews it against its
  specification: every acceptance criterion met and proven, the architecture guards green, the evidence in the pull
  request.
- When development teaches something that changes the specification, update the specification first,
  then the code.

## 12. Codebase rules for agents (repository `AGENTS.md`)

- Choose the language for agent-readiness: types that make illegal states unrepresentable, deep modules
  and clear boundaries, codemods on the syntax tree, dead-code tooling. Not for one future feature.
- Strict from day one: strict types, type-aware lint banning escape hatches, a dead-code check, one
  command that runs every check.
- For a library that is rare or recent in model weights: read current docs before using any API, in
  this order: docs shipped with the installed package, the official docs, a docs service (Context7 or
  similar) only if it serves the current version. Never from memory.
- Observability from the first slice: one wide event per unit of work, traces, metrics; counts and
  identifiers, never content, enforced by a test with marker strings.

## 13. When a decision changes

Update every place that states it in the same session: the decision record, the shared documentation,
and the slice specification. Search for the old wording before declaring it done. Drop planned work by
closing it as not planned, never by deleting it.
