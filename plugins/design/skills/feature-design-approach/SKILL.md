---
name: feature-design-approach
description: Use when starting a project or a feature, or planning what to build next. Takes one feature at a time, specifies it (behaviour, use cases, acceptance criteria, technical design), then settles with the person in one session, before any code and as deep as the risk requires, the verification strategy, the code design and architecture (and how it is guarded), the data design and storage, the failure modes and security, the testing strategy and the observability. One agent then builds the feature in vertical slices, each merged behind a flag. No tickets, no waterfall.
---

# Feature design approach

Plan enough to start, never more. The person designs and decides per **feature**: a capability a user
would name. An agent builds it in **vertical slices**: one new thing the user can do or see, crossing
every layer it needs, merged alone. No tickets: they suited human coding. Every step up to section 10
is a discussion with the person and ends with a decision written down (where the project keeps
decisions), with the date and the person's own words, and with what it replaces.

```mermaid
flowchart LR
    pb["1. Problem"] --> so["2. Solutions"]
    so --> dc["3. Features → slices"]
    dc --> sp["4. Feature<br/>specification"]
    sp --> se["5 to 10. Feature session:<br/>verification, code, data,<br/>failures and security,<br/>tests, observability"]
    se --> bu["11. Build slice by slice,<br/>then release"]
```

**The person's attention is the scarce resource.** It goes to two fixed moments per feature, the
feature session and the release, plus the one-way doors (section 4). Never ask for it once per slice.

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
    P["Project"] --> F1["Feature 1 (first priority):<br/>specified and designed<br/>(sections 4 to 10)"]
    P --> F2["Feature 2: one line"]
    P --> F3["Feature 3: one line"]
    F1 --> S1["Slice 1: one line"]
    F1 --> S2["Slice 2: one line"]
    F1 --> S3["Slice 3: one line"]
