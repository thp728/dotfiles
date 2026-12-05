---
name: improvements
description: The machine's log of gaps in agent instructions, `~/.agents/improvements.md`, and how to fix them. Use before logging a gap in an instruction file or skill, when applying, declining or deferring a logged entry, or when running the monthly backpass sweep.
---

# Improvements

Each machine keeps one log, `~/.agents/improvements.md`, of gaps in its agent instructions: the global `AGENTS.md`, skills, and repo instruction files. A gap is logged before it goes to the dev, and its edit waits for the dev's approval. The log stays on its machine and no repo tracks it, since entries quote that machine's sessions, work ones included.

If the log doesn't exist, create it with this header:

```markdown
# Improvements

This machine's log of gaps in its agent instructions. Load the `improvements` skill before adding,
changing or applying an entry: it holds where each fix belongs, the entry format and statuses.

## Log
```

## Logging a gap

1. Read the log. When the gap is already there, add a `Seen` line to its entry, newest last. A gap seen in several sessions is the strongest case for an edit.
2. Otherwise add a new entry at the bottom, in the format below.
3. Tell the dev the gap, where you saw it and the suggested edit, with a link to the entry.

Threads run in parallel, so edit only the entry you're working on.

## Applying an entry

Make the edit only once the dev approves it, in the source file its `Edit:` line names, then delete the entry. The fixed file is its record. A declined or deferred entry stays, with its status set.

## Where a fix belongs

| Scope | Destination | Source and apply |
|---|---|---|
| Every project, nearly every session | `~/.agents/AGENTS.md` | `home/dot_agents/AGENTS.md.tmpl` in the portable dotfiles repo, then `chezmoi apply ~/.agents/AGENTS.md` |
| One machine's own section of `AGENTS.md` | `~/.agents/AGENTS.work.md` | Its source in the work repo, then `czw apply ~/.agents/AGENTS.work.md` and `chezmoi apply ~/.agents/AGENTS.md` |
| A procedure only some sessions need | A skill in `~/.agents/skills/` | `chezmoi source-path <file>` prints its source in the portable repo, then `chezmoi apply <file>` |
| The t3-dev-loop skill, its references and project files | `~/.agents/skills/t3-dev-loop/` | Its "Refining this skill" section picks the file. The source is in the work repo, `~/repos/dotfiles-work/home/dot_agents/skills/t3-dev-loop/`, then `czw apply <file>` |
| One repo's conventions, commands and gotchas | That repo's `AGENTS.md`, or its git-ignored `AGENTS.override.md` when the tracked file needs a PR | The repo itself |

`czw` is the work repo's chezmoi, at `~/repos/dotfiles-work/.tools/czw`; the `dotfiles-work` skill covers it. Apply only the file you edited: a repo's `sync.sh` re-adds drifted files first, which copies the old live file back over a source edit.

## Entry format

```markdown
### <date>: <the gap in one line>

- Status: proposed
- Seen: <date>, <thread link or session>, <repo, work item or PR>, <what happened>
- Edit: <the source file's full path on this machine>, <section>
- Text: <the exact text to add, or the current text and its replacement>
```

- The title is what to change.
- `Edit:` is where. Name the file the fix is made in, such as a chezmoi source, rather than the file it generates.
- `Seen:` is why: one line per sighting, newest last.
- `Text:` is how.

Status is one of:

- `proposed`: logged, waiting for the dev.
- `declined <date>`: the dev said no. Add their reason, so the gap is raised again only when something new comes up.
- `deferred <date>`: the dev wants to revisit it later. Add what would bring it back.

## Monthly sweep with backpass

backpass mines local session transcripts for the same kinds of gaps and proposes edits backed by quotes from at least two sessions. It never writes until `apply`.

```sh
M="--analysis-agent codex --analysis-model gpt-6-astra --analysis-effort high \
   --synthesis-agent codex --synthesis-model gpt-6-astra --synthesis-effort high"
backpass --scope user --include-cursor-ide --jobs 2 ${=M}   # the global AGENTS.md and user skills
backpass apply --scope user --no-ui
cd <repo> && backpass --include-cursor-ide --jobs 2 ${=M}   # one repo's instruction file
backpass apply --no-ui
```

- Pin the models as above. backpass's built-in defaults name older models (`gpt-5.6-luna`, `gpt-5.6-sol`) that this Codex doesn't serve. The dev chose Astra at high for both passes.
- Keep `--jobs 2`. On 2026-11-05, four parallel jobs left one Codex session unable to start, and the run stopped before writing its proposal. Rerunning reuses cached analyses.
- A user-scope pass takes 30 to 60 minutes. Run it in the background with the longest time limit the harness allows, and wait on it rather than polling.
- `--include-cursor-ide` reaches Cursor's sessions, T3's Cursor threads included. Without it, backpass sees only Codex.
- Reject reasons must be one of `wrong-evidence`, `already-covered`, `too-narrow`, `too-broad` or `disagree`, for example `backpass apply --scope user --decisions "e1=accepted e2=rejected:already-covered"`. `--decisions` and `--no-ui` can't be combined.
- Its warning that `~/.codex/AGENTS.md` won't be updated is harmless: that file links to `~/.agents/AGENTS.md`.

Before accepting a proposal, check the log. A proposal that matches an entry closes it, so delete the entry once the edit lands. An open entry that backpass also found gains a `Seen` line naming the backpass run.
