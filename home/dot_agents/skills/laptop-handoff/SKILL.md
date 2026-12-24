---
name: laptop-handoff
description: Hand personal work from this Mac to an agent in the personal laptop's WSL, and pick it up there. Use when a task can't be done from the Mac, such as one that needs the laptop's sign-ins or checkouts or the dev at its keyboard, or when invoked on the laptop to continue a handoff.
---

# Laptop handoff

A **handoff** passes one piece of personal work from an agent on this Mac to an agent in the personal laptop's Ubuntu (WSL), and brings the results back. It is one file, `<repo>-<task>-<YYYY-MM-DD>.txt`, in the `from-mac` folder on the laptop's Windows Desktop. Supporting files, such as PDFs or images, sit in a folder of the same name beside it. The header's `Status` line says whose turn it is, and each side writes only on its own turn.

Run `uname`. `Darwin` is the Mac: follow **Send**. `Linux` is the laptop: follow **Pick up**.

`handoff.sh`, in this skill's folder, does every file operation, and its commands are the same on both machines. On the Mac it reaches the laptop over SSH, so an SSH failure goes to the `windows-lan-ssh` skill's connect step. `handoff.sh help` lists the commands.

Both sides start with `handoff.sh sweep`. It deletes resolved handoffs and their folders, and nothing else in `from-mac`. The dev gave a standing yes for these deletes on 2026-12-23.

## The file

```text
laptop-handoff
Status: ready-for-wsl
Mac thread: <the Mac thread's T3 title> (<its thread id>)
Laptop checkout: /home/thp728/repos/<repo>
T3 project: <the laptop T3 project to start the thread in>
Created: <YYYY-MM-DD>

## Goal
## Context
## Decisions made
## Needs from the dev on the laptop
## Rules
## Done when
## Attachments
```

Each status is set with `handoff.sh set <name> <status>`, which refuses any move out of this order:

| Status | Set by | Means |
|---|---|---|
| `ready-for-wsl` | Mac, in the file it sends | waiting for a laptop thread |
| `claimed-by-wsl` | laptop, on pickup | a laptop thread owns the work |
| `ready-for-mac` | laptop, as its last write | done there, RESULTS added |
| `blocked` | laptop, as its last write | stopped there, RESULTS says why; the next step is the dev's call |
| `resolved` | Mac | both sides finished; the next sweep deletes it |

Before its last status change, the laptop adds this at the end of the file:

```text
## RESULTS
Outcome: complete | blocked
Laptop thread: <title>
Commits: <repo> <branch> <sha> <pushed or unpushed>, one per line, or none
Links: <URLs made or changed, or none>
Open: <what's left, or nothing>
Questions for the Mac: <or none>
```

## Send (Mac)

1. **Check it's a handoff.** Hand off work this Mac can't do, even over SSH: work that needs the laptop's sign-ins (a batch of GitHub writes, npm, Vercel or another personal account), long work in its checkouts, or the dev at its keyboard. Small jobs this Mac can run over SSH stay with `windows-lan-ssh`.
2. **Source check.** The thread's project and every repo, file and attachment the handoff draws on are personal: under `~/repos/personal`, in Life OS, or given by the dev in this personal thread. Work content stays on this Mac. When the work comes from a work project, or needs the work vault or a work repo, stop and tell the dev, and hand off none of it, scrubbed or not.
3. **Push first.** If this Mac has unpushed commits in the repo, push them through `relay` with the dev's yes (the `personal-github` skill), so the laptop starts from them.
4. **Write the file** in the scratchpad or `$TMPDIR`, with `Status: ready-for-wsl`. The Mac thread's id is `currentThreadId` from `t3_thread_list`. This Mac can't list the laptop's T3 projects, so name the project for the checkout, such as `personal-site` for `/home/thp728/repos/personal-site`. The file meets the bar of a T3 brief: the laptop agent starts cold and can't see this thread, so the file holds the goal, the state of the work, the decisions made and the paths on the laptop. Needs names each thing the dev must do at the laptop, such as a sign-in, or says none. Rules says to read the checkout's `AGENTS.md` and `git status` first, and that pushes and other GitHub writes wait for the dev's yes in the laptop thread. Attachments names each supporting file and what it's for, or says none.
5. **Send it**: `handoff.sh send <file> [<attachment> ...]`. It checks the header, scans the file and attachments with this Mac's work rules (gitleaks with `~/.config/gitleaks/work.toml`), and copies them only when the scan is clean. A finding stops it with nothing copied: show the dev the finding and let them decide. Keep the file's wording as it is rather than rewording it to pass. Gitleaks reads text, so for images and PDFs the source check is the only guard. The dev's standing yes for copies to `from-mac` covers this one.
6. **Tell the dev** the handoff's name, the laptop T3 project to start a thread in, and to invoke `$laptop-handoff` in Codex or `/laptop-handoff` in Claude there, with no arguments.
7. **Wait.** Run `handoff.sh wait <name>` in the background, then end the turn. In Claude that's Bash with `run_in_background` and a 7200000 ms timeout, plus `t3_background_wait` on its task id in T3. It exits 0 at `ready-for-mac` or `blocked`, and 2 when it's still waiting after 110 minutes. On 2, start it again, up to six runs in all, about 12 hours. Then tell the dev it's still waiting on the laptop, and stop. A harness without background commands ends the turn and waits for the dev to say the laptop finished.
8. **Finish your side.** `handoff.sh show <name>` prints the file.
   - `ready-for-mac`: for each pushed commit, run `relay fetch` in the repo, then `git merge --ff-only laptop/<branch>`. Report the RESULTS to the dev: outcome, commits, links, what's open. Answer its questions, or bring them to the dev. Then run `handoff.sh set <name> resolved`.
   - `blocked`: report why and what's open, and ask the dev what's next. It stays blocked until they decide, then set it `resolved`. Work that remains goes in a new handoff, which names this one under Context.

## Pick up (laptop)

1. Run `handoff.sh list ready-for-wsl`. With one, name it and start. With several, show each one's name and created date, and ask which. With none, say so, and run `handoff.sh list` so stale handoffs show with their status and age.
2. **Claim it**: `handoff.sh set <name> claimed-by-wsl "<this thread's title>"`. It refuses a handoff another thread has already claimed.
3. `handoff.sh show <name>` prints the file, its path and its attachments' paths. If this thread's T3 project isn't the header's, say so in one line and carry on in the header's checkout.
4. Do the work as the file says, following its Rules and the checkout's `AGENTS.md`. Ask the dev for what Needs lists and for what the work can't go on without. Pushes and other GitHub writes wait for the dev's yes in this thread.
5. Add RESULTS at the end of the file, then make the last write: `handoff.sh set <name> ready-for-mac`, or `blocked` when the work can't go on. Done when `handoff.sh status <name>` prints the new status.
6. Tell the dev the outcome, and that the Mac thread named in the header picks it up on its own.
