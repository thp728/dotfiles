# OpenAI dots and this agent setup

## 1. Bottom line

OpenAI dots are ongoing personal assistants inside ChatGPT, and Plus access was announced on December 2, 2026. For this setup, try one for personal mobile conversations and cloud follow-ups while keeping T3 as the owner of engineering and vault changes; leave the work Mac disconnected. This is a recommendation from the documented capabilities, not a tested integration. [S1][S2][S4]

Research date: 2026-12-04. All undated web sources below were accessed on that date. No software, account connection, schedule, or configuration was changed.

## 2. What dots is

The name is confirmed. It is neither a guessed codename nor a third-party app. A dot works between conversations, uses its own cloud computer and browser, and can delegate work to ChatGPT Work or Codex. [S1][S4]

| Question | Finding | Source and date |
| --- | --- | --- |
| Launch | September 29, 2026, initially Pro, Business Premium, and eligible Enterprise preview. | [S1], 2026-09-29 |
| Plus inclusion | Announced December 2, 2026, worldwide across supported regions. Current guidance still describes gradual rollout to eligible adults, so account access can lag the announcement. | [S2], 2026-12-02; [S4], accessed 2026-12-04 |
| Other plans | Pro, Business Standard and Premium, and eligible Enterprise, Edu, and Healthcare workspaces. | [S3], accessed 2026-12-04 |
| Cost | Included in Plus. Plus is $20/month; ordinary API billing is separate. | [S3][S16], accessed 2026-12-04 |
| Platforms | Desktop web; ChatGPT desktop app on macOS and Windows; ChatGPT apps on iOS and Android. Mobile web is unsupported. No dedicated dots CLI is documented in the sources reviewed. | [S3][S8][S15], accessed 2026-12-04 |
| Plus limits | A daily work limit exists and is temporarily increased. OpenAI publishes no numeric allowance or reset time in the reviewed guidance. At the limit, conversation remains available but new tasks in other threads cannot start until reset. Delegated Work/Codex tasks also consume those tools' allowances. | [S3], accessed 2026-12-04 |

Do not transfer Pro promises to Plus. The September launch terms and the exemption for Pro/Business Premium dot conversations do not establish identical Plus allowances. Likewise, texting is a limited Pro beta, not a Plus feature. [S1][S4][S8]

## 3. Integration surfaces

"Not documented" means no supported route was found in the official sources searched. It does not prove that an internal or future interface cannot exist.

