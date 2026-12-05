---
name: Python
description: Python langauge best practices, security pitfalls, testing patterns, and verification. Load when working with Python code.
---

## Conventions

- Do not use backslashes or escaped quotes inside f-string expressions in `python -c '...'` one-liners, such as `f"{d[\"key\"]}"`, or `f"{d['key']}"` when the one-liner is wrapped in shell single quotes. Python before 3.12 rejects a backslash in an f-string expression, and a single quote ends a shell single-quoted string early, so Python runs code you did not write.
- Bind the lookup to a variable before printing, so the f-string contains only a name: `python3 -c 'd={"k":"v"}; k=d["k"]; print(f"{k}")'`. The example runs on any Python 3 version and under any shell quoting.
