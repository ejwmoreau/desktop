# Desktop

## Overview

This repo contains a bunch of dotfiles & settings:

* I use them on a daily basis
* They are organised into a number of Ansible roles for easy setup
* They contain variants for both MacOS & Linux

Some of the contents include:

* Package Managers (pacman, homebrew)
* Desktop Environments (i3, amethyst)
* Applications (kitty, intellij)
* Input / Output Devices (sound, bluetooth)
* Scripts (bin)

## Installation

1. Install Ansible: `./bin/setup.sh`
2. Install Ansible modules: `make setup`
3. Install everything else: `make`

## How To Add Content From Other Repos

Add an Ansible role or tasks to include:
* Cloning the repo
* Linking the repo contents in the relevant destination

## Parallel Task Workspaces

`task-start` opens a side-by-side Kitty tab for a Jira task: Rovo on the left and a shell in an isolated Git worktree on the right. Use `task` for the full command guide.

```bash
task-start PROJ-123 --repo ~/atlassian/example/main
task-resume PROJ-123
task-finish PROJ-123
```

Repository tasks use canonical bases and worktrees under `~/atlassian/<repo>/`; no-repo tasks use `~/atlassian/no-repo/`. `task-resume` and `task-finish` can adopt matching Jira-key directories created outside this workflow. A Jira key can be active in multiple repositories; resume/finish prompts when it is ambiguous. State and Rovo session IDs live under `${XDG_STATE_HOME:-~/.local/state}/task-workspaces` (keep this outside Git).

Requires `git`, `jq`, Kitty, Rovo, `keychain`, and optionally `fzf`. Run `kc` to initialize the shared SSH agent.

## Implicit Contributors

* Created most of the dotfile + config content
  * [Scott Greenup](https://github.com/scottgreenup/desktop)
* Helped with Ansible setup
  * [Oliver Dolbeau](https://odolbeau.fr/blog/how-to-install-your-laptop-with-ansible.html)
  * [Alexandre Carlton](https://github.com/AlexandreCarlton/ansible-archlinux)
