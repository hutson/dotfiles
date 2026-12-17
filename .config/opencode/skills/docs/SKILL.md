---
name: Docs
description: Markdown (CommonMark) and AsciiDoc syntax and style, plus prose guidance for documentation and inline code comments. Load when writing or reviewing docs, code comments, or any prose in markdown, txt, or yaml files.
---

## Markdown Conventions

- One blank line between blocks; no trailing double-space hard breaks for soft wraps (use the source formatting the project already uses).
- One line per paragraph; never hard wrap (project rule in `AGENTS.md` Documentation Rules; existing files keep the wrapping style they already use).
- Heading text in sentence case unless the project convention says otherwise; keep readme.md lowercase (project rule).

Authoritative list for markdown/asciidoc syntax. Only fetch these pages to clarify syntax or resolve conflicts, through the Kagi MCP extract tool (`kagimcp_kagi_extract`); `webfetch` is policy-denied.
- CommonMark 0.31.2 - https://spec.commonmark.org/0.31.2/
- Asciidoctor quick reference - https://docs.asciidoctor.org/asciidoc/latest/syntax-quick-reference/

## Prose

Guidance for prose you write or review: standalone docs (markdown, txt, yaml) and inline code comments. The full catalogue of model writing habits grows too fast to track, so this section keeps only the common, persistent issues that matter in any prose, whoever wrote it. Each issue carries a short list of the worst offenders.

- Use plain, common words; avoid rare or fancy ones.
- Short sentences, one idea each.
- Active voice.
- Concrete statements with real names and numbers where you have them.
- Targeted and neutral tone; leave out claims of importance.

### Vocabulary Density

Avoid stacking words. One or two per page may be coincidence; several in a paragraph constitutes a pattern that must be avoided. Here are the current list that should be avoided.: `delve`, `leverage`, `tapestry`, `robust`, `meticulous`, `showcase`, `landscape`, `intricate`, `foster`, `enhance`, `align with`, `vibrant`. Reach for the plain word: `use` instead of `leverage`, `details` instead of `intricacies`.

### Em Dashes

Never use em dashes. Use commas or colons to join clauses, and parentheses for asides.

### Negative Parallelisms

Do not define a thing by what it is not. Skip patterns like `not just X, but also Y`, `not X, but Y`, and `Y rather than X`. State the positive claim directly. Write `it runs the tests`; skip `it is not just a linter, it also runs the tests`.

### Undue Importance Claims

Keep documentation targeted and neutral. Do not dress up a fact with broad claims of importance such as `crucial`, `vital`, `game-changing`, `underscores the importance of`, or `plays a key role in`. State what the thing does; leave out claims about how much it matters.