| Surface | Dots support | Source | Can it share instructions/skills with this setup? |
| --- | --- | --- | --- |
| CLI | No dedicated dots CLI documented. Codex CLI is a separate client. | [S4][S10], accessed 2026-12-04 | Keep shell workflows in existing agents. Do not assume `codex` messages your dot. |
| API / SDK | No public interface found for controlling the user's existing dot. OpenAI developer agents are a separate product path. | [S14], accessed 2026-12-04 | No verified programmatic bridge from T3 to dots. |
| MCP client | Supported plugins can supply MCP tools. ChatGPT web uses remote MCP through plugins; local Codex supports STDIO and Streamable HTTP. These are different execution paths. | [S9][S10], accessed 2026-12-04 | Reuse a personal remote service through a compatible plugin. Existing local server configuration is not automatically a cloud connection. Test dot-specific availability. |
| MCP server | No documented endpoint exposing a user's dot as an MCP server. | [S4][S10], accessed 2026-12-04 | Do not plan to register dots as another T3 agent through MCP. |
| Instructions | Dots has its own custom instructions, separate from ordinary ChatGPT instructions, plus custom action rules. Automatic loading of `~/.agents/AGENTS.md` by the cloud dot is unverified. | [S7], accessed 2026-12-04 | Manually copy a screened personal subset into dots instructions. No live file synchronization was established. |
| Skills and prompts | Local skills require a connected computer. Skills can also be distributed through plugins. | [S5][S11], accessed 2026-12-04 | Reuse personal `SKILL.md` content where dependencies exist. T3 tool names and machine paths need adaptation. A plugin is an optional distribution method, not a reason to build one immediately. |
| Local / cloud execution | Cloud computer by default. Optional computer connection enables local tasks and persists until revoked; host must be online with ChatGPT open. | [S5], accessed 2026-12-04 | Connect the personal laptop only after verifying its environment. Do not connect the work Mac. |
| Scheduling | Saved recurring tasks, follow-ups without fixed schedules, and supported service events. Scheduled tasks and delegated tasks have separate stop controls. | [S6][S7], accessed 2026-12-04 | Scheduling capability already overlaps T3. Keep one owner per routine; no schedule sync is documented. |
| Mobile | Same dot through apps and voice; supported iOS notification replies, share sheet, widget and Shortcuts. No Plus texting. | [S8], accessed 2026-12-04 | Good personal capture interface. Capture does not itself file a Life OS note or Todoist task. |
| GitHub | Plugin can investigate issues and prepare PRs; coding can use a previously configured Codex cloud environment. | [S5][S6], accessed 2026-12-04 | A personal repo can carry project instructions. Your relay and per-write approval policy still applies; disable remote writes during the pilot. |
| Calendar, email, files | Personal Google, Microsoft, and iCloud email/calendar connections and Google Drive are advertised. | [S2], 2026-12-02 | Connect personal accounts selectively. No verified direct access to the Markdown Life OS vault through these alone. |
| Todoist / notes | No dots-specific Todoist capability verified. Local Markdown requires local access or an explicit transfer; a generic plugin listing would not establish your vault workflow. | [S5][S9], accessed 2026-12-04; [L3][L5] | Keep Life OS's existing Todoist tool and note owner as the writer until a supported route is verified. |
| Memory | ChatGPT context plus dot notes; turning off ChatGPT Memory stops sharing but does not erase prior dot context. | [S6][S12], accessed 2026-12-04 | No automatic synchronization with file-based agent memories or Life OS. Treat dot recollections as context, not authoritative vault records. |
| Data controls | Personal model-improvement setting applies. Dot context can persist for its lifetime; individual dot memories cannot currently be inspected or selectively deleted. Disconnecting a plugin does not erase acquired context. | [S12], accessed 2026-12-04 | Review personal account settings before connecting sources. Training opt-out is not zero retention. |
| Workspace separation | Personal and Business content can remain separate. Existing plugin permissions are shared across dots, ChatGPT, Work, and Codex within the relevant account/workspace. | [S12][S17], accessed 2026-12-04 | Verify workspace and external account identity. A workspace label does not make a work-device connection safe. |

For delegated Codex work, repository `AGENTS.md` loading is documented, and user skills can live in `~/.agents/skills`. Codex's documented global instruction location defaults to its own home, normally `~/.codex`; do not assume a fresh client automatically reads this user's shared global file without checking its existing link or configuration. [S11][S13]

## 4. Comparison with existing agents

T3 and laptop columns describe the supplied setup and local instructions, not a live audit of installed tools or subscriptions. [L1][L2][L3][L4][L5] Dots facts come from the cited official documentation. Recommendations are judgments about fit, not performance benchmarks.

