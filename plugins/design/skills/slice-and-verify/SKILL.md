---
name: slice-and-verify
description: Use when starting a project or a feature, or planning what to build next. Splits project into features, features into vertical slices, slices into phases and phases into atomic tickets, detailing only the first feature and its first slice (no waterfall), and puts the verification layer first so agents can prove their work.
---

# Slice and verify

Plan enough to start, never more. Build the tools that prove the work before the work. Every step below
ends with a decision written down (where the project keeps decisions), with the date and the person's
own words, and with what it replaces.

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

## 3. Rolling-wave decomposition

```mermaid
flowchart TB
    P["Project"] --> F1["Feature 1: split into slices"]
    P --> F2["Feature 2: one line"]
    P --> F3["Feature 3: one line"]
    F1 --> S1["Slice 1: split into phases"]
    F1 --> S2["Slice 2: one line"]
    F1 --> S3["Slice 3: one line"]
    S1 --> Ph1["Phase 1.1: split into tickets"]
    S1 --> Ph2["Phase 1.2: split into tickets"]
    Ph1 --> T1["Tickets 1.1.1, 1.1.2, ..."]
    Ph2 --> T2["Tickets 1.2.1, 1.2.2, ..."]
```

- Project → features → vertical slices → phases → atomic tickets. Tickets come only from phases,
  never straight from a slice.
- Split only the first of each level: the first feature into slices, its first slice into phases,
  and that slice's phases into tickets. Every other feature and slice stays a one-line outline.
- A phase is an ordered step inside a slice with a result that can be proven on its own (section 4
  gives the usual order). It holds a handful of tickets.
- Re-plan when a slice is done: decompose the next slice (or the next feature) then, with what the
  previous one taught. Product, features and priorities change as we discover things; detailed tickets
  for later work are waste.
- A vertical slice is a usable result for a user, crossing every layer it needs. Give it acceptance
  checks up front ("it works if ..."). A check that cannot be reproduced on purpose in the real world
  (a modified or deleted record at a third party) becomes an automated test on modified fixtures.
- A ticket is atomic: one reviewable change, one pull request, ordered by its number, with native
  "blocked by" links for real dependencies only.

## 4. Phases of a slice: verification first

1. **Verification layer**, before any feature code:
   - one command runs every check (format, lint, types, tests, dead code);
   - real dependencies we control (database, storage, queues) run in containers (Testcontainers) for
     integration and end-to-end tests;
   - mocks only for third parties we do not control **and** that offer no test or sandbox environment:
     a stateful mock server covering only the endpoints we use, plus a contract check of the mock
     against the real API (official spec, or shapes recorded from the real API, never values);
   - an end-to-end harness that runs the real entry point, with the slice's first end-to-end test
     written now and expected to fail;
   - a project verification skill (section 5).
2. **One use case, locally**: the thinnest path that delivers the slice's result on a laptop; the
   end-to-end test turns green.
3. **The same use case in production**: CI, image, deployment, secrets, observability. Never a phase
   of infrastructure before there is a working use case.
4. **Widen**: the remaining behaviours of the slice.
5. **Failures and proof**: failure paths, alerts, and the slice's acceptance checks on the real system.

From step 2 on, every ticket's "Done when" says: proven with the verification skill, evidence
summarised in the pull request.

## 5. The verification skill and proof

Generate it with pstack's `create-verification-skill` (adapt its output folder to the harnesses used),
then keep it current with `maintain-verification-skill`.

- **Sections:** launch from empty state (and how to know it is ready), doctor (read-only: is this
  instance worth driving?), drive (helpers shipped with the skill, each with its invocation), evidence,
  cleanup (stop only what it started; evidence survives).
- **Journey map:** one file per user journey, so an agent can run a deterministic verification of a
  given journey. Each ticket that adds a journey adds its file.
- **Always a proof**, captured to a dated folder and summarised in the pull request:
  - UI: a video of the browser or screenshots of each step and of the end state;
  - API: the recorded requests and responses (method, path, status, body), plus the side effects
    checked in storage before and after, plus the trace or request ids;
  - job or CLI: the command, exit code, output summary, and the rows or files it changed.
- Drive the real entry point, never internal functions or test-only endpoints. Never weaken a journey to
  make it pass.

## 6. Codebase rules for agents (repository `AGENTS.md`)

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

## 7. Ticket format

Title `[<code> <slice>.<phase>.<order>] <result>`. Body: why (a user story), the solution with a diagram,
edge cases and errors, "Done when" (checkboxes, including the proof), documentation (links checked to
resolve), blocked by. Drop planned work by closing it as not planned, never by deleting it.

## 8. When a decision changes

Update every place that states it in the same session: the decision record, the shared documentation,
and every ticket that mentions it. Search for the old wording before declaring it done.
