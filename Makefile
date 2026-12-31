.PHONY: install check update drift

# Run a single tool with e.g. `make tool=flameshot` (comma-separate for several)
TAGS := $(if $(tool),--tags $(tool))

# pacman needs sudo, but Homebrew refuses to run as root, so only ask on Linux
BECOME := $(if $(filter Linux,$(shell uname -s)),--ask-become-pass)

PLAYBOOK := ansible-playbook --diff $(BECOME)

WORK_DIR ?= ../work-desktop
WORK_PLAYBOOK := $(wildcard $(WORK_DIR)/work.yaml)

install:
	$(PLAYBOOK) site.yaml $(TAGS)

check:
	$(PLAYBOOK) site.yaml $(TAGS) --check

# Also pull updates for git-cloned plugins (e.g. vim packages)
update:
	$(PLAYBOOK) site.yaml $(TAGS) -e update_git_repos=true

# Compare installed packages with what this repo (and work-desktop, if cloned) declares
drift:
	ansible-playbook site.yaml $(WORK_PLAYBOOK) drift.yaml --tags drift
