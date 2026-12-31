# Desktop

## Overview

This repo contains a bunch of dotfiles & settings:

* I use them on a daily basis
* They are set up with Ansible, one file per tool (or group of tools) in `tools/`
* Each tool file covers both macOS (Homebrew) and Arch Linux (pacman/AUR), where applicable
* Config files are symlinked from `home/`, so edits can be committed straight away

Work-specific setup lives in the separate [work-desktop](https://github.com/ejwmoreau/work-desktop) repo, which reuses this repo's `lib/` and is cloned next to it.

## Installation

On a fresh macOS or Arch Linux machine, clone this repo (and optionally `work-desktop` next to it), then run:

```bash
./bin/bootstrap.sh
```

This installs Homebrew (macOS), Ansible and the AUR collection, then runs `make install` here and in `work-desktop`.

## Usage

| Command | What it does |
|---|---|
| `make` | Apply everything |
| `make tool=flameshot` | Apply a single tool (comma-separate for several, e.g. `tool=git,ssh`) |
| `make check` | Dry run, showing what would change |
| `make update` | Apply, and also pull updates for git-cloned plugins (e.g. vim packages) |
| `make drift` | List installed packages that no tool declares, and declared packages that aren't installed |

## Adding A Tool

Create `tools/<name>.yaml`, then add it to `site.yaml` with a tag of the same name.

See `lib/tool.yaml` for all the supported vars (`brew`, `aur`, per-OS `links`, `notes`, etc.). Anything bespoke goes in the same file, after the import.

## Parallel Task Workspaces

`task-start` opens a side-by-side Kitty tab for a Jira task: Rovo on the left and a shell in an isolated Git worktree on the right. Use `task` for the full command guide.

```bash
task-start PROJ-123 --repo ~/atlassian/example/main
task-resume PROJ-123
task-finish PROJ-123
```

Repository tasks use canonical bases and worktrees under `~/atlassian/<repo>/`; no-repo tasks use `~/atlassian/no-repo/`. `task-resume` and `task-finish` can adopt matching Jira-key directories created outside this workflow. A Jira key can be active in multiple repositories; resume/finish prompts when it is ambiguous. State and Rovo session IDs live under `${XDG_STATE_HOME:-~/.local/state}/task-workspaces` (keep this outside Git).

Requires `git`, `jq`, Kitty, Rovo, and optionally `fzf`.

## Implicit Contributors

* Created most of the dotfile + config content
  * [Scott Greenup](https://github.com/scottgreenup/desktop)
* Helped with Ansible setup
  * [Oliver Dolbeau](https://odolbeau.fr/blog/how-to-install-your-laptop-with-ansible.html)
  * [Alexandre Carlton](https://github.com/AlexandreCarlton/ansible-archlinux)
