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
| Running a command with internet access | Yes, again in every session |
| Using a tool of a tool server | Yes, and shows what it is given |
| Starting a tool server that a project asks for | Yes. Return means no here |

When nobody can answer, as in a script without `--yes`, the answer is no.

## What Ichor keeps to

**Files.** Ichor only touches the folder where you started it, and does not follow links out of it. The one exception is an image that you name yourself. It neither shows nor changes files that usually hold secrets, such as `.env` and private keys, and never edits `.git`.

**Commands.** Every command runs in the macOS sandbox:

- It writes only in the project, in temporary folders and in caches.
- It reaches programs on your computer, but not the internet unless you allow that.
- It cannot read `.env`, `~/.ssh`, `~/.aws`, the keychain files and other places with keys.
- It cannot open other apps.
- It ends after three minutes, or when you press Ctrl-C.

**Your key.** The key goes to your server and nowhere else. It never appears in the list of running programs, and commands do not get to see it.

**Costs.** A task ends after 60 answers of the model, and a session after two million tokens.

## What it does not protect you from

- **A command with internet access** can send away whatever it can read, and that is most of your files.
- **A command without internet access** can still talk to programs on your computer, such as a database.
- **Programs that a command starts in the background** go on after it has ended.
- **Tool servers** run outside of the sandbox, with all your rights.
- **Your server** receives everything that the model reads.

Read a command before you say yes, above all in a project that somebody else wrote.

macOS marks the sandbox tool that Ichor uses, `sandbox-exec`, as deprecated. It still works in current versions.

## What is stored

All of this stays on your Mac, in `~/.config/ichor`, readable only by you:

| Folder or file | Holds |
|---|---|
| `sessions/` | Your conversations, with everything the tools read and changed |
| `projects/` | What you allowed in each project |
| `.env` | The address of your server, and the key |
| `models.json`, `settings.json` | The model you chose, and your settings |

Delete a file there to forget it. The key is only in `.env`, as plain text. Other programs that you start yourself can read it, as they can read all of your files. Commands of the model cannot: the sandbox hides it.
