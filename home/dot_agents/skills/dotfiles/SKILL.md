---
name: dotfiles
description: Sync this machine's portable config with its configured chezmoi repo. Use after editing a file it manages (shell, git, starship, Ghostty, fzf, mise, uv, atuin, ~/.agents/AGENTS.md), before applying it, or when adding config that isn't work-only.
---

# Portable dotfiles

The portable checkout is `~/repos/personal/dotfiles` on the work Mac and `~/repos/dotfiles` on the personal laptop. It is a chezmoi source, rooted at `home/`, published on GitHub as `thp728/dotfiles`. A machine without GitHub access pushes it through `relay`, and the personal laptop's copies pull from its relay mirror. It holds config for every machine: this Mac, and Ubuntu under WSL plus a small Windows layer on the personal machine. `chezmoi managed` lists every file it tracks. On a work machine, the `dotfiles-work` skill covers the second source that sits on top.

## Sync

Agents and apps edit the live files in `$HOME`, so the repo drifts behind them. Sync with:

```sh
dotfiles_repo="$(dirname "$(chezmoi source-path)")"
"$dotfiles_repo/.tools/sync.sh"               # re-add, then apply
"$dotfiles_repo/.tools/sync.sh" --re-add-only # after editing a managed file
```

Templates are the exception: `chezmoi re-add` skips them, and `sync.sh` names them when they drift. `chezmoi managed --include templates` lists them. Make the edit in the source under `home/` instead, then `chezmoi apply`. `~/.agents/AGENTS.md` is one, and so are `.zprofile` and `.gitconfig`.

T3's recurring scheduled tasks live only in T3's database, and `~/.config/t3-schedules/` is their source, one file per task. The portable ones are templates that render only on a machine with the vault paths their prompt needs, and work-only ones come from the work repo. Each file's `runs-on` line records the provider, model, effort and permission mode, which `schedule_task` can't set, since a task takes them from the thread that creates it: create or recreate a task from a thread running on those. After creating or changing a task, run `t3-schedules check`. For a new task, `t3-schedules export '<title>'` prints its file. For a changed one, edit its source, apply, and call `schedule_task` with the arguments the check prints. A retitled task shows up twice, its old title as having no file and its new one as missing in T3. Update the old task by `scheduledTaskId` with the new `title` and `prompt`, leaving out `bindToCurrentThread` so it keeps its thread.

Colors live in `home/.chezmoidata/t3.toml`. Change them there, run `chezmoi apply`, then `python3 themes/editor-colors.py` for the editors. Cursor and VS Code share the keys in `home/.chezmoidata/editor.jsonc`. Change a shared key there, since a change made in an editor's settings reverts on the next apply.

Commit source edits before `chezmoi add`, since its auto-commit takes every pending change. After `npx skills add`, run `chezmoi add ~/.agents/.skill-lock.json`. The repo keeps only the lock; `run_onchange_after_30-skills.sh` reinstalls any missing skill from it on apply.

Without a terminal, as over SSH, `chezmoi apply` waits forever on its overwrite prompt for a file changed outside chezmoi. Run `chezmoi status` first, deal with each `MM` file, then apply with `--force`. After a pull that changes `home/.chezmoi.toml.tmpl`, chezmoi warns to run `chezmoi init`. Over SSH, run `chezmoi init --no-tty --promptDefaults`, adding `--promptString <key>=<value>` for each new question, and compare the regenerated `chezmoi.toml` with a copy taken first.

Done when the script prints `in sync`. `cz apply`, `cz diff`, `cz status` and `cz verify` run the same command against this repo and then the work repo, where one exists.

## Which repo a file belongs in

Anything that names the employer, its hosts, projects, accounts, work identity or work-only tools goes in the work repo. Everything else goes here. When a file mixes both, keep the portable part here and move the work lines into a local file that the work repo owns and the portable file reads: `~/.config/zsh/local/*.zsh`, `~/.config/git/local.gitconfig`, `~/.config/mise/conf.d/work.toml`, `~/.agents/AGENTS.work.md`.

A tool that writes to `~/.gitconfig`, such as `gh auth setup-git`, puts machine settings in a generated file. Move its lines into `~/.config/git/local.gitconfig`, which `~/.gitconfig` includes last.

A gitleaks pre-commit hook blocks secrets with `.gitleaks.toml`, or with `~/.config/gitleaks/work.toml` on a machine that has one, which adds that machine's own strings. When it blocks a commit, move the line to the work repo and commit again. Hooks don't travel in bundles, so run `.tools/install-hooks.sh` after every clone. `.tools/check.sh` runs the scans plus chezmoi's health checks.

If chezmoi doctor's hardlink test fails with `invalid cross-device link`, rerun the check with TMPDIR set to an existing directory on the source repo's filesystem, such as `$HOME/.cache` in Ubuntu.

## Machine data

Each machine answers `home/.chezmoi.toml.tmpl` once, at `chezmoi init`: `work`, the git name and email, and the notes vault, profile and index paths. The answers live in `~/.config/chezmoi/chezmoi.toml`, outside the repo, so a machine-specific value stays out of history. Templates branch on `.work` and `.chezmoi.os`.

## Leaving this machine

Ask the dev before pushing the repo anywhere or copying it, or a bundle of it, off this machine. Backups run on demand only: `.tools/backup.sh`, with `DOTFILES_BACKUP_DIR` set.

`relay` (`relay help`) pushes a repo to GitHub through its mirror on the personal laptop, and only a machine with `laptopHost` gets it. The pre-push hook that `relay init` installs rejects commits whose author or committer email matches a `relay.blockedEmail` pattern in git config, then runs gitleaks with the same rules as the pre-commit hook. A repo that names the employer by design, such as the notes vault, sets `git config relay.workRules false` to scan with the portable rules alone. A work machine keeps its pattern in `~/.config/git/local.gitconfig`, and there the hook refuses every push until one is set. The mirror's pre-receive hook scans again with `.gitleaks.toml` before it forwards to GitHub.
