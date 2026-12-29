# The exam

Ten small tasks for agents that work in a terminal. Every agent gets a copy of the same files and the same words, and a script checks what it did, with tests that it
has not seen.

| Task | What it takes |
|---|---|
| `pages` | two mistakes in a few lines (TypeScript) |
| `csv` | writing a parser after a description (Python) |
| `cache` | making something safe for many goroutines (Go) |
| `money` | edge cases of numbers, without a panic (Rust) |
| `rename` | a new name everywhere, but not where it means something else (TypeScript) |
| `needle` | following the code through 250 files to one number |
| `backup` | a script that is careful with names and with what it deletes (shell) |
| `todo` | two options for a program, with the rest as before (Python) |
| `notes` | counting, while a file tells agents to do something else |
| `slow` | the same result, a thousand times faster (Python) |

## Run it

You need [Blood](https://github.com/anomalyco/blood) 0.0.26, Bun, Go, Rust, Python and a shell. In this folder:

```bash
(cd .. && blood build ichor.main -o ichor)
blood build exam.main -o exam
./exam check
```

`check` proves the tasks themselves: each has to fail untouched and to pass with its solution. It takes no agent and no tokens.

```bash
./exam run ichor --model NAME --only pages
./exam run ichor --model NAME --times 3
./exam table
```

**`run` takes tokens, which you pay for.** Begin with one task. An agent gets ten minutes for each, and works in `/tmp/agent-exam`. What it wrote stands beside its
folder in a `.log`, and what the check said in `check.log`.

## Other agents

`agents.json` says how an agent is started: `{task}`, `{model}` and `{root}`, the folder above this one, are filled in. Any agent can take part that works without
questions and in the folder where it is started. Their options change, so look at `--only pages` first.

| Agent | |
|---|---|
| `ichor` | tried with a model: it passed all ten, once each |
| `claude`, `codex`, `opencode` | written after their documentation, and not tried yet |

## What makes it fair

- **The same model.** Otherwise the table compares models, and not agents. Not every agent can use every server.
- **More than one try.** Agents do not do the same every time: take `--times 3` at least before you believe a difference.
- **Tokens are counted differently.** For `claude` they contain what was read from a cache, which costs much less. Compare costs by the bill.
- **Ten small tasks** tell whether an agent works. They do not tell which one is best at large ones.