| Dimension | Dots | Mac agents in T3 | WSL agents on personal laptop |
| --- | --- | --- | --- |
| Where it runs | Cloud coordinator; optional local tasks. [S5] | Local T3 threads using Claude Code, Codex, Cursor. | Ubuntu tools on the personal Windows host. |
| File/repo access | Cloud files and explicitly connected sources/devices. [S5] | Existing Mac repositories, worktrees, vault tooling, subject to permissions. | Personal checkouts and Linux tooling; reachable over SSH. |
| Instructions & skills | Own instructions; plugin/local skills; delegated Codex project rules. [S7][S11][S13] | Existing shared instructions and T3-specific workflows. | Existing agent files; Windows and Linux paths remain distinct. |
| MCP | Plugin-backed cloud tools; local-client support is separate. [S9][S10] | Existing app and provider integrations; actual availability is session-dependent. | Host-specific configuration and authentication; not verified here. |
| Scheduling | Cloud recurring work and proactive follow-up. [S6] | Scheduled tasks and single routine-owner threads already exist. | No independent laptop scheduler verified by this research. |
| Mobile | Native ChatGPT messaging and voice. [S8] | No equivalent shared mobile dot interface established in the supplied T3 setup. | SSH is established; native phone workflow not verified. |
| GitHub | Plugin and Codex routes exist. [S5] Keep writes gated. | `gh` uses the work identity; personal pushes go through relay. | Personal GitHub identity; approved issue/PR writes happen here. |
| Cost/limits | Included Plus access with daily work cap and delegated allowances. [S3] | Provider-specific subscriptions/limits; no current price audit. | Existing agents' provider limits; local execution supplies no extra inference allowance. |
| Personal/work boundary | Personal account must receive personal material only. | Work machine mixes personal tooling with work access; don't connect it. | Better candidate, after screening shared files and accounts for work content. |

The useful addition is a persistent, mobile-accessible cloud assistant that can notice changes in personal connected sources without a running Mac or laptop. T3 already supplies schedules, delegation, browser automation, worktrees and cross-thread coordination, so those capabilities alone do not justify moving workflows. [S4][L2]

Dots falls short for this user's engineering control: no verified T3 thread access, cross-provider routing, relay integration, or automatic reuse of the whole instruction setup. Its memory is harder to audit than Git-tracked Markdown. Cloud websites may also block its browser. These are integration gaps and documented constraints, not evidence that its coding model is weaker. [S5][S12][L1][L2]

## 5. Proposed setup steps

These are recommendations only. No setup was performed. "Boundary crossing" below means work material or access would enter the personal service.

### In dots itself

