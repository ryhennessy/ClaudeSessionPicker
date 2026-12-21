# ClaudeSessionPicker (`csess`)

Fuzzy-find any [Claude Code](https://claude.com/claude-code) session, from any folder, and resume it in the right directory with one keystroke.

Claude Code ties each session to the directory you started it in, so `claude --resume` only lists sessions for the *current* folder. If you keep a folder per topic, it's easy to lose track of which folder holds which conversation. `csess` reads every session on your machine, shows them in one [fzf](https://github.com/junegunn/fzf) list, and on Enter does `cd <session folder> && claude --resume <id>` for you.

```
 4d ago  ~/Chats/BorgCleanUp      Borg and Syncthing backup strategy   · Use short weekday name place...
 4d ago  ~/Progs/borgBackup       Borgmatic migration and offsite ...  · I don't think there is a reason...
 5d ago  ~/Chats/glaceDashboard   Glances dashboard Uptime Kuma ...    · This is all great. Lets hold off...
```

Each row shows: age, folder, session name (bold green), and the start of your last prompt (dim). fzf searches all of that text. A preview pane shows the folder, git branch, last-updated time, session ID, and your first and last prompts.

## Features

- **`csess`**: pick a session, jump to its folder, resume it.
- **`csess -q TEXT`**: open the picker with `TEXT` already typed in the search box.
- **`csess --delete`**: mark sessions with `Tab`, review them, type `yes`, and they are moved to the trash (recoverable). It never uses `rm`.
- **`csess --print`**: print `<folder><TAB><session id>` for the pick instead of launching.
- **Ctrl-G binding** (zsh): runs `csess` from your prompt.
- Uses the name you set with `/rename` (or `claude -n NAME`), falling back to Claude's auto-generated title, then your first prompt.
- Flags sessions whose folder no longer exists instead of failing.

## Requirements

| Tool | Needed for | Notes |
|---|---|---|
| `python3` | the script | standard library only |
| `fzf` | the picker | 0.48+ if you want `fzf --zsh` shell integration |
| `claude` | resuming | Claude Code CLI, on your `PATH` |
| `trash-put` | `csess --delete` only | package `trash-cli` |

## Installing fzf

| System | Command |
|---|---|
| Fedora / RHEL | `sudo dnf install fzf` |
| Debian / Ubuntu | `sudo apt install fzf` (older releases ship an old version; use the git install below if `fzf --zsh` fails) |
| Arch | `sudo pacman -S fzf` |
| macOS (Homebrew) | `brew install fzf` |
| Any (from source) | `git clone --depth 1 https://github.com/junegunn/fzf.git ~/.fzf && ~/.fzf/install` |

Check it with `fzf --version`.

### Shell integration (Ctrl-T, Ctrl-R, Alt-C)

fzf can add three key bindings to your shell. For zsh (fzf 0.48+), add this to `~/.zshrc`:

```zsh
source <(fzf --zsh)
```

| Key | What it does |
|---|---|
| `Ctrl-T` | Fuzzy-find files and directories, and **paste** the selection on the command line (`Tab` selects several). |
| `Ctrl-R` | Fuzzy-search your shell history. |
| `Alt-C` | Fuzzy-find a directory and `cd` into it immediately. |

For bash use `eval "$(fzf --bash)"`; for fish use `fzf --fish | source`.

An optional preview for `Ctrl-T` (needs [`bat`](https://github.com/sharkdp/bat)) is in [`shell/fzf.zsh`](shell/fzf.zsh):

```zsh
export FZF_CTRL_T_OPTS="--preview \"bat --color=always {}\""
```

## Installing trash-cli (for `csess --delete`)

`csess --delete` moves sessions to your desktop trash with `trash-put` instead of permanently deleting them. This is the only feature that needs it; the resume picker works without it.

| System | Command |
|---|---|
| Fedora / RHEL | `sudo dnf install trash-cli` |
| Debian / Ubuntu | `sudo apt install trash-cli` |
| Arch | `sudo pacman -S trash-cli` |
| macOS (Homebrew) | `brew install trash-cli` |
| Any (with pipx) | `pipx install trash-cli` |

Check it with `trash-put --version`. It also provides the commands for undoing a delete:

| Command | What it does |
|---|---|
| `trash-list` | List trashed files with their original paths and deletion times. |
| `trash-restore` | Pick a trashed file and put it back where it came from. |
| `trash-empty` | Permanently empty the trash. |

## Installing csess

```sh
git clone git@github.com:ryhennessy/ClaudeSessionPicker.git
cd ClaudeSessionPicker
./install.sh          # copies csess to ~/.local/bin and checks dependencies
```

Or by hand: copy `csess` anywhere on your `PATH` and `chmod +x` it. Make sure `~/.local/bin` is on your `PATH`.

Then try it:

```sh
csess
```

### The Ctrl-G key binding (zsh)

Add this to `~/.zshrc`, **after** the `source <(fzf --zsh)` line:

```zsh
source /path/to/ClaudeSessionPicker/shell/csess.zsh
```

or paste the contents of [`shell/csess.zsh`](shell/csess.zsh) directly:

```zsh
claude-session-widget() {
  BUFFER="csess"
  zle accept-line
}
zle -N claude-session-widget
bindkey '^G' claude-session-widget
```

Open a new terminal (or `source ~/.zshrc`) and press **Ctrl-G**.

Notes on the key choice:

- `Ctrl-G` is zsh's default "cancel" key and is not used by fzf's integration. Change `'^G'` to taste (`'^[s'` is Alt-S, `'^O'` is Ctrl-O).
- Avoid `Ctrl-S`: terminals treat it as "freeze output".
- The widget replaces whatever you had typed on the command line.
- The binding only launches the normal resume picker. Run `csess --delete` by name, or bind it to a second key the same way.

## Using it

**Resume picker** (`csess` / Ctrl-G): type to filter, arrows to move, Enter to resume, Esc to cancel.

**Delete picker** (`csess --delete`): header reads `DELETE MODE`.

1. Arrow to a session and press `Tab` to mark it (a `✗` appears). Mark as many as you like.
2. Press Enter. The marked sessions are listed.
3. Type `yes` to confirm. Anything else cancels and nothing is deleted.
4. Each session file (and its sibling subagent folder, if any) is moved to the trash with `trash-put`. Undo with `trash-restore`.

Don't delete the session you are currently inside.

### Keeping sessions easy to find: `/rename`

Claude auto-generates a title for each session, and two sessions can end up with near-identical titles. Inside a session, run:

```
/rename tmux-sidebar-tweaks
```

or start one with `claude -n tmux-sidebar-tweaks`. `csess` shows that name instead of the generated title.

## How it works

Claude Code stores every session as a JSONL transcript at:

```
~/.claude/projects/<encoded-folder-path>/<session-id>.jsonl
```

`csess` scans those files and pulls out:

| Field | Source record |
|---|---|
| Folder | the `cwd` / `workingDirectory` value (the folder name itself is a lossy encoding of the path) |
| Name | the last `agent-name` record (set by `/rename`) |
| Title | the last `ai-title` record |
| Last prompt | the last `last-prompt` record |
| First prompt / count | `user` records (slash-command and system noise skipped) |
| Updated | the file's modification time |

It prints one tab-separated line per session (`id`, `cwd`, `path`, display text), feeds that to fzf with only the display text visible, and, after a pick, runs `os.chdir(cwd)` followed by `exec claude --resume <id>`. Because the `cd` happens inside the process that then becomes `claude`, your own shell's directory is not changed.

These file formats are undocumented internals of Claude Code and may change between versions. If a field stops showing up, the record names in `csess` are the first place to look. Scanning ~25 sessions takes well under 0.1 seconds.

### Housekeeping

Claude Code removes old session transcripts on its own after a retention period (`cleanupPeriodDays` in `~/.claude/settings.json`; check `/config` or the docs for the current default). `csess --delete` is for clearing things out sooner.

## Troubleshooting

- **`csess: command not found`**: `~/.local/bin` isn't on your `PATH`.
- **Ctrl-G does nothing**: the `source` line must come after fzf's own integration; open a new terminal. Some terminals or tmux configs claim `Ctrl-G`: pick another key.
- **`fzf --zsh` errors**: your fzf is older than 0.48; upgrade or use the git install.
- **A renamed session still shows its old title**: confirm with `grep -h agent-name ~/.claude/projects/*/<id>.jsonl`, then open an issue.
- **`Tab` doesn't mark anything**: you're in the resume picker; use `csess --delete`.
- **`cat` prints strange output in tests**: if you alias `cat` to `bat`, use `command cat`.

## Files

```
LICENSE            GPL-3.0
csess              the script (Python 3, standard library only)
install.sh         copies csess to ~/.local/bin and checks dependencies
shell/csess.zsh    Ctrl-G widget
shell/fzf.zsh      optional fzf shell integration + Ctrl-T preview
```

## License

GPL-3.0. See [`LICENSE`](LICENSE).
