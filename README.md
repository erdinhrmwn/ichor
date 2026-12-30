# Ichor

A coding agent for the terminal, in pure [Blood](https://blood-lang.org). It reads your project, changes files and runs commands to solve a task, with any
model behind a server that is compatible with OpenAI.

**It asks before it changes a file or runs a command.** The program sees to that, and not the model.

> Early. For macOS, Linux and Windows.

## Begin

You need macOS 15 on an Apple chip, [Linux](docs/start.md#linux) or [Windows](docs/start.md#windows), and a key for a server that is compatible with OpenAI.

```bash
curl -fsSL https://erdinhrmwn.github.io/ichor/install.sh | sh
```

That puts it into `~/.local/bin`. Later, `ichor update` gets the newest version. On Windows, in PowerShell:

```powershell
irm https://erdinhrmwn.github.io/ichor/install.ps1 | iex
```

Then start it in the folder of a project:

```bash
ichor "The test for prices fails. Find out why and fix it."
```

The first time it asks for the address of your server and the key, which it keeps in a file that only you can read. Then it lists the models of that server and asks which one to use. The model has to support tool calling.

## Read on

| | |
|---|---|
| [Get started](docs/start.md) | installing, settings, and what to do when something goes wrong |
| [Everyday use](docs/use.md) | questions, modes, checks, commands and keys, also in your editor |
| [Safety](docs/safety.md) | what needs your yes, and what Ichor does not protect you from |
| [Rules, skills and tool servers](docs/extend.md) | teaching it something new, and hooks |
| [The exam](exam/README.md) | ten tasks to try it with a real model, also beside other agents |

The same pages as a website: <https://erdinhrmwn.github.io/ichor/>. How it is built: [site](site/README.md).

## Work on it

With [Blood](https://github.com/anomalyco/blood) 0.0.26:

```bash
blood check && blood lint && blood test
blood build ichor.main -o ichor
```

`tools/` checks everything and packs the files of a release into `dist/`. To make those, and install them instead of the latest release:

```bash
(cd tools && blood run release.main)
ICHOR_FROM="file://$PWD/dist" ./install.sh
```

After a release, `release packages FILE` writes what Homebrew and Winget need, from the `SHA256SUMS` of that release.

| File in `src/` | |
|---|---|
| `session.blood` | one agent at work, with a conversation, tools, rights and limits of its own |
| `message.blood`, `model.blood` | the format of the messages, and the way to the server |
| `web.blood` | requests over the web, and what is made of the answers |
| `curl.blood`, `proxy.blood` | a small curl: the talking itself on connections that are kept, and the proxies for it |
| `tool.blood` | the tools as the model sees them |
| `files.blood`, `edit.blood`, `find.blood`, `shell.blood` | what the tools do |
| `jobs.blood` | commands that go on in the background |
| `page.blood`, `html.blood` | pages of the web, and turning them into text |
| `outer.blood`, `far.blood` | tool servers on this computer, and behind a web address |
| `rules.blood`, `hooks.blood` | `AGENTS.md`, files kept away, and commands of the person that run by themselves |
| `worktree.blood` | work beside the project |
| `lines.blood` | events as lines of JSON |
| `acp.blood`, `acp_client.blood` | the way to an editor, and what a conversation shares with it |
| `acp_session.blood`, `acp_person.blood` | a conversation in an editor, and what the person sees of it |
| `update.blood` | new versions of Ichor |
| `guard.blood` | which files are allowed |
| `voice.blood`, `card.blood` | what goes on while it works, and cards for changes and commands |
| `live.blood`, `total.blood`, `words.blood` | the rows that move below the text, what a task came to, and the words of a line that changed |
| `markdown.blood` | answers in Markdown, as a terminal can show them |
| `system.blood` | what differs between macOS, Linux and Windows |
| `sandbox.blood` | what is around a command: nothing, or the sandbox of the system |
| `image.blood` | images that the model gets to see |
| `mention.blood`, `settings.blood` | files named with `@`, and what is shown |
| `stop.blood` | Ctrl-C and closed terminals while it works |
| `person.blood`, `terminal.blood`, `theme.blood` | who is asked, and how it looks |
| `stream.blood` | answers that come in pieces |
| `editor.blood`, `keyboard.blood`, `menu.blood` | the line to write in, the keys, and the lists to choose from |
| `typing.blood` | what the person writes while it works |
| `asking.blood` | questions of the model, and the steps of a task |
| `clipboard.blood` | images that were copied |
| `conversation.blood`, `command.blood` | one task after the other, and the commands between them |
| `record.blood` | conversations that are kept |
| `history.blood` | going back, copies, and writing a conversation down |
| `changes.blood`, `review.blood` | what differs from the last commit, and an agent that looks at it |
| `kept.blood` | files that several Ichors write to |
| `mode.blood` | how much is done without asking |
| `helper.blood` | agents that look something up for another one |
| `skill.blood`, `outer.blood` | skills, and servers for tools |
| `checks.blood`, `project.blood` | how a project is checked, and what is allowed in it |
| `choice.blood` | which model, and remembering that in `~/.config/ichor/models.json` |
| `setup.blood` | asking for the server and its key, and keeping them |
| `main.blood` | what it needs to begin |

The tests answer in place of a server, so they cost nothing and need no key.

## License

[MIT](LICENSE). The program also holds parts of Blood and its library. Their terms are in every download.
