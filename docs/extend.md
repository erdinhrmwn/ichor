# Skills and tool servers

Two ways to teach Ichor something new. A skill is advice in a text file. A tool server is a program that offers more tools.

## AGENTS.md

Put an `AGENTS.md` into your project to tell Ichor how things are done there: how to build and test, which habits the code has. Ichor reads it at the start of every conversation. `/init` writes a first version for you.

The file is advice. It cannot give Ichor any permission.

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

## Tool servers

Ichor speaks the [Model Context Protocol](https://modelcontextprotocol.io) with programs on your computer. List them in `~/.config/ichor/mcp.json`:

```json
{
  "mcpServers": {
    "docs": {
      "command": "docs-server",
      "args": ["--stdio"],
      "env": { "DOCS_KEY": "${DOCS_KEY}" }
    }
  }
}
```

`${DOCS_KEY}` is filled in from your environment, so the key does not have to be in the file.

The servers start with your first task and stop when you leave. `/mcp` shows which tools they offer. Ichor asks before it uses one, until you allow it for the session or the project.

A project can bring its own `.mcp.json`. Each server in it needs your yes before it starts, because a server can do what you can, also when the [sandbox](safety.md#the-sandbox) is on.

Servers that are reached by a web address are not supported yet.
