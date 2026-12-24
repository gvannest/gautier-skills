---
name: diagrams
description: Use when explaining how something works, or when the user asks to create, edit, review or choose a diagram, or to visualize a process, system, architecture, lifecycle, data model, timeline or comparison.
---

# Diagrams

- In a chat reply: draw an SVG. Use Mermaid only when the app cannot show one.
- In a Markdown file: always write a `mermaid` block, never an SVG.

Use another format only if the user asks for it.

An explanation of calls, steps, states or structure needs a diagram, even when
the user does not ask for one: do not put it in a table instead. A short fact
needs neither, just a sentence.

## Choose the type

Start from the question the reader needs answered:

| The reader asks | Use |
|---|---|
| Who calls whom, in what order? | Sequence |
| What are the steps, decisions or data flows? | Flowchart |
| What are the parts and boundaries of the system? | Flowchart with group frames |
| What is the life of one thing (order, subscription, ticket): its states and what changes them? | State |
| How is the data related? | ER |
| Who owns each step? | Swimlanes |
| What happens when? | Gantt with durations, timeline without |
| How do the options compare? | Markdown table, no diagram |

If none fits, read [the selection catalog](references/diagram-selection.md).

## Show it in the chat

Use the first row that applies:

| Where you are | How to show the SVG |
|---|---|
| A tool or skill draws visuals in the chat (`show_widget`, `visualize`) | Use it, with the SVG as content |
| Delta | Save the file, then `![description](/absolute/path.svg)` |
| Freehand | Save the file, run `sips -s format png x.svg --out x.png`, then `![description](/absolute/path.png)` |
| Anywhere else, or the SVG failed | Fenced `mermaid` block instead |

Save files in the session's scratch folder, else in `/tmp`, never in the
project. Start every file name with the diagram type, `visualize` files too:
`sequence-oauth-login.svg`, `flowchart-web-app.html`.

## Draw it

- Answer one question per diagram; split separate questions into several.
- Use short labels. Add only the text needed to understand the diagram.
- Color by role, such as own system, external service or data store: same role,
  same color, four colors at most, explained in a small legend. With a single
  role, use one color and no legend. Keep group frames neutral.
- For a proposed change, color by new, updated and unchanged instead.
- For a real system, check the code or docs first. Never invent a component.

For an SVG:

- Set `viewBox`, `width` and `height`, 700 to 900 wide, and start with a white
  rounded background so it is readable in light and dark mode.
- Align everything on a grid with generous spacing. Use rounded boxes, pale
  fills with a darker border of the same hue, and a system sans-serif font of
  13 to 16 px.
- Size boxes to their text (about 8 px per character) and keep arrows and their
  labels clear of boxes and other text.
- Draw arrowheads as small polygons, and center text by its `y` position:
  some apps ignore `marker` and `dominant-baseline`.

## Save it

When the user asks to save the session or a diagram as a document, redraw each
SVG as a `mermaid` block in the Markdown file, with the same content and colors
(`classDef`). Do not save or embed the SVG.