```

- Project → features → vertical slices. Decomposition stops at the slice: no tickets.
- Specify and design the first feature by priority. Every other feature stays a one-line outline
  until its turn; use what the previous ones taught.
- **Right size for a feature:** its result fits in one sentence, it has about five to ten important
  cases, and one agent can build it. A sentence that needs an "and" is probably two features.
- **The agent lists the slices after the feature session**, as one-line titles, the thinnest useful
  one first, and attaches every risk kept in section 8 to a slice. A risk without a slice means that
  nobody would build its handling: add it to a slice, or add a slice. The agent may change the slices
  as it learns; the locked cases (section 9) move only with the person's approval.
- A small feature can be a single slice.

## 4. Feature specification: product and technical design

- **Behaviour and use cases:** a user story, what the user can do at the end that they could not
  before, the use cases step by step.
- **Definition of done and acceptance criteria:** "it works if ...", each one provable. A criterion
  that cannot be reproduced on purpose in the real world (a modified or deleted record at a third
  party) becomes an automated test on modified fixtures.
- **Technical design:** how the feature works within the existing system, with a diagram; data model,
  edge cases and errors (their failure modes designed in section 8), what is out of scope. The
  `engineering-design` skill fits.
- **Documentation** the developing agent will need (links checked to resolve, current versions) and
  **open questions**.
- **Risk level, set by the person:** how much damage a mistake could do, and how hard it would be to
  notice or undo.
- **One-way doors**, which need the person's approval of the design and of the merge: database schema
  and migrations, authentication and authorization, secrets and personal data, writes to client
  data, numbers clients rely on, infrastructure, new dependencies, the locked tests and the checks.

Then, before any implementation, **one feature session** covering sections 5 to 10, written into the
feature specification. The agent brings a draft of all six and the person corrects it, discussing at
length only what the risk justifies:

- **Low risk:** agree one success case and one refused-access case, use the application's defaults
  for the rest, and build.
- **Medium risk:** where this feature differs from the defaults, and its failure modes.
- **High risk:** all six sections.

What holds for every feature (default test types, security baseline, logging conventions) is settled
once for the application and not discussed again.

The outcome of these sections can be written in two ways, chosen per feature, alone or together:

- **In natural language and diagrams**, in the feature specification.
- **In code, in files the developing agent cannot change**: the verification setup (harness, mocks,
  journeys); the code design and architecture as types, interfaces, module boundaries and seams; the data
  design as schema and migrations; the failure modes as error types, timeout and retry policies; the testing strategy as tests written up front; the observability as the event schema and
  instrumentation helpers. The agent implements against them. They are protected by
  the means available (for example permission rules of the agent's harness, code owners requiring the
  person's approval, a check that fails when they change), and changing them needs the person's approval.

Code is a possibility, not an obligation.

**Scaffolding.** For each of the six sections the agent can propose to scaffold what was agreed in
the codebase, or the person can ask for it. The agent then works in a worktree, on a new branch that
is the design branch (created by the first scaffold, reused by the next ones), and creates or updates
what prepares the implementation (folders, types, APIs, schema, migrations, verification and test
files), without implementing the behaviour. The person reviews
it and it is merged before the first slice.

## 5. Verification strategy

How the agent proves that the feature works as expected, by driving it as a user or a client would,
through whatever the feature exposes (for example a browser, an HTTP API, a CLI, a job). As
deterministic as possible. What follows is the approach so far, open to better means.

- A project verification skill, generated with pstack's `create-verification-skill` and kept current
  with `maintain-verification-skill`: set up the environment from empty (and how to know it is
  ready), check it is worth driving, drive it with helpers shipped with the skill, capture evidence,
  clean up only what it started.
- **Journey map:** one file per user journey, so an agent can run a deterministic verification of a
  given journey. The feature adds the files of the journeys it creates.
- **Real dependencies we control** (database, storage, queues) run in containers (Testcontainers).
  **Mocks only for third parties we do not control and that offer no test or sandbox environment:**
  a stateful mock covering only the endpoints used, plus a contract check against the real API.
- **A tool gives the verdict, never an agent:** one command runs a journey from a clean start and
  answers pass, fail or "could not run", with expected, observed and where the evidence is. The
  developing agent runs it for feedback; **CI runs the same command and only that run counts**.
- **Check the checker:** break the behaviour on purpose and confirm that the journey fails.
- **For a high-risk feature, a fresh agent also tries to break it**, with only the feature
  specification and the verification skill. Its findings are leads to reproduce, not a verdict.
- **Always a proof**, captured to a dated folder and summarised in the pull request, in the form
  that best shows the result. Examples: a video or screenshots for a UI; recorded requests and
  responses plus the side effects in storage for an API; the command, exit code and changed rows or
  files for a job or CLI.
- Drive the real entry point, never internal functions or test-only endpoints. Never weaken a journey
  to make it pass.
- **Scaffold it, on the agent's proposal or the person's request:** the verification skill, the
  environment setup, the skeleton of the mocks and the journey files with what each must observe, on
  the design branch (see "Scaffolding" above).

## 6. Code design and architecture

These points are a starting set, not a checklist: raise whatever else the feature needs.

- **Architecture diagram of the feature:** the modules it creates or changes and how they integrate
  with the existing application.
- **Read the existing application first:** its modules, their boundaries, its conventions.
- **Modules:** new module or change to an existing one; boundaries between the elements of the
  feature; the seams (where behaviour can be swapped or tested); the deep modules (small interface,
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
  and interfaces of the modules, the guard rules, on the design branch (see "Scaffolding" above).

## 7. Data design and storage

How the feature stores its data: the tables and structures, and, only when the feature needs them,
other storage systems. These points are a starting set, not a checklist.

- **Read the existing data model first:** its tables, naming, conventions and migration tooling.
- **Data model diagram:** the entities the feature creates or changes and their relationships (an ER
  diagram).
- **Tables and structures:** columns and types, keys, constraints that make invalid data impossible
  to store (not null, unique, foreign keys, checks), indexes justified by the queries the feature runs,
  and the shape of any document, event or message the feature writes.
- **Lifecycle of the data:** who writes and reads it, ownership between modules, history or soft
  deletion, retention, personal or sensitive data.
- **Migrations:** how the schema moves from today's state, reversible where possible, and how
  existing data is backfilled.
- **Other storage, only if needed, each justified:** for example a cache (what it holds, its key,
  how it is invalidated, what happens when it is cold or stale), object storage, a search index, a
  queue. Name the source of truth for every piece of data.
- **Scaffold it, on the agent's proposal or the person's request:** the schema and migrations, the
  data types matching them, on the design branch (see "Scaffolding" above).

## 8. Failure modes and security

How the feature fails or is abused, designed as deliberately as how it works. It comes after the code and data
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
- **Blast radius:** what else breaks when this feature fails, and what keeps it contained (timeouts on
  every external call, isolation of resources, a circuit breaker where it pays).
- **Failures explicit in the code:** typed errors or result types, so every failure mode is handled
  or passed on on purpose, never swallowed.
- **Security:** which data the feature handles; who may use it and who must be refused, checked on the
  server and not only in the interface; what an attacker or a careless user could do; where secrets
  live and how they stay out of logs and responses. Each abuse case kept gets a test, like a failure.
- **Rank them:** handle in this feature the likely and the harmful ones; write down the others as
  accepted risks, with the date and the person's words.
- **Hand-off:** each failure mode kept gets a test in the testing strategy (section 9), with fault
  injection where it cannot be reproduced otherwise, and a signal in the observability (section 10),
  with an alert when it needs action.
- **Scaffold it, on the agent's proposal or the person's request:** the error types, the timeout and
  retry policies, the fault-injection hooks, on the design branch (see "Scaffolding" above).

## 9. Testing strategy

Which kinds of tests make this feature robust, chosen per module and per risk, each with a reason,
what it protects and where it runs. Search widely, including techniques that are new or unfamiliar
to the person, and propose the ones worth their cost. The field is open; examples only: unit,
integration, end-to-end, property-based, fuzzing, metamorphic, mutation testing, formal
verification, model checking.

- **Lock the feature's five to ten important cases:** the success journey, the likely and the harmful
  failures, the "must never happen" rules, the refused accesses. Write them as plain sentences or a
  table; the agent turns them into tests; the person approves them once. They live with their data,
  fakes and test configuration in files agents cannot change without the person's approval. All other
  tests belong to the agent.
- **Property-based tests** only where a mistake is costly and the combinations are too many to list.
- **Expected numbers never come from the developing agent:** use a source system or a hand
  calculation.
- **Pending cases:** the locked tests exist before the code. A list outside the protected files starts
  with all of them, reported as "not built yet", never as failures. A slice removes the cases it makes
  pass. CI refuses a change that puts one back, and the feature is not released while one remains.

**Scaffold it, on the agent's proposal or the person's request:** the test harness and the locked
tests, pending, on the design branch (see "Scaffolding" above).

## 10. Observability

How the feature is monitored and observed once it runs, technically and for the business. These points
are a starting set, not a checklist.

- **Read what the application already has:** its logging, tracing and metrics tooling and
  conventions, its dashboards and alerts.
- **Wide events (canonical log lines):** one wide event per unit of work (request, job, message),
  with the fields that answer the questions we will ask: identifiers, outcome, durations, counts,
  the feature's key attributes. Counts and identifiers, never content (section 12).
- **Traces:** the spans the feature adds and how context propagates across modules and external
  calls.
- **Metrics:** only those a wide event cannot serve well, such as rates and saturation for alerts.
- **Technical monitoring:** what health looks like (errors, latency, throughput, dependencies,
  queues), the alerts, who receives them, and what to do when one fires.
- **Business monitoring:** the signals that the feature delivers value and is used as expected
  (adoption, conversion, volumes, business errors), and how the person reads them.
- **Scaffold it, on the agent's proposal or the person's request:** the wide event schema, the
  instrumentation helpers, the dashboards and alerts as code where the stack allows, on the design
  branch (see "Scaffolding" above).

## 11. Build slice by slice, then release

- **One agent builds the whole feature**, one slice after the other, starting a fresh session when the
  feature is long. Speed comes from building several features at once, as long as they do not change
  the same files. Several agents on one feature only when it is large and its slices are independent.
- Verification tools before feature code, then the thinnest use case end to end, then the rest.
- **Each slice is merged when CI passes**, behind a feature flag that is off and checked on the server.
  The person approves only one-way doors. A flag does not protect from a migration, a dependency or a
  bad write.
- After three failed rounds on the same problem, stop and ask.
- **Release:** no case pending, the production journey run on the person's go-ahead, alerts and
  rollback working, a security review if a one-way door was touched. The person tries the feature,
  then switches it on for one client, then for all. Then delete the flag.
- **Harden afterwards**, apart from the feature work: the `gardening` skill.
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
and the feature specification. Search for the old wording before declaring it done. Drop planned work by
closing it as not planned, never by deleting it.
