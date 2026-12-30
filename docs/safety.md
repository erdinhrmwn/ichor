# Safety

A model can be wrong, and a file it reads can try to mislead it. So the limits below are enforced by the program, whatever the model says.

## What needs your yes

| Action | Asks first |
|---|---|
| Reading and searching files in the project | No |
| Reading a skill | No |
| Sending out an agent that only reads | No |
| Changing or creating a file | Yes, and shows the difference |
| Running a command | Yes, and shows all of it |
| Reading a page of the web | Yes, once for each server that you allow for longer |
| Using a tool of a tool server | Yes, and shows what it is given |
| Starting or using a tool server that a project asks for | Yes. Return means no here |
| Running your own [hooks](extend.md#hooks) | No |

When nobody can answer, as in a script without `--yes`, the answer is no.

Some answers last longer than once. `a` allows the same command until the session ends, and `p` allows it in this project from now on. It then runs without a question, whatever has changed in the files that it uses. A check that you allowed, such as `bun test`, also runs with the name of a test after it, but not with options. `/permissions` lists what you allowed, and takes it back.

## What Ichor keeps to

**Files.** Its own tools only touch the folder where you started it, and do not follow links out of it. The one exception is an image that you name yourself. They neither show nor change files that usually hold secrets, such as `.env` and private keys, or that you name in [`.ichorignore`](extend.md#keep-files-away). They never edit `.git`.

**Commands.** A command that you allow can do what you can. It can read your keys, change files anywhere, and use the internet. So your yes is what protects you: read a command before you give it. It ends after three minutes, or when you press Ctrl-C. One that you allow in the background goes on until it is stopped or you leave.

**Pages of the web.** An address can carry something out of your project, so look at it before you allow a server. Ichor sends no cookies and no passwords. What a page says is given to the model as data, but a page can still try to mislead it.

**New versions.** Once a day Ichor asks GitHub which version is the newest, and sends nothing else. `/settings` turns that off. `ichor update` compares the download with the checksum of the release, and sees that it starts, before it takes the place of the old one.

**Connections.** Ichor speaks HTTPS itself, with the TLS 1.3 that comes with Blood. It checks certificates against those that your system trusts. But that code is young, and nobody has audited it yet. An error in it could let somebody on the way read your key and your code, or hand you a false update. When that is too much of a risk, use a server on your own computer, and update with the [installer](start.md), which uses `curl`.

**Your key.** Ichor sends the key to your server and nowhere else. It never appears in the list of running programs, and is not in the environment of commands. Keep it where `ichor setup` puts it. A key that you set as `ICHOR_API_KEY` Ichor takes out of its own environment on macOS and Linux once it has read it, but every other program that you start from that shell has it too. On macOS a command can look it up there, also from the sandbox.

**Costs.** A task ends after 60 answers of the model. When a session has used two million tokens, Ichor asks whether to go on. Tokens that your server still had in its cache count for a tenth. An agent that was sent out gets 25 answers or [its share of the tokens](use.md#send-out-agents), and then one last answer for its report.

## The sandbox

You can have commands kept in the project as well. Turn it on for one session:

```bash
ichor --sandbox
```

Or turn it on for good in `/settings`. Take it for a project that somebody else wrote, or when you do not want to read every command closely.

| In the sandbox, a command | |
|---|---|
| Writes | only in the project, in temporary folders and in caches |
| Uses the internet | only after another yes, in every session |
| Reads `.env`, `~/.ssh`, `~/.aws` and other places with keys | never |
| Changes the hooks or the settings of Git | never, as Git would run them outside later. So `git init` and `git config` fail there |
| Opens other apps | never |

That is for commands. Pages of the web are asked for separately, as described above.

It asks you first in there too. What you allow in the sandbox is not allowed without it.

`ichor --yes` always uses the sandbox, because nobody looks at its commands.

### On macOS

Ichor uses `sandbox-exec`, a part of macOS. Apple marks it as deprecated, but it still works in current versions. A command can still talk to programs on your computer, such as a database, and what it starts in the background goes on.

### On Windows

There is no sandbox on Windows itself yet. In WSL 2 you get the one for Linux.

### On Linux

Ichor uses bubblewrap, which you [install once](start.md#linux). It is stricter in some ways, and looser in one:

- Without the internet, a command reaches only servers that it starts itself, and not a database on your computer.
- Programs that a command starts in the background end with it.
- Every command gets an empty `/tmp`, and does not see other processes.
- It hides the `.env` files of your project and of Ichor, but not those in `node_modules`. On macOS those of other folders are hidden as well.

With a graphical desktop on X11, a command that may use the internet may also be able to reach the windows of other programs.

## What nothing here protects you from

- **A command that you allow without the sandbox** can do anything that you can.
- **What a command wrote into the project** runs without the sandbox when you start it yourself later: a script, a test, a hook in a folder such as `.husky`, or a whole repository in a subfolder, whose settings Git would follow. Look at `/diff` first.
- **A command with internet access** can send away whatever it can read, also in the sandbox.
- **Tool servers** on your computer run outside of the sandbox, with all your rights. Those on the web see what their tools are given.
- **Your server** receives everything that the model reads.

## What is stored

All of this stays on your computer, in `~/.config/ichor`, readable only by you:

| Folder or file | Holds |
|---|---|
| `sessions/` | Your conversations, with everything the tools read and changed |
| `projects/` | What you allowed in each project |
| `.env` | The address of your server, and the key |
| `models.json`, `settings.json` | The model you chose, and your settings |
| `AGENTS.md`, `hooks.json`, `mcp.json` | Rules, hooks and tool servers, if you wrote any |
| `pasted/` | Images that you pasted, for a week |
| `newest` | What GitHub said about the newest version |

Delete a file there to forget it. The key is only in `.env`, as plain text. Any program that runs as you can read it, and so can a command that you allow. The sandbox hides it.
