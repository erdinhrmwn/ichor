# Everyday use

Write a task and press Return. Ichor reads what it needs, shows you every change before it makes it, and runs commands to check the result.

## Answer its questions

When Ichor wants to change a file or run a command, it shows you exactly what, and waits. Choose with the arrow keys and Return, or press a letter:

| Key | Answer |
|---|---|
| `y` | Yes, this once |
| `a` | Yes, and to all changes, or to this same command, until the session ends |
| `p` | Yes, and to this command in this project from now on |
| `n` | No. The model is told, and looks for another way or asks you |
| Ctrl-C | Stop the whole task |

`/permissions` lists what you have allowed in a project, and lets you take it back.

A command that you allow can do what you can. To have commands kept in the project, away from your keys and the internet, start with `ichor --sandbox`, or turn the [sandbox](safety.md#the-sandbox) on in `/settings`.

Sometimes the model has a question of its own, with answers to choose from. Take one of them, or choose "something else" and write yours.

## Write while it works

You do not have to wait for the end. Write a line while Ichor works and press Return: the model gets it with its next step. Until then the line waits below, marked `next`. The up arrow takes the last one back, so that you can change it. A command such as `/undo` is marked `then`, as it waits until the task is over.

- When the task is over before that, your line becomes the next task.
- Commands such as `/status` wait until the task is over.
- When Ichor needs an answer while you are writing, it waits until you have sent or deleted your line. So no letter of it is taken for a yes.
- Ctrl-C stops the task. What you wrote and nobody has read yet is back in the input.

While a command runs, you see the last lines that it writes. For a longer task the model names its steps first, and they stay below with how many are done.

When a task has changed files, it ends with a list of them, how long it took and how many tokens it used. In terminals that support links, a click on the name of a file opens it.

Do you prefer a screen where nothing moves? Turn `motion` off in `/settings`.

When a task has taken a while, or there is a question, your terminal calls you: with a message in iTerm2, Ghostty and WezTerm, and with its bell elsewhere. `/settings` turns that off.

## Run a command yourself

Begin a line with `!` to run a command without leaving Ichor. Nobody asks you about it, and the model sees what came of it:

```text
!git log --oneline -5
```

## Modes

Press Shift-Tab to switch. The current mode is shown below the input.

| Mode | What it does |
|---|---|
| asks first | Asks for every change and every command. Ichor starts in this mode |
| changes files freely | Changes files in the project without asking, and shows each change. Commands still need a yes |
| only plans | Reads and searches, changes nothing, and ends with a plan. You then decide whether to carry it out |

## Point at files

Type `@` to pick a file or folder of your project. Ichor reads it right away, so the model does not have to look for it:

```text
Why does the total in @src/price.ts ignore the discount?
```

## Show it an image

Name an image the same way, or drag it from Finder into the terminal:

```text
Why is the button cut off in @shot.png?
```

Or copy an image, such as a screenshot, and press Ctrl-V. On Linux this needs `wl-paste` or `xclip`.

An image that you name may lie outside of the project, such as a screenshot on your desktop. The model can also open images in the project by itself.

Ichor takes PNG, JPEG, GIF, WebP, BMP and TIFF, and makes large ones smaller before it sends them. Photos in HEIC have to be exported as JPEG first. Your model has to support images. If it does not, Ichor says so and goes on without them.

## Checks

Ichor works out how your project is tested from files such as `package.json`, `Cargo.toml`, `go.mod`, `pyproject.toml` or a `Makefile`. After its first change it asks whether to run those checks.

If you say yes, it runs them after every change. When one fails, the model sees the output and repairs what it broke, up to three times. Each may take three minutes.

## Keep something running

A command may take three minutes. For one that does not end by itself, such as the server of a web project, the model can start it in the background, look at what it writes, and stop it again. You are asked first, as with every command.

While something runs, the line below the input says how much. `/running` lists it, and stops what you choose. All of it ends when you leave Ichor, also when the terminal is closed.

## Read the web

The model can read pages, such as documentation. Ichor asks before it gets one, and shows the address. You can allow a server for the session or for the project. A page that leads to another server needs another yes.

It reads the text of a page, and runs none of its scripts. So pages that need a browser may come back empty.

## Send out agents

Some questions take reading a lot of files. For those the model can send out up to four agents at once. Each starts with an empty conversation, reads and searches on its own, and comes back with a report. Your own conversation stays short.

These agents cannot change files, run commands or send out agents of their own. While they work, each one has a row with its title, how many tokens it has used and what it looks at.

Those tokens count towards your session. All agents of one round together get 600,000 at most, one of them 250,000, and never more than half of what your session has left. Before an agent would pass its share, it stops looking and reports what it has found.

## In your editor

Editors that speak the [Agent Client Protocol](https://agentclientprotocol.com) can start Ichor themselves. Set it up once in a terminal, so that it knows your server and your key. Then add it in Zed, in `settings.json`:

```json
{
  "agent_servers": {
    "Ichor": {
      "type": "custom",
      "command": "ichor",
      "args": ["acp"]
    }
  }
}
```

The editor shows what Ichor does, asks you for each change and each command, and cancels a task. The mode, the model and how much it thinks can be chosen there, your skills are there with `/`, and several conversations can work at once. They are the same conversations as in the terminal, so `/resume` finds them.

If the editor does not find `ichor`, write the whole path of it. `"args": ["acp", "--sandbox"]` turns the [sandbox](safety.md#the-sandbox) on.

Ichor reads and writes the files themselves. What you have not saved in the editor it knows only when you attach it. It cannot ask you a question with choices there, and the other commands with `/` are only in the terminal.

## Work beside your project

```bash
ichor --worktree login "Add a page to log in"
```

This works in a folder of its own, `~/.ichor/worktrees/PROJECT/login`, on the branch `ichor/login`. So you can go on in your project meanwhile, or let several of them work at once. The same name goes on there later, and `/resume` lists its conversations.

It is a worktree of Git, and begins with your last commit. What you have not committed is not in it, and neither are files that Git ignores, such as `node_modules` and `.env`. What you allowed in the project is allowed there too.

When you like the result, commit it there, and take it over in your project:

```bash
git merge ichor/login
git worktree remove ~/.ichor/worktrees/PROJECT/login
```

In the [sandbox](safety.md#the-sandbox) Ichor cannot commit there, as the repository itself is outside of that folder.

## Go back, or another way

`/rewind` lists your tasks, and takes you back to just before one of them: with the conversation and the files, or with one of the two. The words of that task are in the input again, so you can ask in another way. The conversation that you left stays in `/resume`.

`/fork` goes on in a copy. Use it to try something without losing where you are.

`/undo` takes back only the file changes of the last task, and leaves the conversation as it is.

All three cover the files that Ichor edited itself. They cannot take back what a command did, and they leave a file alone if somebody has changed it since.

## Get a second look

`/review` lets another agent look for mistakes in what differs from your last commit. It has not seen your conversation, so it takes nothing for granted. It reads and searches, and changes nothing. Its answer becomes part of your conversation: write `fix that` to go on.

## Choose how it thinks

- `/think` asks the model to think less or more before it answers. More takes longer, and more tokens. When your server does not know this wish, Ichor says so and goes on without it.
- `/spare` names a model that goes on when the chosen one is busy, out of reach, or not paid for. It helps until the end of the task, and then the chosen one is back.

## Commands

Type `/` to choose one.

| Command | What it does |
|---|---|
| `/help` | Lists commands and keys |
| `/new` | Starts a new conversation |
| `/resume` | Continues an earlier conversation in this folder |
| `/compact` | Summarizes the conversation, so that it takes fewer tokens |
| `/model` | Switches to another model |
| `/spare` | Names a model that goes on when the chosen one cannot |
| `/think` | Asks the model to think less or more |
| `/permissions` | Lists what runs without asking in this project |
| `/mcp` | Lists tool servers and their tools |
| `/settings` | Shows or hides the model's thinking, looks for new versions or not, calls you or not, keeps the screen still, and turns on the [sandbox](safety.md#the-sandbox) |
| `/running` | Lists commands that run in the background, and stops them |
| `/status` | Shows the server, model, mode, context and tokens |
| `/undo` | Takes back the file changes of the last task |
| `/rewind` | Goes back to before one of your tasks |
| `/fork` | Goes on in a copy of the conversation |
| `/diff` | Shows what differs from the last commit |
| `/review` | Lets another agent look for mistakes in that |
| `/export` | Writes the conversation into a file, without what the tools gave back |
| `/init` | Writes `AGENTS.md`, which tells agents about your project |
| `/exit` | Leaves |

## Keys

| Key | What it does |
|---|---|
| Up, Down | Brings back what you wrote before |
| Right, Return | With an empty input: takes the suggestion shown in grey, or sends it |
| Shift-Tab | Switches the mode |
| Option-Return, Ctrl-J | Starts a new line. Shift-Return works in terminals that report it |
| Option-Left, Option-Right | Moves by words |
| Option-Delete, Ctrl-W | Deletes a word |
| Ctrl-U, Ctrl-K | Deletes to the start or the end of the line |
| Ctrl-V | Shows the model the image that you have copied |
| Ctrl-L | Clears the screen |
| Ctrl-C | Stops the task. While you write, clears the input. With an empty input, leaves |

## Long conversations

Everything that was said goes to the model again with every step. So once a conversation is long, Ichor leaves out what tools answered a while ago, and says how much that was. The model can read it again when it needs it.

A conversation that no longer fits the model is summarized, and the task goes on. The status line shows in red how full it is when that comes near. Your task, and what you wrote while Ichor worked on it, stay word for word. When the model does not write a summary, Ichor goes on with the end of the conversation, cut short. If your server says how large the context is, a bar below the input shows how full it is.

## When something goes wrong

- **The connection is lost.** Ichor says so and asks again after 2, 5, 15 and 40 seconds. An answer that broke off begins again from the start, and nothing in the half of it is run.
- **The terminal is closed.** The command that runs is stopped first, so nothing goes on behind your back.
- **The computer loses power, or the disk is full.** A file that was being changed is the old one or the new one, never half of it.
- **Two Ichors work in one project.** What you allow in one also counts in the other, from its next task on.

Ichor saves every conversation after each step, so closing the terminal costs you one step at most. Find it again with `/resume`.

## Scripts

`--yes` works without asking and exits when the task is done:

```bash
ichor --yes --model NAME "Update the changelog for the last release."
```

This allows file changes in the folder, and commands in the [sandbox](safety.md#the-sandbox). The internet, pages of the web and tool servers stay off limits. Use it on a copy or a branch that you can throw away.

For programs that start Ichor, add `--json`. Each line is then one event:

```json
{"type":"tool","text":"src/price.ts","tool":"read_file"}
{"type":"change","path":"src/price.ts"}
{"type":"command","command":"npm test"}
{"type":"output","output":"12 passed","end":"exit status 0"}
{"type":"text","text":"The tax was added twice. It is fixed."}
{"type":"end","end":"answered","tokens":18200,"cached":0}
```

| `type` | Tells |
|---|---|
| `text` | what the model says |
| `tool`, `change`, `command` | what it does |
| `output`, `check` | what a command, a check or a hook wrote |
| `agent`, `report` | the title of an [agent](#send-out-agents) that was sent out, and that it is back |
| `refused` | what it was not allowed to do, or what did not work |
| `lost`, `model` | that the connection was lost, or that the spare model goes on |
| `end` | how it ended: `answered`, `stopped`, `limit` or `failed`. It is always the last line |

Neither form names your server, so that you can keep the output in a log. An error of the connection may name it, though.

More kinds may come later, so skip those that you do not know. The exit status is 0 when the task was answered.