1. Open [chatgpt.com/dots](https://chatgpt.com/dots) in the personal Plus workspace, or use the current mobile app. Complete the introduction. [S3][S18]
2. Before sharing context, turn off **Improve the model for everyone** if you do not want eligible conversations and delegated work used for training. Review existing ChatGPT memories and plugin accounts. Memory sharing can continue after setup. [S12]
3. Give it a short personal brief through dot-specific instructions: concise replies, personal tasks only, drafts before sending, no purchases/publication/repository writes without explicit approval, and T3 remains responsible for vault changes. Inspect the saved instructions. Custom rules are fallible guidance, not an access firewall. [S7]
4. Start with public research and no app connections. Later, add one personal calendar or email account if useful; review the actual actions granted. **Boundary crossing: do not connect work Teams, Outlook, OneDrive, GitHub, or work browser sessions.** [S2][S12][L1]
5. Trial one new responsibility for seven days, such as following a public topic and reporting only meaningful changes. Specify Asia/Kolkata and an end date for any timed check. Confirm the saved schedule and notification destination. Do not duplicate an existing T3 routine. [S6][L2]
6. Review Activity and results. To end the trial, stop delegated work and cancel schedules separately from pausing the dot. [S7]

### On the Mac

1. Use desktop web only for the pilot. Leave local computer access off. **Boundary crossing: enabling access to this work Mac exposes a route to work files and tools; it is excluded from this recommendation.** [S5][L1]
2. Do not upload the whole shared instruction file. It contains work-vault routing, employer-specific tooling, and work-machine details. Extract only approved personal preferences manually; do not copy work skills or credentials. **Boundary crossing: copying the unscreened file would move work-specific context into the personal account.** [L1]
3. Leave T3 schedules, Inbox routing, and Life OS writers in place. Use a short, manually reviewed personal handoff for anything needing existing agents. Building a bridge before the pilot demonstrates a need would over-engineer this first iteration. [L2][L3][L5]

### On the laptop

1. Nothing is required for cloud-only use. If local execution later proves valuable, use the ChatGPT Windows desktop app's dot profile, **Computers → Allow → Allow access**. Keep the host online with ChatGPT open. [S5][S15]
2. First verify whether a dot-created task can actually use WSL Ubuntu, the intended checkout, Linux skills, and expected account. Windows desktop availability does not establish WSL execution or inherited Linux configuration. **This is a verification gate, not a confirmed supported path.** [S5][L4]
3. Reuse screened personal repo instructions and skills through the existing dotfiles process. Test discovery in one harmless task. Do not copy the Mac's entire agent home. **Boundary crossing: reject shared instructions or skill references containing work information.** [S11][S13][L1]
4. Keep pushes through relay and explicit user approval; keep personal GitHub issue/PR writes on the laptop and approval-gated. A cloud GitHub plugin does not automatically enforce that policy. No laptop transfer or command is part of this research deliverable. [L1][L4]

## 6. Most useful features for this user, ranked

This ranking weighs gaps in the supplied setup, not the length of dots' feature list.

1. **Phone and voice continuity.** Capture personal ideas and steer an ongoing task away from T3, with less thread context to reconstruct. Filing into the vault remains a separate step. [S8][L3]
2. **Cloud work while both machines are off.** Useful for public research and personal monitoring without an always-on laptop. [S4][S5]
3. **Personal email/calendar follow-ups.** Can surface changed plans or unanswered personal commitments; meaningful only if the user wants to grant access. Work accounts remain excluded. [S2]
4. **Persistent conversation context.** Reduces repeated orientation, but Life OS and repo files remain the sources of record because dot memory cannot be selectively inspected and edited. [S6][S12][L5]
5. **Remote delegation to personal coding tasks.** Potentially useful for a phone-to-laptop request; lower rank because WSL and T3 integration are unverified and ordinary coding is already well covered. [S5][L2][L4]
6. **Additional recurring tasks.** Useful only for responsibilities T3 does not already own. Migration would otherwise create duplicate schedules and writers. [S6][L2]

Do not choose Plus for texting, which is unavailable on that plan. Wallet is US-only in the December announcement, and a standalone dot email address is described as forthcoming. Neither is a reason to adopt it for this setup today. [S2][S8]

## 7. Open questions and unverified claims

- Does this specific personal Plus account have dots enabled yet? Rollout wording differs between the announcement and current availability guide. This blocks actual setup, not the cloud-only recommendation. [S2][S4]
- What numeric daily limit and reset time does this account receive? No published number was found. Do not promise unlimited background work. [S3]
- Can dot-created Windows tasks execute in this user's WSL environment and discover the intended personal instruction files? Not tested; blocks recommending laptop access. [S5][L4]
- Can the user's actual Todoist workflow be reached through an available personal plugin with appropriate permissions? Unverified; keep the incumbent writer. [S9][L3]
- No supported dots API, CLI, MCP-server endpoint, T3 conversation bridge, or schedule synchronization was found. Do not infer these from Codex or Agents SDK capabilities. [S4][S10][S14]
- September material mentions Teams, while the newer messaging guide documents ChatGPT, calls, Slack and limited Pro texting. Teams' current personal availability was not verified and is irrelevant to this pilot because work access is excluded. [S1][S8]
- No fixed deletion-completion period for dot context was established. Deleting the dot starts deletion; separately stored files and conversations remain subject to their own controls. Strict zero retention is not provided. [S12][S19]
- No account UI, connected app, laptop, or end-to-end workflow was exercised. Only the named local context files and public documentation were read. No work vault or work repository was read.

## 8. Sources

All web sources are OpenAI primary sources. Dates below are publication dates where known; otherwise the access date. No community reports support the findings.

[S1]: https://openai.com/index/introducing-dots/
[S2]: https://openai.com/index/bringing-dots-to-more-people-in-chatgpt/
[S3]: https://help.openai.com/en/articles/20001530-getting-started-with-your-dot
[S4]: https://learn.chatgpt.com/docs/dots
[S5]: https://learn.chatgpt.com/docs/dots/computers-and-apps
[S6]: https://learn.chatgpt.com/docs/dots/tasks-and-memory
[S7]: https://learn.chatgpt.com/docs/dots/controls
[S8]: https://learn.chatgpt.com/docs/dots/channels
[S9]: https://learn.chatgpt.com/docs/plugins
[S10]: https://learn.chatgpt.com/docs/extend/mcp
[S11]: https://learn.chatgpt.com/docs/build-skills
[S12]: https://help.openai.com/en/articles/20001529-dots-privacy-security-and-safety-faqs
[S13]: https://learn.chatgpt.com/docs/agent-configuration/agents-md
[S14]: https://learn.chatgpt.com/docs/working-with-agents
[S15]: https://help.openai.com/en/articles/20001276-moving-to-the-new-chatgpt-desktop-app
[S16]: https://help.openai.com/en/articles/6950777-what-is-chatgpt-plus
[S17]: https://help.openai.com/en/articles/8801890-migrating-your-personal-workspace-to-chatgpt-business-or-enterprise
[S18]: https://learn.chatgpt.com/docs/dots/getting-started
[S19]: https://learn.chatgpt.com/docs/enterprise/dots-security
[L1]: ~/.agents/AGENTS.md
[L2]: ~/.agents/skills/t3-threads/SKILL.md
[L3]: ~/.agents/skills/inbox/SKILL.md
[L4]: ~/.agents/skills/windows-lan-ssh/SKILL.md
[L5]: ~/repos/personal/life-os/AGENTS.md

- [S1: Introducing dots][S1], published 2026-09-29, updated 2026-11-03.
- [S2: Bringing dots to more people in ChatGPT][S2], published 2026-12-02.
- [S3: Getting started with your dot][S3], accessed 2026-12-04.
- [S4: Meet dots][S4], accessed 2026-12-04.
- [S5: Connect computers and apps][S5], accessed 2026-12-04.
- [S6: Tasks and memory][S6], accessed 2026-12-04.
- [S7: Control your dot][S7], accessed 2026-12-04.
- [S8: Message your dot][S8], accessed 2026-12-04.
- [S9: Plugins][S9], accessed 2026-12-04.
- [S10: Model Context Protocol][S10], accessed 2026-12-04.
- [S11: Build skills][S11], accessed 2026-12-04.
- [S12: Dots privacy, security, and safety FAQs][S12], accessed 2026-12-04.
- [S13: Custom instructions with AGENTS.md][S13], accessed 2026-12-04.
- [S14: Working with agents][S14], accessed 2026-12-04.
- [S15: Moving to the new ChatGPT desktop app][S15], accessed 2026-12-04.
- [S16: What is ChatGPT Plus?][S16], accessed 2026-12-04.
- [S17: Migrating your personal workspace][S17], accessed 2026-12-04.
- [S18: Get started with your dot][S18], accessed 2026-12-04.
- [S19: Safety and security in dots][S19], accessed 2026-12-04.

Local sources read on 2026-12-04, with no edits or account verification:

- L1: [Shared global instructions](~/.agents/AGENTS.md).
- L2: [T3 threads skill](~/.agents/skills/t3-threads/SKILL.md).
- L3: [Inbox skill](~/.agents/skills/inbox/SKILL.md).
- L4: [Windows LAN SSH skill](~/.agents/skills/windows-lan-ssh/SKILL.md).
- L5: [Life OS root instructions](~/repos/personal/life-os/AGENTS.md). Only this file was read; no vault sync or deeper personal-context search was performed.

Next action, if the user wants a trial: check dots access in the personal Plus workspace. No integration or adoption has been authorized by this research.
