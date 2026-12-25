# T3 Code features since setup (0.1.6 → 0.1.17)

**Bottom line.** Three changes would help your everyday T3 use most. Each is one toggle:

1. **Turn on Settings → Labs → Thread groups.** Make a *Work* group and a *Personal* group. Groups
   can span projects and machines, threads an agent starts join their parent's group, and a
   collapsed group shows its most urgent thread status. That gets you most of the "one view of every
   open thread, with a work/personal switch" you asked for, without building a custom frontend.
2. **Turn on Open threads at your last message** (Settings, beside Follow-up behavior; added in
   0.1.17). You come back to threads cold, and this opens each one at your own last prompt rather
   than at the bottom, so you read the reply from its start.
3. **Turn on Settings → Labs → Fast worktree checkout.** New worktrees are cloned from a
   copy-on-write cache instead of writing every file. On this Mac, endpoint security slows heavy
   file writes, and the dev loop makes a worktree per work item.

One more fix needs no toggle, only an Inbox skill edit. Launching a thread with an attachment
already works if the Inbox uploads a fresh copy first. That edit is logged as a proposal in
`~/.agents/improvements.md`.

Researched 2026-12-25 from T3's GitHub releases, the docs tagged at v0.1.17, and this Mac's installed
app and state. Web research was done by a Codex delegate, and the key claims were spot-checked.

## Versions

| | Version | Evidence |
|---|---|---|
| Setup | **0.1.6** (released 2026-10-31) | `onboardingCompletedAt` is 2026-11-02T08:05:57Z in `~/.t3/userdata/client-settings.json`. The first database migrations ran at 08:05:24 that day. The earliest version named in your notes is 0.1.6, on 2026-11-04. |
| Today | **0.1.17** (released 2026-12-19) | The `~/Applications/T3 Code (Beta).app` bundle says 0.1.17, and its process started 2026-12-19. That matches the database migrations run that day. `desktop-last-started-version` still says 0.1.16, which looks stale. |
| Channel | Stable | `app-update.yml` reads the `pingdotgg/t3code` GitHub feed with `releaseType: release`. "(Beta)" is only part of the app's name, not a beta channel. |

The dates T3's database was upgraded (`effect_sql_migrations` in `statev2.sqlite`) line up with each
release: Nov 4 (0.1.7), Nov 10 (0.1.8), Nov 11 (0.1.9), Nov 17 (0.1.10), Nov 23 (0.1.11), Nov 27
(0.1.12 and 0.1.13), Dec 6 (0.1.14), Dec 8 (0.1.15), Dec 12 (0.1.16) and Dec 19 (0.1.17). You took
every stable update within about a day.

## How usage was judged

- **Settings:** `~/.t3/userdata/settings.json` and `client-settings.json`. Every Labs key is unset,
  which leaves them at their defaults, all off.
- **Database row counts in `statev2.sqlite`:**
  - in use: 13 scheduled tasks and 2 PR review guides
  - unused (0 rows each): home widgets, task folders, workflow runs, issue-tracker accounts and
    bindings, linked environments, agent feedback
- **Your instructions and skills:** `~/.agents/AGENTS.md`, the skills `t3-threads`, `inbox`,
  `t3-dev-loop` and `laptop-handoff`, and `~/.agents/improvements.md`. These show which T3 tools you
  rely on.
- **MCP servers:** `t3_mcp_servers_read` returns no servers, so your MCP servers live in each
  agent's own config, not in T3's.

## Recommendations, ranked by everyday payoff

