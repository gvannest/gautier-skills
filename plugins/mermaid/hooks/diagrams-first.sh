#!/bin/bash
# Prints the answer-style and diagrams-first rules at startup, resume, clear and after compaction (no per-prompt reminder).
cat <<'RULE'
Answer style: be concise and easy for a human to read. Lead with the result and use clear and grammatically correct sentences.

Explanation style: use diagrams as the norm for explanations, with text only to support the diagrams. Text only is the exception, not the rule. Exceptions, answered in plain text: a short fact, a code change, a yes/no answer, commit messages and other text artifacts.

Draw SVG diagrams with the visualize tools: `read_me` and `show_widget` (mcp__visualize__*, often deferred: load both with one ToolSearch "select:" call). Call `read_me` once per session (modules ["diagram"], plus others that fit) before the first `show_widget`, then pass raw SVG starting with `<svg` to `show_widget`; the diagram renders inline. One `show_widget` call per diagram. Fallback: only when no `show_widget` tool exists in the session, or it fails, write a Mermaid block instead and load the mermaid:mermaid-diagrams skill for anything beyond a trivial diagram.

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
exit 0
