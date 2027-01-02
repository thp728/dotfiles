---
name: t3-threads
description: How the user's work is split across T3 Code threads, covering coordinator and worker threads, thread groups, subagents and delegates, decision rounds, settling, messages between threads, scheduled tasks, and work that spans both vaults, and which browser to use. Use when T3's thread tools are present, before launching, messaging, grouping or settling a thread, delegating, scheduling a task, or doing browser work.
---

# T3 threads

This is how the user runs work across T3 Code threads. Where a thread's own brief differs, the brief wins.

## Coordinators and workers

- A **coordinator** thread owns an effort that spans several threads: its plan or roadmap, its task list, and every push. Each **worker** thread owns one piece of it, such as a folder, a review or a workstream. A worker commits only its own paths and never pushes.
- A worker finishes by sending its coordinator a `t3_thread_send` message with the commit SHAs, what changed, and what's still open. The coordinator asks the user before every push.
- **Coordinator replies point, they don't restate.** An action that belongs to one thread, such as answering its questions, opening its URL, running its command or approving its write, stays in that thread. The coordinator never copies a worker's questions, recommendations, links or commands into its own reply. It gives the thread's link, one line on where it stands, and what it waits on. The coordinator's own questions cover only what it owns: the plan, its task list, pushes and cross-thread calls.
- **Status replies are a markdown table, never an HTML visual**, because thread links don't open from inside an `html_render` frame (checked 2027-01-01), even though Cite can quote its text. Work status follows the work vault's `03-areas/daily-notes/status-updates.md`. Before writing it, in this turn: run `t3_thread_list` with `allProjects: true` and `settled: false`, sweep its groups (see Groups), and add every thread in scope that's new since the last update, ad hoc ones included, leaving out subagent threads and the other side's projects; then read each listed thread's latest messages with `t3_thread_read` and its Todoist task. Base each row on those reads, not on earlier reports or completion notices. Personal status uses the same layout:
  1. A one-line bottom line: how many items need the user, and the first.
  2. One table, `| # | Item | Waits on | Now | Done when |`. Item is the thread's link, or plain text with no thread yet. Waits on is one badge. Now and Done when are short labels, such as `Decision round`, `Build in progress`, `Ready for review`, `Committed`, `Pushed` or `Task closed`, and `—` when nothing has started. Rows are sorted by badge in the order below, oldest first within each.
  3. `> **Waiting on you:** <the next action>`, or `> Nothing is waiting on you.`
  4. Caveats, such as a thread that couldn't be read, on one `<sub>…</sub>` line.

  Badges in T3 are written as character references, since a raw icon character renders empty: `<code>&#xEAA2; YOU</code>`, then `<code>&#xEA70; REVIEWER</code>` or `<code>&#xEBA2; CI</code>` where a PR waits on one, then `<code>&#xEC20; AGENT</code>` (running, nothing needed), then `<code>&#xEBB5; NOT STARTED</code>`. A single worker's update can be just its row as one line.
- The user's yes for a write counts only in the thread that makes the write. When the user approves a worker's write in the coordinator, the coordinator asks them to say it in the worker's thread, with its link, instead of passing the yes along.
- **Cross-thread sync**: when your change reaches a folder or file that another thread owns, message that thread after your commit, even if it's settled. List the commits, files, moves and new rules. Name any uncommitted files it must leave unstaged, and ask it to update its part. If no thread owns the affected part, say so in your final report. A thread bound to a scheduled routine rereads its files on every run, so don't message it for information only: name the change in your own final report instead. Message it only when it must act, and expect the reply in that routine's thread.
- Act on other threads only as far as the work needs: settle, archive, rename or message one only when the work calls for it. A coordinator stays unsettled until the user says otherwise.
- **Settling** (`t3_thread_organize`, action `settle`) marks a thread as finished and takes it off the active list. Its history stays, and a new message reopens it. Settle a thread once its work is done and reported, and only if you own it or were asked to. Before you suggest settling a thread, or settle it, reread its whole transcript once for missing pieces: questions left unanswered, writes or follow-ups you promised, deferred items, and pushes or approvals still pending. Do what's yours, and list what's the user's. As part of settling, stop the servers the thread used, whether it, its T3 terminal or a project script started them: list listening processes with `lsof -iTCP -sTCP:LISTEN -P -n`, and keep those whose working directory (`lsof -a -p <pid> -d cwd`) is the thread's checkout. Root-checkout threads share that directory with the rest of their project, so stop a server, by its PID and its parent `pnpm` or script process, only when no other unsettled thread in the project is active. Otherwise name it in the settle report and ask.
- **Finishing a session.** Before a thread reports its work done, it checks each of these and reports what it found:
  - whether Life OS needs an update from the work, such as an owner note, a decision or a capture, proposed for the user's yes;
  - whether the project's Todoist tasks match what happened: done ones closed, the next step dated, nothing stale or duplicated;
  - whether the project's next session is planned, as a dated next-step task or a calendar block;
  - every repo it touched, for uncommitted changes and unpushed commits;
  - anything that still names a closed issue or a finished task as a blocker or next step;
  - when it moved a rule into a shared file, such as a global instruction or a skill, whether the copy it replaced still exists, such as a project memory. Delete that copy.
- A new top-level thread is for substantial work the user asked to start. Its brief must stand on its own: the goal, the files it owns, decisions already made, the rules it follows, and who it reports to.

## Groups

The sidebar has two standing thread groups, one per side, and agents keep them sorted. Pass a group's id, name and icon exactly as below, since a thread given a different name or icon gets its own copy of the group.

| Group | id | icon |
| --- | --- | --- |
| Work | `eb4cb897-fe14-4a33-994e-77b9a7823026` | lucide `briefcase`, orange |
| Personal | `1aa49e9d-906b-4f18-a5df-754a22299a29` | lucide `house`, blue |