| # | Feature | Since | Change | Payoff | Note |
|---|---|---|---|---|---|
| 1 | **Thread groups** | 0.1.16, Labs | Settings → Labs → Thread groups, optionally with Group color background. Then use **Add to group…** on Inbox, coordinator and long-running threads. | Daily | Turn it on per machine. Agents can add threads to groups too, so the `t3-threads` skill could later have coordinators add their workers to the coordinator's group. Try it by hand before writing that rule. |
| 2 | **Open threads at your last message** | 0.1.17 | One toggle in Settings (`openThreadsAtLastUserMessage`) | Daily | Fits how you work: you come back to each thread cold. What it does is inferred from its label in the app's code. Check it on one thread. |
| 3 | **Fast worktree checkout** | Labs, on stable 0.1.17 | Settings → Labs → Fast worktree checkout | Each work item | Needs macOS and Git 2.42+, and falls back to a normal checkout. Turning it off deletes the cache. The speed-up wasn't measured; time one worktree before and after. |
| 4 | **Uploading attachments for `t3_thread_launch`** | 0.1.6 | A proposed edit to the Inbox skill (below) | Every Inbox item that carries a file | This is the cause of "A new thread accepts only pending attachment uploads". |
| 5 | **Recent-thread switching** (`Ctrl+Tab`), `/fork`, **Send and advance** | 0.1.17, 0.1.17, 0.1.15 | Habit only | Small, daily | `/fork` is the composer's version of the `t3_thread_transfer` fork that `t3-dev-loop` already uses. |
| 6 | **Broadcast mode** | 0.1.17, Labs | Settings → Labs → Broadcast mode | When screen-sharing at work | Hides emails, IP addresses and API keys on screen. It says some details may still show. |
| 7 | **Agent feedback: When I ask** | 0.1.12, Labs | Settings → Labs → Agent feedback → When I ask | Occasional | You keep hitting T3 bugs, such as the attachment error. In this mode an agent drafts the report and you approve it before it's sent. Leave Automatic off on a work machine. |
| 8 | **MCP gateway** | Labs, on stable 0.1.17 | Settings → Labs → MCP gateway, *after* moving your HTTP MCP servers into T3 (`t3_mcp_server_update`) | Possibly large | Bears on the AppKit sign-in tabs. That fix belongs to the AppKit thread (see below). |

### Later, or only for a need you don't have yet

