---
name: gardening
description: Use when the codebase is checked for bad patterns, for messiness, for documentation, comments and codebase clutter 
---

# Gardening

## Note
We will refine this skill as we use it

## Things to check for

### All codebases
- All the code uses the framework / library latest version and best pratices (idiomatic code) -> give doc. + static check and enforce in code
- Domain-Driven design : bounded context, ubiquitous language, vertical slices, boundaries
- Have a Merkle tree so that with highly decoupled and highly cohesive modules : you can test only impacted features.
- Forbidden to import from sibling folders or from parent folder. Check recursively (except from infrastructure / utils but should be highly controlled)
- run poteto/pstack : check for comments and delete them (/pstack:no-comments), check for code patterns, check for documentation : AGENTS.md, README.md, ADRs, other docs that we could remove / delete. Enforce in static checks
- Remove all comments. enforce in linter
- AGENTS.md max 30 lines
- Make sure the codebase remains streamlined, concise, only absoultely required and relevant information in the agent's instructions. Contain entropy inherent to ai agents work
- Lint error messages should give clear message to agents on how to fix ("Grok Bot now has lint rules that give helpful error messages telling the agent to fix the root cause, the real problem, rather than just patch around it.")
- Dead code (Have a checker for that)
- Dockerfiles : lightweight, secu, multi-staged
- Use Google Modern Web guidance skill
- Feature flags
- supprimer supprimer supprimer la docs, AGENTS.md, comments, etc => simplifier simplifier simplifier
- no-comments. at all
- Simplifier la codebase
- Test setup : one testContainer per external system,up for the whole tests; down at the end. Super fast
- Cloudflare security audit skill
- Feature flags ?
- No secrets or PII can leak in logs, or clear in the database, or any other outputs ?
- Use BigDecimal wherever there are calculations

### Select one module / file and dig into it (sampling):
- Low coupling and high cohesion (What changes together must be together)
- Deep modules and shallow API => module only exercised via its public api (even by test)
- Functional core if domain complexity
- Composability ? Plugin architecture ?
- Review the failure modes & error management
- The code respects the language / lib / framework patterns (idiomatic) and version (typescript, EffectTS, Solid2 ?) + good practices
- Make the impossible states non-representable
- Tests : public shallow api; no implementation. Review test strategy. no mocks, only for third party apis
- Tests: mutation testing on the given module
- Tests: coverage ?
- Tests: contract testing
- Critical use case ? end-to-end test
- Domain complexity ? Property-based tests + run mutation testing on the module only
- Correct decoupling from other modules at the same level of abstraction (top level bounded contexts or modules below) => use interfaces in between if needed => the idea: if it was a compiled language, it would recompile only the module in case of changes
- security if it applies: run Cloudflare's `security-audit` skill on the module (`~/workspace/engineering-skills/cloudflare-security/security-audit/SKILL.md`), after the static checks pass; its findings are leads to reproduce
- performance + reliability + availability + consistency + correctness (approach by risks)
- separate command and queries, with commands returning nothing + queries have no side effect (except telemetry)
- Observability setup for the module : wide events / canonical logs, metrics (business and technical), traces. Is the feature used ? Be able to follow feature bugs (stats). "Gray failures" => where the app works but user have a bad experience. Prod monitoring of invariants
- KISS ? YAGNI ?
- Cyclomatic complexity, files and functions sizes, nesting depth: enforced as lint limits (TypeScript: `@cloudflare/oxlint-config` plus `complexity`, `max-depth`, `max-lines`, `max-lines-per-function`)
- Check data store, tables, columns, coupling at the database level
- Critical data and secrets (PII, APi keys...) => no leak in logs or everywhere ? How do you make sure ? How do you deal with them ?
- Remove useless, flaky, no added-value tests. Make ci run faster. Optimize ci

For all of these points :
- go with one or several agentic review (claude, codex, neon...)
- encode the maximum into the code (pattern) or static check (dependency-cruiser, linter...)
