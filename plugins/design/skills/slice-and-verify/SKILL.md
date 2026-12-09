---
name: slice-and-verify
description: Use when starting a project or a feature, or planning what to build next. Splits a project into features and the first feature into vertical slices, then specifies only the first slice thoroughly (result, acceptance checks, how the work is verified, design, build order) so one agent builds and reviews the whole slice. No tickets, no waterfall; the verification layer comes first so agents can prove their work.
---

# Slice and verify

Plan enough to start, never more. The unit of work for an agent is a **vertical slice**, not a ticket:
tickets suited human coding; an agent builds and reviews a whole slice from one thorough
specification. Build the tools that prove the work before the work. Every step below ends with a
decision written down (where the project keeps decisions), with the date and the person's own words,
and with what it replaces.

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
- Design the chosen solution with the `engineering-design` skill. Write it as a solution note.

## 3. Rolling-wave decomposition, down to the slice

```mermaid
flowchart TB
    P["Project"] --> F1["Feature 1 (first priority):<br/>split into slices"]
    P --> F2["Feature 2: one line"]
    P --> F3["Feature 3: one line"]
    F1 --> S1["Slice 1: full specification<br/>(section 4), built by one agent"]
    F1 --> S2["Slice 2: one line"]
    F1 --> S3["Slice 3: one line"]
```

- Project → features → vertical slices. Decomposition stops at the slice: no tickets.
- Take the first feature by priority and split it into slices. Every other feature stays a one-line
  outline.
- Specify only the first slice, thoroughly. Every other slice stays a one-line outline.
- Re-plan when a slice is done: specify the next slice (or split the next feature) then, with what
  the previous one taught. Product, features and priorities change as we discover things; detailed
  specifications for later work are waste.
- A vertical slice is a usable result for a user, crossing every layer it needs, small enough for one
  agent to build and review in one go, large enough to be worth proving end to end.

## 4. The slice specification

Written before any code, agreed with the person, kept in one place (the slice's issue or note). It
is the agent's whole brief, so it must stand on its own:

- **Result for the user:** a user story and what they can do at the end that they could not before.
- **Acceptance checks:** "it works if ...", each one provable. A check that cannot be reproduced on
  purpose in the real world (a modified or deleted record at a third party) becomes an automated test
  on modified fixtures.
- **Verification:** how the agent proves its work (section 5): which dependencies run in containers,
  which third parties are mocked and why, the end-to-end tests, the journeys and their proof.
- **Design:** the solution with a diagram, data model, boundaries, edge cases and errors, what is out
  of scope.
- **Build order** inside the slice, verification first:
  1. **Verification layer**, before any feature code: one command runs every check (format, lint,
     types, tests, dead code); real dependencies we control (database, storage, queues) in containers
     (Testcontainers); mocks only for third parties we do not control **and** that offer no test or
     sandbox environment (a stateful mock server covering only the endpoints used, plus a contract
     check against the real API: official spec, or shapes recorded from the real API, never values);
     an end-to-end harness that runs the real entry point, with the slice's end-to-end tests written
     now and expected to fail; a project verification skill (section 5).
  2. **One use case, locally:** the thinnest path that delivers the result on a laptop; the first
     end-to-end test turns green.
  3. **The same use case in production:** CI, image, deployment, secrets, observability. Never a
     phase of infrastructure before there is a working use case.
  4. **Widen:** the remaining behaviours of the slice.
  5. **Failures and proof:** failure paths, alerts, and the acceptance checks on the real system.
- **Documentation:** links the agent needs (checked to resolve), current versions.
- **Open questions** to settle with the person before or during the build.

## 5. The verification skill and proof

Generate it with pstack's `create-verification-skill` (adapt its output folder to the harnesses used),
then keep it current with `maintain-verification-skill`.

- **Sections:** launch from empty state (and how to know it is ready), doctor (read-only: is this
  instance worth driving?), drive (helpers shipped with the skill, each with its invocation), evidence,
  cleanup (stop only what it started; evidence survives).
- **Journey map:** one file per user journey, so an agent can run a deterministic verification of a
  given journey. The slice adds the files of the journeys it creates.
- **Always a proof**, captured to a dated folder and summarised in the pull request:
  - UI: a video of the browser or screenshots of each step and of the end state;
  - API: the recorded requests and responses (method, path, status, body), plus the side effects
    checked in storage before and after, plus the trace or request ids;
  - job or CLI: the command, exit code, output summary, and the rows or files it changed.
- Drive the real entry point, never internal functions or test-only endpoints. Never weaken a journey to
  make it pass.

## 6. Building and reviewing the slice

- One agent builds the whole slice from its specification, in the build order above, committing at
  each step with the checks green. Each step after the first is proven with the verification skill.
- Review the slice as a whole, against its specification: every acceptance check met and proven, the
  diff reviewed for correctness and simplicity (a review run by a fresh agent, not anchored on the
  builder's view), the evidence summarised in the pull request.
- When the build teaches something that changes the specification, update the specification first,
  then the code.

## 7. Codebase rules for agents (repository `AGENTS.md`)

- Choose the language for agent-readiness: types that make illegal states unrepresentable, deep modules
  and clear boundaries, codemods on the syntax tree, dead-code tooling. Not for one future feature.
- Strict from day one: strict types, type-aware lint banning escape hatches, a dead-code check.
- Functional core, imperative shell: decision logic as plain functions (property-based tests where
  invariants matter), input and output in the shell (integration and end-to-end tests).
- For a library that is rare or recent in model weights: read current docs before using any API, in
  this order: docs shipped with the installed package, the official docs, a docs service (Context7 or
  similar) only if it serves the current version. Never from memory.
- Observability from the first slice: one wide event per unit of work, traces, metrics; counts and
  identifiers, never content, enforced by a test with marker strings.

## 8. When a decision changes

Update every place that states it in the same session: the decision record, the shared documentation,
and the slice specification. Search for the old wording before declaring it done. Drop planned work by
closing it as not planned, never by deleting it.
