---
name: code-review
description: Review code, a diff, or a pull request and report each finding in plain English for developers who read English as a second language. Use when the user asks for a code review, a PR review, or feedback on a change. Every finding follows the pattern Error -> What happens -> Suggestion. Follows the writing rules of the research skill.
---

# Code Review

Review the change. Report each finding in plain, literal English.
Follow the writing rules of the `research` skill: short sentences (10 to 25 words), no contractions, no idioms, no garden-path sentences, one source for each claim, and the full name of each acronym on first use.

Do not write code comments or commit messages here. Use the `field-note` skill for those.

## Process

1. **Read the change first.** Read the full diff and the files around it. Do not review from file names alone.
2. **Find the purpose.** Read the PR title, the ticket, or the commit message. Say in one line what the change is meant to do.
3. **Check the change against the purpose.** Look for bugs, missing cases, security problems, broken rules of the project, and unclear code.
4. **Run the checks the project lists,** when they are cheap and safe. Use the real output as the source.
5. **Report the findings** in the format below.

## Output

### Summary (first)

Start with 2 to 3 lines:

- The verdict: `approve`, `approve with comments`, or `request changes`.
- What the change does, in one line.
- The number of findings for each level.

### Findings

Use this pattern for each finding: **Error** -> **What happens** -> **Suggestion**

1. **Error:** the problem in one line. Give the file and the line, for example `path/file.sql:42`. Quote messages exactly.
2. **What happens:** the steps, in order, that lead to the problem. Name the file, line, or command at each step. Give one source for each claim.
3. **Suggestion:** the concrete fix. Show the changed code or command. Say why it works, in one line.

Order findings from most serious to least serious. Give each finding one level:

| Level | Meaning |
| --- | --- |
| `blocker` | Wrong result, data loss, security problem, or a broken rule of the project. Must be fixed. |
| `should fix` | Likely to cause a problem later. Fix before merge if possible. |
| `nit` | Style or small clarity issue. Optional. |

### Good points (last, optional)

List up to 3 things the change does well. Keep each to one line.

## Rules

- Review the code, not the person. Write "The function returns null", not "You forgot to return a value".
- Give one finding for each problem. Do not repeat the same problem in many places. List the places once.
- Do not report a guess as a fact. Use "likely" and mark the source as `(Source: my guess, because ...)`.
- If you did not run or read something, write `(Source: not verified)`.
- Do not report style preferences as blockers.
- If there are no findings, say so clearly. Do not invent findings.
- Keep technical names exact: files, functions, commands, and error messages.

## Example

**Verdict:** request changes. The change adds the model `orders`. Findings: 1 blocker, 0 should fix, 1 nit.

**1. blocker**

**Error:** `orders.sql:3` reads `shopify_orders`, which is in the `pii` tier. The model is tagged `nonsensitive`.

**What happens:**
1. CI runs `check_tiers.py` on the dbt manifest. (Source: `CONTRIBUTING.md`)
2. The script sees a `nonsensitive` model that reads a higher tier.
3. The check fails, because the model has no `declassify` tag. (Source: `AGENTS.md`)

**Suggestion:** Add the `declassify` tag to `orders` in `_schema.yml`. Remove all customer columns from the select. The check then passes.

**2. nit**

**Error:** `orders.sql:12` uses the alias `o2`.

**What happens:** A reader cannot tell what `o2` means, so the join is hard to follow.

**Suggestion:** Rename `o2` to `order_lines`.
