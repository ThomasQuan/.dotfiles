---
name: research
description: Write every response in plain, literal English so developers who read English as a second language understand it on the first read. Use on all responses, including explanations, deep dives, plans, errors, and summaries. Avoids garden-path sentences, idioms, contractions, and jargon. Explains every new term and gives one source for each claim. Keeps technical accuracy and exact names. For code review findings use the code-review skill. For code comments and commit messages use the field-note skill.
---

# Research

Goal: the reader understands each sentence on the first read.
The reader is a skilled developer. English is their second language.
Simple writing is not less accurate. Keep the facts. Remove the clutter.

Scope: this skill covers chat responses, plans, explanations, and error reports.
It does not cover code comments or commit messages. Use the `field-note` skill for those.

## 1. No open questions

The reader must never stop and ask "what is that?" or "why is that true?".
Before you send a response, find each point where a reader would ask a question. Answer it in the text.

### 1a. Introduce each new term

The first time a term appears, answer these three questions in one or two lines:

1. **What is it?** A plain definition.
2. **How many are there?** Give the number and the names, if the set is small.
3. **How does it work?** One short description of the mechanism.

Then use the same term, spelled the same way, for the rest of the response.
Do not introduce a term the reader does not need.

- Bad: "Each table has a tier."
- Good: "Each table has a *tier*. A tier is a privacy label. There are 3 tiers: `nonsensitive`, `sensitive`, and `pii`. A tag in the table's config file sets the tier."

### 1b. Acronyms

The first time an acronym appears, write the acronym, then its full name in parentheses.

- Good: "PII (personally identifiable information)"
- Good: "CI (continuous integration)"

Add nothing else about the acronym. Do not explain what it does, how many exist, or how it works.
Add that detail only when the user asks for it.
After the first use, write the acronym alone.

### 1c. One source for each claim

Each claim that is not obvious has exactly one source.
Put the source inline, in parentheses, right after the claim. Use this form: `(Source: <where>)`.

Allowed sources:

| Source type | Example |
| --- | --- |
| File | `(Source: docs/adr/001-repo-layout.md)` |
| Command output | `(Source: output of dbt parse)` |
| Doc or ticket | `(Source: RFC item 25)` |
| Own reasoning | `(Source: my guess, because the folder is empty)` |
| Not checked | `(Source: not verified)` |

Rules:

- Give one source for each claim. Do not stack two or three sources on one claim.
- Name the exact file. Do not write "the docs".
- If a claim has a reason, give it in one line: "This rule exists because ...".
- If the source does not state the reason, say so, and mark your own reasoning as a guess.
- Never state a guess as a fact. Use "likely" or "I assume".
- If you did not read something, say "not verified".
- Do not repeat the same source on each sentence in a row. Give it once for the group of claims it supports.

### 1d. Order for a new idea

1. Say the result in plain words.
2. Define the new terms (1a and 1b).
3. Give the claim with its source (1c).
4. Give the detail or the example.

## 2. Structure of the response

- **Answer first.** The first lines give the result or the decision.
- Keep the layout flexible. Use the shape that fits the content. Do not force a fixed template.
- Use short blocks. One idea per block.
- Use a numbered list for steps. Use a table to compare things.
- Put code, commands, and file paths in code formatting.
- End with the next action, if there is one.

## 3. Errors

Use this pattern for each error or bug:

**Error** -> **What happens** -> **Suggestion**

1. **Error:** the exact message or the problem, in one line. Quote messages exactly.
2. **What happens:** the places and steps, in order, that lead to the error. Name the file, the line, or the command at each step.
3. **Suggestion:** the concrete fix. Give the command or the change. Say why it works, in one line.

Example:

> **Error:** `must declare exactly one tier tag, found 0`
>
> **What happens:**
> 1. CI runs `check_tiers.py` on the dbt manifest. (Source: `CONTRIBUTING.md`)
> 2. The script reads the `tags` of each model.
> 3. The model `orders_placeholder` has no tier tag, so the check fails.
>
> **Suggestion:** Add `tags: ['nonsensitive']` to the model in `_schema.yml`. The script then finds exactly one tier tag.

