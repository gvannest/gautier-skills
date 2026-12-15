---
name: pull-request
description: Use to fill the pull request description when creating a pr
model-invocation: false
---

# Pull request

When you create a pull request, make sure that the description follows the following guidelines:
- Very clear and concise. This is aimed at human reviewing so it should be short, straight to the point
- It should primarily use mermaid diagrams. Text comes in complement, to explain a diagram or if there is no way to express the thing via a diagram. Choose the best type of diagram(s), among mermaid diagrams, to explain your point. There can be several diagrams in one pr description
- Add a label for the type of pr : bug, feature, refactoring, etc
- Section to include (except if one section does not apply - you can drop it):
  - What : What is the PR about ? What is the issue it is supposed to resolve ?
  - How: how does it solve the issue ? With one or more diagrams
  - Evidence that the issue / feature is implemented and working as epxected
  - Merge danger : will the pr be hard to reverse ? why ?
  - Acceptance criteria fomr the original issue + proof for each acceptance criteria that it is filled.
