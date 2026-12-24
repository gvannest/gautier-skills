---
name: mermaid-diagrams
description: Use when explaining how something works, or when the user asks to create, edit, review or choose a diagram, or to visualize a process, system, architecture, lifecycle, data model, timeline or comparison, even without mentioning Mermaid.
---

# Mermaid diagrams

Draw diagrams directly in the chat reply, in a fenced `mermaid` block.
Use another tool or format only if the user asks for it.

## Choose the type

Start from the question the reader needs answered:

| The reader asks | Use |
|---|---|
| Who calls whom, in what order? | Sequence |
| What are the steps, decisions or data flows? | Flowchart |
| What are the parts and boundaries of the system? | Flowchart with subgraphs |
| Which states can it be in, and what changes them? | State |
| How is the data related? | ER |
| Who owns each step? | Swimlanes |
| What happens when? | Gantt with durations, timeline without |
| How do the options compare? | Markdown table, no diagram |

If none fits, read [the selection catalog](references/diagram-selection.md).

## Draw it

- Answer one question per diagram; split separate questions into several.
- Use short labels, in double quotes when they contain punctuation.
- Leave out colors and styles unless they carry meaning.
- When showing a proposed change, mark which components are new, updated or
  unchanged, and add a small legend.
- For a real system, check the code or docs first. Never invent a component.
- Add only the text needed to understand the diagram.

## Save it

When the user asks to save the session or a diagram as a document, copy the
`mermaid` blocks into the Markdown file. Do not create separate diagram files.
