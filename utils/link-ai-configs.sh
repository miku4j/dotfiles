#!/usr/bin/env bash
set -euo pipefail

repo_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
config_home="${XDG_CONFIG_HOME:-$HOME/.config}"
backup_dir=

link_config() {
  local source="$repo_dir/ai/$1" target="$2"
  if [[ ! -e "$source" ]]; then
    printf 'Missing source: %s\n' "$source" >&2
    return 1
  fi
  mkdir -p -- "$(dirname -- "$target")"
  if [[ -e "$target" && ! -L "$target" ]]; then
    if [[ -z "$backup_dir" ]]; then
      backup_dir="$(mktemp -d "$HOME/.ai-config-backup.XXXXXX")"
    fi
    local backup="$backup_dir/$1"
    mkdir -p -- "$(dirname -- "$backup")"
    mv -- "$target" "$backup"
    printf 'Backed up %s to %s\n' "$target" "$backup"
  fi
  ln -sfnT -- "$source" "$target"
}

link_config opencode "$config_home/opencode"
for file in config.toml AGENTS.md; do
  link_config "codex/$file" "$HOME/.codex/$file"
done
for file in settings.json models.json AGENTS.md extensions; do
  link_config "pi/$file" "$HOME/.pi/agent/$file"
done
link_config skills/repo-orchestrator "$HOME/.agents/skills/repo-orchestrator"
link_config skills/git-commit "$HOME/.agents/skills/git-commit"
link_config skills/work-review-loop "$HOME/.agents/skills/work-review-loop"
