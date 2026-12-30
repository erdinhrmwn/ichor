# Ichor

```bash
blood check && blood lint && blood test   # all three are clean: keep them so
blood test -k "secrets"                   # only tests with this in their name
blood build ichor.main -o ichor           # ./ichor is ignored by Git
```

- Blood 0.0.26, pinned in `workspace.blood`. The language: `blood guide`, its standard library: `blood guide std`.
- Tests need no key, server or network. Running `ichor` itself needs a server and a key, from
  `ichor setup` or from `ICHOR_ENDPOINT` and `ICHOR_API_KEY`. `./ichor --help` needs neither.
- The version stands in `package.blood` and `main.blood`, and `tools/` compares them when it packs a release. It publishes
  nothing.
- Ichor is native Blood. For anything new, take the first of these that can do it:
  1. `std`: search with `blood map --sig 'std.*WORD*'` and `blood guide std`.
  2. A package of Blood: `blood pkg search WORD`, `blood guide packages`. In use are `ansi`, `diff`, `fuzzy`,
     `git`, `html`, `http` with `http.tls`, `image`, `jsonrpc`, `regex`, `semver`, `syntax`, `tar`, `walk`, `yaml` and `zip`.
  3. Blood that you write here.
  4. Another program, and only with a comment that says why 1 to 3 cannot. These are left: the shell and the
     sandbox of the system for commands, `git worktree add` (the `git` package only reads), and the program of
     the system that has the clipboard.
- What differs on Windows belongs into `system.blood`. Paths have forward slashes everywhere else.
- What each file in `src/` is for stands in a table in `README.md`.
- `exam/` is a package of its own: tasks for agents, and what runs them. `./exam check` in there takes no tokens.
  Never start `./exam run` without being asked: it takes tokens that somebody pays for.
- `tools/` and `site/` are packages of their own, in Blood like the rest. Only what runs before Blood is there is
  written in shell: the installers, and `tools/ci_blood.sh`.

## How it is set out

- All files share the one namespace `ichor`: no imports between them, and `priv` names are seen in every file,
  tests too. A new top-level name must not clash with one elsewhere.
- `main` picks the layers, `talk` in `conversation.blood` loops over tasks, `Session.step` asks the model once and
  does its tool calls. A `Session` shares nothing with others.
- The outside is behind services: `Model`, `Person`, `Stop`, `Web` (requests), `Outer` (servers for tools, and pages), `Helpers` (other agents), `Jobs` (commands in the
  background), `Keys` (whether a key was pressed), and those of `std.sys`. Functions name what they use in `needs { … }` and how they fail in `fails { … }`.
- A new tool: the enum, `ALL_TOOLS` and each `match` in `tool.blood`, `Session.use_tool`, `short_name` in
  `terminal.blood`.
- A new slash command: the enum, `COMMANDS` and each `match` in `command.blood`, `do_command` in
  `conversation.blood`, the table in `docs/use.md`.

## What has to stay true

- Every path from the model goes through `place`, or `place_to_change` before a write (`guard.blood`).
- Changes and commands ask `Person.allow` first. A yes to a command is none to the same one with less
  around it: see `Fence` in `sandbox.blood`.
- An existing file is changed only after it was read in this session (`known`). `make_change` fails when it is no
  longer as it was when the change was planned.
- While a task runs, only `Voice` writes to the screen: it draws the moving line and what the person writes below
  the text, and takes both away first. No question is asked while they are in the middle of a line (`let_finish`).
- Every tool call gets an answer, also after a stop, or servers refuse the conversation from then on.
- Text from a model, file, command or server passes `visible` before it is on the screen.
- The key goes only into the header of a request to its server, and is in no `ModelError`. Commands get
  `clean_environment()`. `forget_key` takes it out of the environment of Ichor itself, so another Ichor that is
  started is told it on its input.
- Keys are read only after `Stop.is_key_coming()`. When that says no, everything returns, so that the terminal is
  put back: the program must not end while it is raw.
- In an editor (`ichor acp`) only messages of the protocol go to the output, all by `Post.write` or `Client.write`.
  What is no clear yes there is a no (`verdict_in`).
- A page is fetched only from a server that got a yes. One that leads elsewhere is not followed.
- Requests go through `Web` (`web.blood`), one at a time, and nothing else opens a connection. `curl.blood` does
  the talking, in steps that never wait longer than `GLANCE`. While they wait,
  `Stop` is looked at every tenth of a second. Only looking up the address of a server blocks, once for each. No task of its own is started for them: that is not allowed where
  the terminal is held.
- Nobody has audited the TLS of Blood yet. `docs/safety.md` says so, and has to until somebody has.
- `ichor update` replaces the program only after the checksum was right and the new one has started.
- Files are written with `std.sys.write_text`, or with `write_beside` at each step of a task. Both leave the old one or the new one. What several Ichors write
  is read again inside `alone_with` (`kept.blood`) just before.
- An answer counts only when it is whole: `reply_in_stream` fails with `.Lost` otherwise, and it is asked for again.
- Fields added to `Record` need a default, as `tasks` has, or sessions kept earlier are left out without a word.

## Habits

- Plain, short English in names, comments and messages: `is_`/`has_` for booleans, `why` for reasons, `MOST_`
  and `LONGEST_` for limits. No line over 110 characters.
- Each file begins with a `///` that says what it is for. `//` inside functions says why, not what.
- `priv` unless it is part of what a type offers. Limits are named constants at the top, with a `///`.
- Tool failures are `ToolError { why }`: the model reads the words, so they say what to do next.
- Early `return` and `fail` over nesting. `?? ()` only where a failure may be ignored.
- What a person sees is kept true in three places: `docs/`, `HELP` in `main.blood`, `KEYS` in `command.blood`. The
  pages in `docs/` are also the website: `site/` builds it.

## Tests

- In `src/<file>_tests.blood`, named as a sentence about behaviour: `test "a link does not lead out of the project"`.
- `broken_tests.blood` makes up broken and harmful input. What reads something new from outside gets a test there.
  Before a release, let it go on for longer: `blood test src/broken_tests.blood --release --engine native --seeds 2000`.
- `network_tests.blood` has a server that breaks off its answers, and `files_tests.blood` a disk that fails.
- No real disk, clock or process otherwise: `provide { std.sys.MemFs, std.sys.Process.Test, … }`. `session_tests.blood` has
  `Model.Script` (answers in order), `Person.Willing`, `Stop.Never`, `Outer.Script`, `Helpers.Script` and `Jobs.Script`; `Person.Absent` says no to all.
