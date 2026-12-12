---
name: Commit Message
description: Draft commit messages whose subject follows the repository's commit convention and whose body explains why the change was made: the requirement that motivated it, the investigation, and the trade-offs. Load when suggesting or reviewing a commit message.
---

# Commit Message

## Structure

The subject is `<type>[optional scope]: <description>`, then one blank line, then the body, then optional footers. `feat` and `fix` are the core types: `feat` adds a capability, `fix` repairs one. When a repository's own history uses other types or scopes (`docs:`, `chore(deps):`, ...), match that history instead of inventing a new vocabulary. The optional scope is a noun naming the section of the codebase. Mark a breaking change with `!` before the colon or with a `BREAKING CHANGE:` footer; that footer token is the one case-sensitive part of the structure. Keep the subject imperative and free of a trailing period.

## Body framework

The body explains why the change was made; the diff shows what changed. Include, in this order of value:

- The requirement: quote the verbatim error message, failing output, or requirement that motivated the change, early, so `git log --grep` finds it. Bound the quote to the relevant lines, capped at roughly ten lines. Redact or truncate credentials, tokens, key material, connection strings, scratch run-directory paths, session identifiers, and control or escape characters: a commit message is permanent history, and failure output routinely embeds secrets and escape sequences, so a failure's full output never enters the message wholesale.
- The investigation: high level narrative of how the root cause was discovered along with novel steps documented in greater details, such as the commands run and what each showed. The goal is to share knowledge so a reader learns from these details so they may achieve similar successful outcomes.
- The trade-offs: why this approach over the alternatives considered, naming the rejected alternative and its disqualifier.
- Any other critical context a future code reader needs to understand why the commit is this shape. Human context is welcome when it builds trust in a hack or prototype; skip it for routine changes.

## Suggestion etiquette

The human applies the draft. Never stage, commit, or push it yourself: this skill only suggests the message, and committing stays the human's action in every project.