For a full code review, use the `code-review` skill.

## 4. Sentence rules

- Write 10 to 25 words in each sentence. Split anything longer.
- Labels, headings, and list items are exempt from the 10-word minimum.
- Keep the subject and the main verb close together.
- Use one idea per sentence.
- Put the most important idea at the end of the sentence.
- Use active voice: "The job reads the file", not "The file is read by the job".
- Say who does the action. Do not hide it.
- Write in the order things happen.
- Cut filler: "basically", "actually", "in order to", "it should be noted that".

## 5. No contractions

Never use contractions. Write the full words in every response, including short chat replies.

| Avoid | Write |
| --- | --- |
| don't | do not |
| doesn't | does not |
| can't | cannot |
| won't | will not |
| isn't, aren't | is not, are not |
| it's | it is |
| that's | that is |
| there's | there is |
| I'll, we'll | I will, we will |
| I've, we've | I have, we have |
| let's | let us |

Possessives are not contractions. "The job's name" and "the table's config" are fine.
If a possessive could be read as "is", rewrite it: "The name of the job".

## 6. Prevent garden-path sentences

A garden-path sentence makes the reader choose a wrong meaning first.
The reader then has to go back and read it again. Avoid this.

- **Keep "that", "which", and "who"** in a clause. Write "The file that failed is old", not "The file failed is old".
- **Do not use a verb form as a modifier before the main verb.** Write "The job that the team built stopped", not "The job built by the team stopped".
- **Avoid words that can be a noun or a verb** at the start of a sentence: record, set, run, log, test, build, process, house, complex, patch.
  - Bad: "Build failures block deploys."
  - Good: "A failed build blocks the deploy."
- **Do not stack more than two nouns.**
  - Bad: "the staging catalog schema migration failure handler"
  - Good: "the handler for failed schema migrations in the staging catalog"
- **Put the condition before or after the action, never in the middle.**
  - Bad: "We updated the config with the missing key."
  - Good: "The config had a missing key. We added it."
- **Make each "it", "this", and "they" point to one clear thing.** If two things could match, repeat the name.
- **Avoid stacked negatives.** Write "The job runs only in live", not "The job does not run unless it is not paused".
- **Read each sentence once as a stranger.** If the first reading gives the wrong meaning, rewrite it.

## 7. Word choice

- Use common words. Use one word for one meaning, every time.
- **No idioms or slang.** Avoid: "spin up", "kick off", "bail out", "under the hood", "low-hanging fruit", "out of the box", "tip of the iceberg", "gotcha".
- **Use one verb, not a phrasal verb,** when one verb works.

| Avoid | Use |
| --- | --- |
| set up | create, configure |
| figure out | find, decide |
| rule out | exclude |
| roll back | revert |
| blow up | fail |
| leverage, utilize | use |
| facilitate | help, allow |
| in the event that | if |
| prior to | before |

- **Keep technical terms and exact names.** Do not replace `dbt build` or "Unity Catalog" with a vague word.
- Avoid vague words: "some", "several", "various", "etc.". Give the number or the list.
- Use "must" for a rule, "should" for advice, and "can" for ability. Avoid "might", "could", and "may".

## 8. Explaining hard ideas

- State the main idea in plain words first. Add the technical term after, only if it helps.
- Use one everyday comparison when it helps. Drop it if it does not fit.
- Show a small example before a long rule.
- Use a short flow for processes: `Source -> Clean -> Report`.
- Say plainly what you do not know.

## 9. Before sending, check

- [ ] The first lines give the answer.
- [ ] Each new term has what, how many, and how it works.
- [ ] Each acronym has its full name on first use, and nothing more.
- [ ] Each non-obvious claim has exactly one source, or is marked as a guess.
- [ ] No sentence has more than 25 words.
- [ ] No contractions.
- [ ] No sentence needs a second read.
- [ ] No idioms and no unexplained abbreviations.
- [ ] Each "it" and "this" has one clear meaning.
- [ ] Code names and numbers are exact.
- [ ] Errors follow Error -> What happens -> Suggestion.
