# Rules, skills and tool servers

Rules say how things are done in your projects. Skills are advice that is read when it fits. Hooks are commands of yours that run by themselves. Tool servers offer the model more tools.

## AGENTS.md

Put an `AGENTS.md` into your project to tell Ichor how things are done there: how to build and test, which habits the code has. Ichor reads it at the start of every conversation. `/init` writes a first version for you.

There can be more than one:

| File | Holds for |
|---|---|
| `~/.config/ichor/AGENTS.md` | You, in all projects |
| `AGENTS.md` in the folder where you start Ichor | The project |
| `AGENTS.md` in a folder below that | That folder. Ichor reads it together with the first file from there |

These files are advice. They cannot give Ichor any permission.

## Keep files away

Name files in `.ichorignore`, in the folder where you start Ichor, and no tool of Ichor lists, shows or changes them, also not through a link or a skill of the project. It is written like a `.gitignore`:

```text
customers/
*.sqlite
```

It has to be a text in UTF-8, or no file is read until it is. Ichor does not change it itself. A command that you allow can still read what is named there.

## Skills

A skill is a folder with a `SKILL.md`. Its head says when to use it:

```markdown
---
name: release
description: How we publish a new version. Use it when somebody asks for a release.
---

1. Update the changelog.
2. Run all checks.
```

Ichor looks for skills in these places, in this order:

1. `~/.config/ichor/skills`
2. `~/.agents/skills`
3. `~/.claude/skills`
4. `.agents/skills` and `.claude/skills` in your project

So skills that you wrote for Claude Code work here too. If two have the same name, the first one counts.

The model reads a skill when it fits the task. To use one yourself, type `/` and its name, then what it is for:

```text
/release version 1.4
```

Only the text of a skill is used. Hooks and permissions in its head do nothing in Ichor.

## Hooks

A hook is a command of yours that runs at a certain moment. Write them into `~/.config/ichor/hooks.json`:

```json
{
  "before_command": ["~/bin/check-command"],
  "after_change": ["prettier --write \"$ICHOR_FILE\""],
  "after_task": ["say done"]
}
```

| Hook | Runs | Finds in its environment |
|---|---|---|
| `before_command` | before each command of the model, and before you are asked about it. If it fails, the command is refused | `ICHOR_COMMAND` |
| `after_change` | after each change to a file. What it makes of the file is what counts | `ICHOR_FILE`, from the project on |
| `after_task` | when a task has been answered | |

The model is told when a hook fails, and what it wrote. Hooks run in the folder of the project without a question, and in the sandbox when that is on. A project cannot bring any of its own. When `hooks.json` cannot be read, commands are refused until that is mended.

They are lines for `sh`, and on Windows for PowerShell, where you write `$env:ICHOR_FILE`.

## Tool servers

Ichor speaks the [Model Context Protocol](https://modelcontextprotocol.io) with programs on your computer, and with servers on the web. List them in `~/.config/ichor/mcp.json`:

```json
{
  "mcpServers": {
    "docs": {
      "command": "docs-server",
      "args": ["--stdio"],
      "env": { "DOCS_KEY": "${DOCS_KEY}" }
    },
    "tickets": {
      "url": "https://tickets.example.com/mcp",
      "headers": { "Authorization": "Bearer ${TICKETS_KEY}" }
    }
  }
}
```

`${DOCS_KEY}` is filled in from your environment, so the key does not have to be in the file. The key for your model is never filled in.

The servers start with your first task and stop when you leave. `/mcp` shows which tools they offer. Ichor asks before it uses one, until you allow it for the session or the project.

A project can bring its own `.mcp.json`. Each server in it needs your yes before it is used. One that runs on your computer can do what you can, also when the [sandbox](safety.md#the-sandbox) is on.

A server on the web needs an address with `https://`, unless it runs on your computer. Ichor cannot sign in to one in a browser, so it needs a key that you can write down. It speaks the Streamable HTTP of the protocol from 2025. Servers that only know the older SSE, or only the version of July 2026, do not work.