- A thread's **side** follows its project's root: under `~/repos/personal` is Personal, and any other root, such as the work vault or another `~/repos` folder, is Work. A "No project" thread goes by its content. When that's unclear, leave it loose and ask the user.
- A thread that another thread launches joins its launcher's group by itself. Subagents and delegated tasks never join. An ungrouped launcher gets a new group named after itself instead, so before you launch, join your side's group if you have none.
- **The Inbox** stays out of the side groups. Its first launch puts it and the new thread in a group named after it, and every thread it routes joins that group, both sides together. This is a trial from 2026-12-25, and the user revisits it if the mix gets in the way.
- **Sweep** in each status report and on each Inbox turn, from `t3_thread_list` with `allProjects: true` and `settled: false`. Put each loose thread (one with no group) in its side's group. A group named after one of its own threads, other than the Inbox's, came from an ungrouped launch: move its threads into their side's groups, ungrouping each first. Leave every other group as it is, since the user made it. The sweep is done when every unsettled thread is in a group or held behind a question to the user.

## Subagents and delegates

- Hand read-only fact-finding across several files to a subagent, so this thread keeps the conclusion without the file dumps.
- Web research and independent audits go to a Codex delegate: `delegate_task` with provider `codex`, model `gpt-6.1-sol`, `reasoningEffort: "high"` and `runtimeMode: "auto"`. Always pass `auto`: Codex fails to start in full access. In `auto`, Codex can't read the macOS Keychain or open SSH, so it can't call the Life OS Todoist or Calendar tools. When a review needs live service data, read it yourself first and paste the output into the brief.
- **Fanout** means two or more subagents or delegates running at once. Explain the tradeoff and wait for the user's yes, unless a skill they invoked calls for it. A single background subagent while you keep working doesn't count as fanout.

## Models

- Work projects (the work vault and the work repos) default to Cursor, model `claude-opus-5-5`, effort high.
- Personal projects and "No project" default to Claude: instance `claudeAgent`, model `bedrock.anthropic.claude-opus-5-5[1m]`, effort high.
- Scheduled threads run on Claude on both sides, as described under Scheduled tasks.
- `t3_thread_launch` gives the new thread your model unless you pass one, so pass the target project's default.

## Decision rounds

Bring consequential choices to the user in numbered rounds. Each question carries the background and options it needs:

> ❓ **Q1.** The question.
> ➡️ Your recommendation, and why.

The user replies by quoting each question with a comment. Apply only what they approve, then record the round where the repo's instructions say decisions go.

## Work across both vaults

The global `AGENTS.md` names the personal vault, Life OS, and the work vault. A thread that reads and writes both runs as one thread, in the project of the vault that takes most of the writes. Before writing to a vault, read its `AGENTS.md`. Its rules govern that write:

- In Life OS, every commit goes through its vault check and names its paths.
- The work vault syncs through OneDrive and has no Git. List the exact paths for the user's yes before any move, rename or delete.
- Work content stays out of Life OS's Git. Only lines screened under Life OS's ownership rule cross over.

List each batch's paths by vault. Use two threads that message each other only when each side is large enough to stand alone.

## Scheduled tasks

- Routines run in the project of the vault they write to. The Work Vault project runs the morning brief, start the day, the public-profile harvest and the work weekly review. The Personal Vault project runs the Life OS weekly review and the Media digest's tasks. Machine and T3 housekeeping runs in the Personal Dotfiles project.
- Cover both sides where a routine's subject spans them: the morning brief adds a Personal section, the harvest a personal side, and the work weekly review proposes the personal items it finds as Life OS captures. Each vault's own rules still govern its writes.
- Bind each routine family to a single thread, and run it on Claude. Cursor stops when the organisation hits its monthly limit. A vault routine must run in the main checkout, but an unbound run makes a new worktree whatever the project's default. So start its thread with `workspaceStrategy: root`, and have that thread call `schedule_task` with `bindToCurrentThread: true`.
- Every scheduled prompt opens with a tool gate. The run checks each tool it uses before doing anything. If one fails, it stops, names the tool with its error and the fix, and waits for the user. After the user fixes it, the run checks again and continues. It never carries on with a gap. The exception is a read-only routine whose prompt says so, such as the public-profile harvest: it names each failed tool in bold at the top of its reply, with the error and the fix, and carries on with what's available (dev, 2026-12-10). An MCP server that failed at session start loads only in a new session, so a prompt that uses one names its own task ID for `run_scheduled_task_now` and runs with `thread: fresh`.
- Each task's source file lives in the dotfiles repo that its paths belong to. The `dotfiles` skill covers `t3-schedules`.

## Browsers

In a Work project (the side rule under Groups), "browser" on its own means Chrome Beta's Agents profile, driven through the `chrome-devtools` MCP server, because work sign-ins fail Conditional Access in T3's preview browser. In a Personal project it means T3's preview browser, driven through the `preview_*` tools. Use another browser only when the user names it, such as Chrome, Edge or Brave. When the chosen browser can't do the job, say so and ask which browser to use.

T3's preview browser changes only the viewport size, not touch or hover media. For a touch check in a Personal project, such as `(hover: none)` or a tap's sticky `:hover`, use Chrome Beta's `chrome-devtools` `emulate` with `viewport: '<w>x<h>x<dpr>,mobile,touch'`. If that server can't connect, run headless Chrome through `playwright-core` with `channel: 'chrome'` and a context with `isMobile: true, hasTouch: true`, and say which you used (dev, 2027-01-02).

## Inbox

The pinned Inbox thread, in "No project", routes whatever the user drops into it. Its rules are in the `inbox` skill.
