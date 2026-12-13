---
name: agent-text-audit
description: Audit every piece of agent-facing prose in a repository (AGENTS.md, CLAUDE.md, skills, cursor rules, architecture and spec docs), turn what can be enforced into code, types, lints and tests, then keep only the text that wins a pre-registered, blinded ablation eval. Use when asked to audit, prune or prove the value of agent instructions or skills.
---

# Agent text audit

From Lauren Tan's (poteto) prompt, 13 Dec 2026. Thesis: unstructured text in a
codebase is a liability until an eval proves otherwise; it can hurt the model.
Make the rule obvious in code so no text is needed. Source note:
`second-brain/2. AREAS/AI agentic engineering workflow/verification-and-review/poteto-unstructured-agent-text-liability-source.md`.

Goal: replace as much agent-facing text as possible with executable code,
types, lints and tests, then prove empirically which remaining text earns its
context window.

Work on a branch of the target repository and follow its `AGENTS.md` Git rules.
Deleting a file Gautier wrote is his call: present the deletion list before
step 4 deletes anything.

## 1. Inventory

List every doc, rule and skill file an agent may read (root and nested
`AGENTS.md`/`CLAUDE.md`, `.claude/`, `.cursor/rules`, `.agents/skills`, `docs/`,
ADRs, spec markdown) with its byte size (`wc -c`). Split each file into claims
and classify each claim:

| Class | Action |
|---|---|
| Restates code or types | Delete |
| Mechanically enforceable | Convert into a linter rule, compiler check, typed API or test, then delete the prose |
| Irreducible judgment call | Candidate to keep, only if concise |

Output a table: file, bytes, claim, class, proposed check.

## 2. Prune and enforce

1. Land the checks first (CI, lints, tests, types); each must fail on a
   deliberate violation before the prose goes.
2. Delete the dead prose.
3. Shrink root instructions to what automated checks cannot catch.

## 3. Blinded ablation eval

Run it before keeping any remaining instruction or skill.

1. **Tasks.** Pick 1–2 representative real tasks from this repository, each with
   an objective rubric and stress tests (probe tests the agent never sees).
2. **Pre-register the prune rule** in a file committed before any run, for
   example: drop the larger text set unless its median beats the smaller set by
   at least 2 points.
3. **Conditions**, on clean commits that differ ONLY in the text under test:
   - A: full current instructions and skills
   - B: domain-only instructions
   - C: minimal root instructions only (0 skills, no extra docs)
4. **Replicates.** 3 fresh, isolated runs per condition: one git worktree per
   run, a new agent session each time (for example `claude -p` from inside the
   worktree), no shared memory or cache between runs.
5. **Leak audit.** From each transcript, record which files were actually opened
   versus merely present in the system prompt. A run of C that read A's text is
   void.
6. **Blinded grading.** Export only diffs and built artifacts; strip branch
   names, SHAs, commit messages and notes; shuffle and relabel. Grade with a
   separate judge model plus the automated probe tests, against the rubric.

## 4. Report and delete

- Scorecard: score per condition and replicate, median, spread.
- Which docs and skills were never opened in any run.
- Where extra text hurt or helped, with the transcript evidence.
- Delete everything that fails the pre-registered prune rule.
- Turn every recurring failure mode into a test or lint, never new prose.

Record the outcome and decisions in the project's second-brain hub or feature
note (workspace rules).
