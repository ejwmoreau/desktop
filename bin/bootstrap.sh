#!/usr/bin/env bash

# Set up a fresh macOS or Arch Linux machine: install Ansible and its
# collections, then run this repo's playbook (and work-desktop's, if cloned).

set -euo pipefail

cd "$(dirname "$0")/.."

case "$(uname -s)" in
  Darwin)
    if ! command -v brew >/dev/null; then
      /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
      eval "$(/opt/homebrew/bin/brew shellenv)"
    fi
    brew install ansible
    ;;
  Linux)
    sudo pacman -Syu --needed --noconfirm ansible git base-devel
    ;;
  *)
    echo "Unsupported OS: $(uname -s)" >&2
    exit 1
    ;;
esac

ansible-galaxy collection install -r requirements.yml

make install

if [ -f ../work-desktop/work.yaml ]; then
  make -C ../work-desktop install
fi