- **Custom frontend** (stable since 0.1.16): View → Use Custom Frontend…, and View → Restore
  Bundled Frontend to undo it. This answers the Todoist task on Glasshouse-style frontends: T3
  supports swapping frontends. The frontend has to be a fork of T3's `apps/web` (or a build folder
  following its rules), started from the release tag that matches your installed version. T3
  shipped 12 stable releases in 7 weeks, so the fork would need rebasing about weekly. The
  [guide](https://t3.codes/docs/custom-frontends) also warns that it runs with your desktop
  permissions. **This builds for a future need.** Try Thread groups and the environment filter
  first, and close the task only if they cover the need.
- **Linked environments** (out of Labs and always on since 0.1.16; linking through an
  already-linked machine since 0.1.12), plus **`t3_thread_handoff`** and **moving No project
  threads between machines** (0.1.17). Together these could replace the laptop handoff's
  file-over-SSH shuttle with real cross-machine threads. But linking this work Mac to the personal
  laptop's T3 crosses the work/personal line that `laptop-handoff` guards on purpose. That's a
  decision to make, not a toggle. See question 2.
- **Issues page with Azure DevOps** (0.1.11) and the issue MCP tools (`list_issues`,
  `read_issue`, `create_issue`, `set_issue_state`, `link_issue`). Your work items live in Azure
  DevOps and you reach them with PATs (the `connect-ado-github` skill). With no tracker account
  connected in T3 today, the `link_issue` calls `t3-dev-loop` makes have nothing to link to.
  Connecting ADO is worth trying in a work thread, and it's the Work Dotfiles project's call.
- **Workflows** (0.1.12, Labs): durable TypeScript pipelines in `~/.t3/workflows/`. Your 13
  scheduled tasks and coordinator threads already cover this. Skip until a scheduled task genuinely
  needs several coordinated stages.
- **Thread pop-out windows** (0.1.16, Labs): pleasant on a big monitor, not a workflow change.
- **Skip:**
  - **Background compaction:** it spends tokens on a summary you may never use, and on Bedrock that
    costs real money.
  - **Guest links:** they need T3 Connect and an outside viewer.
  - **Agent-built phone Home Screen widgets:** the `T3CODE_FEATURE_FLAGS=home_widgets` preview can't
    be placed by the store phone apps yet.
  - **Simlock device hosts:** for mobile development.

## Known pain points: what the releases say

Three of these are owned by other threads. Hand them these notes and leave the fixes there.

- **Provider updates taking over 120 seconds** (provider-update thread):
  - 0.1.12 removed the 30-minute installer timeout ([PR 42171](https://github.com/pingdotgg/t3code/pull/42171)).
  - 0.1.13 stopped refreshes from cancelling `npm view` and dropped T3's 10-second registry probe
    ([PR 42687](https://github.com/pingdotgg/t3code/pull/42687)).
  - 0.1.10 added per-provider readiness deadlines: `T3CODE_CLAUDE_PROBE_TIMEOUT_MS` and
    `T3CODE_CODEX_PROBE_TIMEOUT_MS` ([PR 33275](https://github.com/pingdotgg/t3code/pull/33275),
    [install docs](https://t3.codes/docs/install)). These cover the readiness probe only, not the
    install itself.
  - Settings now has a "Provider health interval" (0.1.17), and 0.1.14 added an inline CLI update
    button.
- **Claude through Bedrock showing no limits, context window or cost** (Bedrock usage thread):
  - Cost: T3 shows *estimated* API-equivalent cost from local history. You already map the Bedrock
    model names in `usageModelAliases`, and 0.1.9 fixed the price lookup for Bedrock model names
    ([PR 33721](https://github.com/pingdotgg/t3code/pull/33721)).
  - Limits: the docs say API-key accounts don't expose limits, and nothing promises Bedrock quota
    display.
  - Context: the context meter is under Settings → Appearance → Thread details → Context window.
    0.1.16 fixed it parsing windows written as `k`/`m`, which bears on the `[1m]` model. Your
    `threadDetailsUsageEnabled` is `false`, so check that setting first.
- **AppKit MCP sign-in tabs opening in Chrome every session** (AppKit thread):
  - The MCP gateway (Labs on 0.1.17; it leaves Labs in nightly …6701) lets T3 sign in once and
    keeps the sign-in out of each agent's config ([tagged docs](https://raw.githubusercontent.com/pingdotgg/t3code/v0.1.17/docs/user/tools.md)).
  - It appears to cover only servers in T3's own MCP list, and yours is empty.
  - 0.1.17 also added background MCP sign-in refresh.
  - The docs don't name which browser a sign-in opens in. I found no setting that forces the in-app
    browser.
- **One view of every open thread's status, with a personal/work switch:**
  - Thread groups (recommendation 1).
  - The Working section, which you already have on.
  - The **Projects → All environments** filter in the sidebar.
  - No dedicated work/personal profile switch exists ([tagged sidebar docs](https://raw.githubusercontent.com/pingdotgg/t3code/v0.1.17/docs/user/thread-sidebar.md)).
  - The custom frontend is the heavy option, covered above.
- **Attachments on `t3_thread_launch`:** the `attachments` field has existed since 0.1.6, but it
  takes only *pending upload* ids. The steps:
  1. Call `t3_attachment_prepare_upload` with the file's name, MIME type and size.
  2. POST the bytes to the returned `uploadUrl`.
  3. Pass the returned `attachmentId`.

  On 0.1.17 here, steps 1 and 2 worked: the POST returned 204, and the test upload was discarded. A
  launch using the uploaded id wasn't tried. Nightly …6504 also fixes losing launch attachments
  after a later error.

## Every stable feature since setup

**Using?** column:
- **Yes:** settings, the database or your skills show you use it.
- **No:** off or unused.
- **?:** nothing on disk shows either way.
- **—:** doesn't apply to your setup (another provider, OS, forge or mobile).

**Fit** column:
- **Adopt:** recommended above.
- **Try:** worth a look.
- **Later:** pays off only for a future need.
- **Using:** you already use it.
- **—:** not relevant.

The list is from the release notes and PR titles. Several release bodies on GitHub are cut off
mid-entry, so it is extensive but not exhaustive. Fixes are grouped into one row per release.

### 0.1.7, 2026-11-04 ([release](https://github.com/pingdotgg/t3code/releases/tag/v0.1.7))

| Feature | Using? | Fit |
|---|---|---|
| Kiro provider (beta) | — | — |
| Centrally managed admin policies (`t3 policy`) | — | — |
| Scheduled tasks: run once at a set time | Yes | Using |
| Answer child-thread approvals from the parent | ? | Try |
| Copy openable thread links, mobile deep links included | ? | — |
| Usage totals filtered by provider/model | ? | Try |
| Timeline shows model and effort changes | Yes (passive) | — |
| Thread tags; hide tagged threads while recording | No | — |
| Refresh a provider from its status banner | ? | Try (provider-update thread) |
| New-thread strip opens the Full access menu | ? | — |
| MCP `link_pull_requests` / `unlink_pull_requests` | Yes | Using |
| `preview_open` takes a dev-server port | Yes | Using |
| Secrets for source-control tokens, usage keys, EAS | ? | — |
| Fixes: provider updates no longer fail mid-download; Claude context window shown for uncatalogued models | — | — |

### 0.1.8, 2026-11-09 ([release](https://github.com/pingdotgg/t3code/releases/tag/v0.1.8))

| Feature | Using? | Fit |
|---|---|---|
| Claude Code supplies its own model catalog | Yes (passive) | — |
| Claude interactive MCP App cards | ? | — |
| Private `request_secret` cards | Yes | Using |
| `/clear` starts a fresh session | ? | Try |
| Scheduled tasks: fresh session each run | Yes | Using |
| Scheduled tasks: open or change the destination thread | Yes | Using |
| ghq-style clone folder layout | No | — |
| Ultracode across efforts and models (Claude) | ? | — |
| Environment-hosted, cloud or local voice dictation | ? (mics configured) | — |
| PR composer: complete users, issues, references | ? | — |
| PR comments attachable to chat | ? | Try |
| Configurable hidden tool calls (**Tool calls in chat**) | No (Show all) | Try: Hide successful |
| Auto-settle after inactive days | Yes (per project) | Using |
| Project actions stop on settle | Partly (`runOnSettle`) | Using |
| Delete archived conversations | ? | — |
| HTML tools accept file paths | Yes | Using |
| Reclaim database space | ? | — |
| Labs: suggested follow-up prompts (now Settings → Threads → Suggest next prompt, on by default) | ? | — |
| API models for titles, commits, transcription cleanup | No (`textGenerationModelSelection` unset) | — |
| Mention models in the composer | ? | — |
| "Use T3 Code in another app (MCP)" (`t3 mcp`) | No | Later |
| Welcome page; easier `t3` CLI install | Yes (`~/.t3/bin/t3`) | Using |
| Claude Fable 5.2 model | ? | — |
| Fixes: MCP/OpenCode output images; iOS widget | — | — |

### 0.1.9, 2026-11-11 ([release](https://github.com/pingdotgg/t3code/releases/tag/v0.1.9))

| Feature | Using? | Fit |
|---|---|---|
| Outside agents approve MCP sign-in through T3 Connect | No | — |
| Send while attachments upload | ? | — |
| Approve Claude MCP Apps for a session | ? | — |
| Screen-reader announcements during turns | No | — |
| PR links keep comments, lines, checks, commits | Yes (passive) | — |
| PR watching reacts to GitHub events | Yes | Using |
| Bindable regenerate-title shortcut | ? | — |
| Worktree folder shown in composer strip | Yes (passive) | — |
| Muse, OpenCode, GitLab, Fable credit items | — | — |
| Fixes: update checks on every machine; **Bedrock Claude pricing**; new threads remember last project | Yes | — |

### 0.1.10, 2026-11-17 ([release](https://github.com/pingdotgg/t3code/releases/tag/v0.1.10))

| Feature | Using? | Fit |
|---|---|---|
| Reply action on responses; quoted content as inset cards | ? | Try |
| Appearance: custom colors, CSS, backgrounds | No (default theme) | — |
| Keep computer awake during agent work | ? | Try |
| Require approval for new T3 Connect devices | — | — |
| Native resume after restart, with no new message | Yes (passive) | — |
| Settings in nine languages | — | — |
| Drag folders onto the sidebar to add projects | ? | — |
| Spreadsheet preview resizing | ? | — |
| Status-first window titles | No | — |
| Managed Codex/Antigravity runtimes update past pins | Yes (passive) | — |
| Codex cyber-access program selection | ? | — |
| Validate secret references before saving | ? | — |
| PR watching reacts to finished check suites | Yes | Using |
| **Provider readiness-probe deadlines** (env vars) | No | Try (provider-update thread) |
| Corrected Claude subagent/cache pricing; long-context pricing tiers | Yes (passive) | — |
| Claude respects configured compaction window | Yes (passive) | — |
| `Cmd+F` in desktop browser | ? | — |
| Fixes: stalled downloads explain timeouts; Claude background work survives settings changes | — | — |

### 0.1.11, 2026-11-20 ([release](https://github.com/pingdotgg/t3code/releases/tag/v0.1.11))

| Feature | Using? | Fit |
|---|---|---|
| **Issues page**: GitHub, GitLab, **Azure DevOps**, Forgejo, Linear; filters, saved views, linked threads | No | Try (work) |
| MCP issue tools | No | Try (work) |
| MCP `pull_request_*` tools, CI logs and reruns | Yes | Using |
| Merge GitHub stacks together; saved PR filter views | ? | Try |
| Tunnel remote dev servers; forward remote ports | No | — |
| Drag files to Finder | ? | — |
| Copy SnapShots between composers | ? | — |
| Dictation continues across thread switches | ? | — |
| Sparse-checkout patterns for worktrees | No | Later |
| Configurable terminal shell; close confirmation | Yes (`confirmTerminalClose`) | — |
| Unassign default shortcuts | ? | — |
| Usage history retention; pace indicators | ? | — |
| Renewable device-key pairing sessions | — | — |
| Side chats referenced via Add to chat / `@` | ? | Try |
| Batch and renewable environment links | No | Later |
| Fixes: silent Claude requests fail after 10 min; retry Claude startup/MCP-registration failures | — | — |

### 0.1.12, 2026-11-25 ([release](https://github.com/pingdotgg/t3code/releases/tag/v0.1.12))

| Feature | Using? | Fit |
|---|---|---|
| Projects with multiple repositories and isolated worktrees | No | Later |
| **Workflows** (beta) | No | Later |
| Read/interact with linked-machine threads (beta); Connections map (beta) | No | Later (question 2) |
| Link environments through an already-linked machine | No | Later |
| **MCP sign-in from thread warnings** | Yes (AppKit) | Using |
| Local Apple Speech dictation (macOS 26+) | ? | — |
| Full large-file previews; copy preview contents | ? | — |
| Typed thread results (`outputSchema`) | No | Later |
| Compact default PR summaries in MCP | Yes (passive) | — |
| CLI: failed-run reasons, generated titles, policy inspection | ? | — |
| Searchable shortcut actions; `composerEmpty` | ? | — |
| Copy tables as HTML; hover preview cards on thread chips | ? | — |
| Sidebar shows machine instead of branch | Yes (`environmentIdentificationMode`) | — |
| **Agent feedback** (opt-in) | No | Try: When I ask |
| Outside-agent MCP milestones and webhooks | No | — |
| GitHub issue status; stack auto-merge | ? | — |
| Independent HTML-preview width | Yes (`htmlPreviewWidth`) | — |
| Scheduled tasks: configurable reasoning effort | ? | Try |
| Discover newly installed provider CLIs | Yes (passive) | — |
| Fixes: **timed-out updates no longer kill installers**; worktree branch races | — | — |

### 0.1.13, 2026-11-26 ([release](https://github.com/pingdotgg/t3code/releases/tag/v0.1.13))

| Feature | Using? | Fit |
|---|---|---|
| Workflows tied to issues/PRs; named concurrency pools | No | Later |
| Stop one or all simulators | — | — |
| Copy full file/folder paths from the Files sidebar | ? | — |
| GBK/GB18030 text | — | — |
| Provider refresh no longer kills npm version lookups; no partial npm-cache build-up | Yes (passive) | — (provider-update thread) |
| Older linked machines report delegated completion | — | — |

### 0.1.14, 2026-12-05 ([release](https://github.com/pingdotgg/t3code/releases/tag/v0.1.14))

| Feature | Using? | Fit |
|---|---|---|
| Copy tables as PNG/aligned text | ? | — |
| Manage multiple panel tabs; maximize-panel shortcut | ? | Try |
| Unlock password-protected file previews | ? | — |
| Issues: Jira Cloud, JSM replies | — | — |
| Download/save files from chat | ? | — |
| Expandable project folders in sidebar | ? | — |
| Simlock physical devices (alpha) | — | — |
| **Inline CLI update button** for providers | ? | Try (provider-update thread) |
| Thread details: Agent tasks; CPU/memory/disk | ? | Try |
| Rendered Markdown file and code-block previews | ? | — |
| Import projects from Settings | Yes (`t3.json` actions) | Using |
| Indefinite snooze | ? | Try |
| Annotate images before sending | ? | — |
| Rename saved machines | — | — |
| Consent before usage reads history/sign-ins | Yes (`usageAccess: allowed`) | — |
| Attach local folder paths in the composer | ? | Try |
| **Per-thread MCP/skill selections; per-project MCP servers; env-var MCP credentials** | No | Try (AppKit thread) |
| **Customizable sidebar thread rows** | No (`sidebarRowLayout` empty) | Try with Thread groups |
| Machine resource warnings | Yes (passive) | — |
| Fixes: `/feedback` keeps pending replies; blank `t3_thread_launch` stays idle | — | — |

### 0.1.15, 2026-12-08 ([release](https://github.com/pingdotgg/t3code/releases/tag/v0.1.15))

| Feature | Using? | Fit |
|---|---|---|
| Prompt links for more hosts | ? | — |
| **Send and advance to the next thread**; bindable Send-now shortcut | ? | Adopt (habit) |
| Compact MCP-server table (Settings → Tools) | — | — |
| Oversized local files become paths in Full access | ? | — |
| Connect: approve headless hosts; auto-connect account machines | No | — |
| Environment shared names, pinned favorites | No | — |
| Welcome installs/signs in Claude, Codex, Antigravity | — | — |
| Read aloud | ? | — |
| Thread details: storage | ? | — |
| Prefetch earlier turns while scrolling | Yes (passive) | — |
| Fixes: fixed-time tasks keep interrupted slots; fresh-session tasks wait for background work | Yes | — |

### 0.1.16, 2026-12-12 ([release](https://github.com/pingdotgg/t3code/releases/tag/v0.1.16))

| Feature | Using? | Fit |
|---|---|---|
| **Thread groups across projects and machines** (beta), with pinning and menus | No | **Adopt** |
| Thread pop-out windows (beta) | No | Later |
| Right panel shows subagent relationships | Yes (passive) | — |
| Terminal search | ? | — |
| Quote selected file lines into messages | ? | Try |
| Attachments up to 2 GiB locally/over Tailscale | — | — |
| Simpler dictation; recordings past 5 min | ? | — |
| Add providers from the model picker | ? | — |
| "Input" status when background work needs you | Yes (passive) | — |
| Paginate workflows past 500 runs | — | — |
| Direct Connect pairing without the relay | No | Later |
| Hide Repositories in Thread details | ? | — |
| Force-stop stuck outside-MCP runs | — | — |
| **Custom frontend** (View → Use Custom Frontend…) | No | Later |
| Scheduled tasks compact while the cache is warm | ? | — |
| Linked environments leave Labs, always on | No | Later (question 2) |
| Configurable limit-bar filling | ? | — |
| Fixes: SSH tunnel ports survive sleep; blocked sign-in links offer Copy link; **Claude context meter parses `k`/`m` windows** | Yes | — (Bedrock thread) |

### 0.1.17, 2026-12-19 ([release](https://github.com/pingdotgg/t3code/releases/tag/v0.1.17))

| Feature | Using? | Fit |
|---|---|---|
| Native audio recordings in the composer | ? | — |
| Browser opens terminal-launched pages, remote hosts included | ? | — |
| GitHub account chosen by owner/repo | ? | — |
| **Broadcast mode** (beta) | No | Try |
| Review/secure several pasted keys | ? | — |
| Move No project threads and files between machines | No | Later |
| **`/fork`** | ? | Adopt (habit) |
| Turn off image resizing on attachments | ? | — |
| Claude in Chrome detection (not available on Bedrock) | — | — |
| Group icons, colors, tint; urgent status when collapsed | No | **Adopt** with Thread groups |
| **Background MCP sign-in refresh** | Yes (passive) | — (AppKit thread) |
| Copy thread links from menus | ? | — |
| Thread details: machine and workspace split; collapsible usage limits | ? | — |
| Numbered question rows with topics | Yes (passive) | — |
| Archive search | ? | Try |
| Sidebar layout toggle in the command palette | ? | — |
| macOS agent-memory warnings | Yes (passive) | — |
| Keyboard effort adjustment | ? | — |
| **Open threads at your last message** (opt-in) | No | **Adopt** |
| Filled status icons; blue "Woke" indicator | Yes (passive) | — |
| Database-upgrade progress at startup | Yes (passive) | — |
| Agents customize sidebar rows | No | Try with Thread groups |
| **Recent-thread `Ctrl+Tab`** | ? | Adopt (habit) |
| Fixes: macOS service keeps privacy grants; agents can snooze indefinitely | — | — |
| *Reverted:* account-level quota/reset display | — | — |

The tagged 0.1.17 docs also show, on stable: the Labs MCP gateway, Labs Agent feedback, and the
phone Home Screen widget preview.

## Labs and experimental features on stable 0.1.17

These were read from the installed app's Settings → Labs code and checked against the
[tagged docs](https://raw.githubusercontent.com/pingdotgg/t3code/v0.1.17/docs/user/project-settings.md).
All are off on this Mac.

| Toggle | What it does | Verdict |
|---|---|---|
| Boring sidebar (group by project) | Folders per project; turns off the Working section and active-thread reordering | Skip: Thread groups suit cross-project work better |
| **Thread groups** | Groups across projects and machines; agent-started threads join their parent's group | **Adopt** |
| Group color background | Tints a group with its icon color | Adopt with groups |
| Two-line folder rows | Title plus your chosen row items | Try |
| **Broadcast mode** | Masks emails, IP addresses and keys on screen | Try for screen-shares |
| Thread pop-out windows | A thread in its own window | Later |
| Guest links | Share a live thread with a guest; needs T3 Connect | Skip |
| Workflows (+ Skipped runs kept) | Durable multi-stage runs from `~/.t3/workflows/` | Later |
| Background compaction | Prepares a Claude summary in the background; uses tokens even if unused | Skip on Bedrock |
| **MCP gateway** | T3 signs agents in to HTTP MCP servers | Try, via the AppKit thread |
| Simlock device hosts (alpha) | Remote simulator/device pools | Skip |
| **Fast worktree checkout** | Copy-on-write worktree cache on macOS | **Adopt** |
| Agent feedback (Off / When I ask / Automatic) | Agents report T3 problems | Try: When I ask |

Outside Labs: the Claude provider's Compact idle threads setting has a *Before the cache expires
(beta)* option. You have `onReturn` (`idleCompaction` in `settings.json`). Bedrock's cache lasts about five minutes, so this would compact soon after every
pause. Leave it.

Changes that are only in nightlies (after 0.1.17, not yet stable), worth knowing when 0.1.18 lands:
- MCP gateway and Simlock leave Labs (…6701).
- Agent feedback moves to Maintenance, defaulting to When I ask (…6478).
- Usage, limits and cost commands in the CLI (…6478).
- Labs → Delete old tool calls (…6652).
- Launch attachments kept after later errors (…6504).
- Attention-only desktop notifications (…6546).
- Claude Opus/Sonnet 5.6 support (…6600).
- OS-trusted proxy certificates (…6587), which may matter behind the work proxy's TLS inspection.

## What couldn't be checked

- The GitHub releases API, `CHANGELOG.md`, `t3.codes/changelog` and the blog all refused the
  delegate's fetch. The release pages themselves loaded, but several bodies end mid-list, so the
  table above may miss items.
- I didn't open the Settings UI. Toggle names and descriptions come from the installed app's
  bundle and the tagged docs. What *Open threads at your last message* does is inferred from its
  label.
- I didn't test whether the MCP gateway covers servers set in each agent's own config, or only
  T3-managed ones. The docs imply T3-managed only.
- A `t3_thread_launch` with an uploaded attachment id wasn't run, to avoid creating a thread. The
  upload steps were tested.
- Fast worktree checkout's speed-up under work endpoint security wasn't measured.

## Sources

Accessed 2026-12-25.

- Releases: [v0.1.7](https://github.com/pingdotgg/t3code/releases/tag/v0.1.7) through
  [v0.1.17](https://github.com/pingdotgg/t3code/releases/tag/v0.1.17), and the
  [releases index](https://github.com/pingdotgg/t3code/releases).
- Tagged v0.1.17 docs:
  [tools/MCP](https://raw.githubusercontent.com/pingdotgg/t3code/v0.1.17/docs/user/tools.md),
  [thread sidebar](https://raw.githubusercontent.com/pingdotgg/t3code/v0.1.17/docs/user/thread-sidebar.md),
  [project settings](https://raw.githubusercontent.com/pingdotgg/t3code/v0.1.17/docs/user/project-settings.md),
  [Claude](https://raw.githubusercontent.com/pingdotgg/t3code/v0.1.17/docs/user/providers-claude.md),
  [usage](https://raw.githubusercontent.com/pingdotgg/t3code/v0.1.17/docs/user/usage.md),
  [workflows](https://raw.githubusercontent.com/pingdotgg/t3code/v0.1.17/docs/user/workflows.md),
  [telemetry](https://raw.githubusercontent.com/pingdotgg/t3code/v0.1.17/docs/user/telemetry.md),
  [guest links](https://raw.githubusercontent.com/pingdotgg/t3code/v0.1.17/docs/user/guest-links.md),
  [home screen widgets](https://raw.githubusercontent.com/pingdotgg/t3code/v0.1.17/docs/user/home-screen-widgets.md).
- Live docs: [custom frontends](https://t3.codes/docs/custom-frontends),
  [install](https://t3.codes/docs/install).
- Source: [v0.1.17 launch tool schema](https://raw.githubusercontent.com/pingdotgg/t3code/v0.1.17/apps/server/src/mcp/toolkits/project/tools.ts).
- Local: the app bundle's `Info.plist`, `app-update.yml` and `app.asar` (the Labs and settings
  schema); `~/.t3/userdata/settings.json`, `client-settings.json` and `statev2.sqlite`
  (`effect_sql_migrations` and feature-table row counts).
