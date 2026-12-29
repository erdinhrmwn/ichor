# Get started

Ichor runs on:

| System | Needs |
|---|---|
| macOS | macOS 15 or later, on an Apple chip |
| Linux | glibc 2.34 or later, such as Ubuntu 22.04 or Debian 12, and [bubblewrap](#linux). For x86-64 and ARM |
| Windows | [WSL 2](#windows), with the version for Linux in it |

You also need a server that is compatible with OpenAI.

## Install it

```bash
curl -fsSL https://raw.githubusercontent.com/erdinhrmwn/ichor/main/install.sh | sh
```

That puts one program, `ichor`, into `~/.local/bin`. If your shell does not look there yet, the script shows you the line to add to `~/.zshrc`. It changes none of your files itself.

You can [read the script](https://github.com/erdinhrmwn/ichor/blob/main/install.sh) before you run it. To install to another folder, name it:

```bash
curl -fsSL https://raw.githubusercontent.com/erdinhrmwn/ichor/main/install.sh | ICHOR_BIN="$HOME/bin" sh
```

To update, run the first command again. To remove Ichor, delete `~/.local/bin/ichor`. Your settings and conversations are in `~/.config/ichor`.

### Linux

Ichor makes its [sandbox](safety.md#linux) with bubblewrap. Without it Ichor can read and edit, but runs no commands. Install the package once:

```bash
sudo apt install bubblewrap      # Debian, Ubuntu
sudo dnf install bubblewrap      # Fedora
sudo pacman -S bubblewrap        # Arch
```

Ubuntu 24.04 and later let only programs with a profile make a sandbox. If Ichor says that bubblewrap cannot make one, turn on the profile that Ubuntu has for it:

```bash
sudo apt install apparmor-profiles
sudo ln -s /usr/share/apparmor/extra-profiles/bwrap-userns-restrict /etc/apparmor.d/bwrap
sudo apparmor_parser -r /etc/apparmor.d/bwrap
```

### Windows

There is no version for Windows itself yet, as the sandbox would have to be a different one. Ichor works in [WSL 2](https://learn.microsoft.com/windows/wsl/install), the Linux inside Windows. Open it, and follow the steps for Linux.

### Build it yourself

With [Blood](https://github.com/anomalyco/blood) 0.0.26, in the folder of the source code:

```bash
blood build --release ichor.main -o ichor
```

## Tell it where your model is

Start `ichor` in the folder of a project. The first time, it asks for two things: the address of your server, and the key for it.

```text
server  https://api.example.com/v1
key     •••••••••••••••••••••••• 51 characters
works   the server has 12 models
```

Paste the key and press Return. It is not shown, and Ichor tries it before it keeps it. Both go into `~/.config/ichor/.env`, which only you can read. The [sandbox](safety.md#what-is-stored) hides that file from the commands that the model runs.

To change them later:

```bash
ichor setup
```

You can also write the file yourself:

```text
ICHOR_ENDPOINT=https://api.example.com/v1
ICHOR_API_KEY=your-key
```

A server on your own computer, such as `http://localhost:11434/v1`, needs no key. Every other server has to use `https`.

### In scripts and on build machines

Where nobody can answer, set the two in the environment. They count before what is in the file:

```bash
export ICHOR_ENDPOINT="https://api.example.com/v1"
export ICHOR_API_KEY="..."
```

## Give it a task

Start Ichor in the folder of a project, and say what you want:

```bash
cd ~/code/shop
ichor
```

Then it lists the models of your server and asks which one to use. Choose with the arrow keys and Return, or type part of a name to narrow the list. The model has to support tool calling.

You can also pass the task along and leave out the conversation:

```bash
ichor "The test for prices fails. Find out why and fix it."
```

Try a small task first, in a project that you have committed. Then `/diff` shows you what changed, and `/undo` takes it back.

## If something goes wrong

| Message | What to do |
|---|---|
| `command not found: ichor` | Install it again. The script tells you what is missing from your `PATH` |
| `no server is set up` | Run `ichor setup` |
| `there is no key for ...` | Run `ichor setup`, and enter the key of this server |
| `has to begin with https://` | Use `https`, or a server on this computer |
| `the server said no (401)` | The key is wrong, or belongs to another server |
| `the server cannot be reached` | Check the address and your connection. The rest of the line says what happened |
| `start it in the folder of a project` | Ichor does not work in your home folder or in `/` |

Next: [everyday use](use.md), and [what Ichor protects you from](safety.md).
