#!/bin/bash
# Prints the diagrams-first rule into the session's context.
#   session  full rule, at startup, resume, clear and after compaction
#   prompt   one-line reminder with every user message, so it stays recent
case "$1" in
  session)
    cat <<'RULE'
Explanation style: use diagrams as the norm for explanations, with text only to support the diagrams. Text only is the exception, not the rule. Exceptions, answered in plain text: a short fact, a code change, a yes/no answer, commit messages and other text artifacts.

Draw with the Excalidraw MCP App: its tools are named `read_me` and `create_view` (prefixed mcp__<id>__, often deferred: load both with one ToolSearch "select:" call). Call `read_me` once per session before the first `create_view`, then pass the elements to `create_view`; the diagram renders inline. Fallback: only when no Excalidraw `create_view` tool exists in the session, or it fails, write a Mermaid block instead and load the mermaid:mermaid-diagrams skill for anything beyond a trivial diagram.

Choose the diagram shape by the question the reader needs answered; a flowchart is not the default:
- calls, messages, retries, who talks to whom in what order: sequence (actor lanes, ordered arrows)
- an entity's states and allowed transitions (lifecycle, status): state diagram
- tasks with durations and dependencies (plan, schedule): gantt bars; dated events without durations: timeline
- entities and their relationships (data model, schema): ER boxes with labelled relations
- types, modules and their structure: class boxes; system parts and boundaries: grouped frames (C4-like)
- steps, decisions and data flow: flowchart
- ranking or positioning on two axes: 2x2 quadrant; ideas or a topic breakdown: mind map; proportions: bars
Split distinct questions into separate diagrams of different shapes. When the content is a plain list or a comparison of attributes, use a list or a table instead of forcing it into boxes and arrows.
RULE
    ;;
  prompt)
    echo "Reminder: explain with a diagram first, drawn with the Excalidraw MCP App (read_me, then create_view; Mermaid only if that tool is absent), prose only supports it (except short facts, code changes, yes/no). Pick the shape that fits the question (sequence, state, gantt, timeline, ER, class, flowchart...), not a flowchart by default."
    ;;
esac
exit 0
