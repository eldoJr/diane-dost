# Commands Best Practice

![Last Updated](https://img.shields.io/badge/Last_Updated-Nov%2018%2C%202026%2011%3A05%20AM%20PKT-white?style=flat&labelColor=555) ![Version](https://img.shields.io/badge/Claude_Code-v2.1.327-blue?style=flat&labelColor=555)<br>
[![Implemented](https://img.shields.io/badge/Implemented-2ea44f?style=flat)](../implementation/claude-commands-implementation.md)

Claude Code commands — frontmatter fields and official built-in slash commands.

<table width="100%">
<tr>
<td><a href="../">← Back to Claude Code Best Practice</a></td>
<td align="right"><img src="../!/claude-jumping.svg" alt="Claude" width="60" /></td>
</tr>
</table>

---

## Frontmatter Fields (20)

| Field | Type | Required | Description |
|-------|------|----------|-------------|
| `name` | string | No | Command name shown in the `/` menu. Defaults to the directory name |
| `description` | string | Recommended | What the command does. Shown in autocomplete and used by Claude for auto-discovery. If omitted, uses the first non-empty line of the markdown content. Put the key use case first: the combined `description` and `when_to_use` text is truncated at 1,536 characters in the listing |
| `when_to_use` | string | No | Additional context for when Claude should invoke the command — trigger phrases or example requests. Appended to `description` in the listing and counts toward the 1,536-character cap |
| `argument-hint` | string | No | Hint shown during autocomplete to indicate expected arguments (e.g., `[issue-number]`, `[filename] [format]`) |
| `arguments` | string/list | No | Named positional arguments for `$name` substitution in command content. Accepts a space-separated string or YAML list — names map to argument positions in order |
| `disable-model-invocation` | boolean | No | Set `true` to prevent Claude from automatically invoking this command. Also prevents preloading into subagents and from running when a session-scoped scheduled task fires with the skill as its prompt. Default: `false` |
| `user-invocable` | boolean | No | Set `false` to hide from the `/` menu — command becomes background knowledge only. Claude Code also won't run it when you type `/name`. Default: `true` |
| `paths` | string/list | No | Glob patterns that limit when this skill is activated. Accepts a comma-separated string or a YAML list. When set, Claude loads the skill automatically only when working with files matching the patterns. Patterns are relative to Claude's current working directory, and files outside that directory don't match |
| `allowed-tools` | string/list | No | Tools Claude can use without asking permission during the turn that invokes this command. The grant clears when you send your next message. Accepts a space- or comma-separated string, or a YAML list |
| `disallowed-tools` | string/list | No | Tools removed from Claude's available pool while this command is active. Use for autonomous skills that should never call certain tools. Accepts a space- or comma-separated string, or a YAML list. The restriction clears when you send your next message. Can't remove `EndConversation` while any other tool remains |
| `model` | string | No | Model to use when this command runs (e.g., `haiku`, `sonnet`, `opus`). Applies for the current turn only; the session model resumes on your next message. Accepts the same values as `/model`, or `inherit` to keep the active model |
| `effort` | string | No | Effort level when this skill is active. Overrides the session effort level. Options: `low`, `medium`, `high`, `xhigh`, `max`; available levels depend on the model |
| `context` | string | No | Set to `fork` to run in a forked subagent context |
| `agent` | string | No | Which subagent type to use when `context: fork` is set (default: `general-purpose`) |
| `background` | boolean | No | Only applies with `context: fork`. Set to `false` to wait for the forked subagent's result in the turn that invoked the skill, instead of running it in the background. Default: `true`. Requires Claude Code v2.1.218 or later |
| `shell` | string | No | Shell for `` !`command` `` blocks — accepts `bash` (default) or `powershell`. The PowerShell tool is on by default on Windows without Git Bash, and on Windows with Git Bash for claude.ai and Console accounts; `CLAUDE_CODE_USE_POWERSHELL_TOOL=1` is needed on Bedrock, Agent Platform, Foundry, and on macOS, Linux, and WSL |
| `metadata` | object | No | Free-form YAML map for your own key-value data read from `SKILL.md` by your own tooling. Claude Code doesn't act on its contents and drops a value that isn't a map. Do not reuse reserved field names such as `paths` as keys |
| `license` | string | No | License covering the skill per the [Agent Skills](https://agentskills.io) spec. Claude Code accepts the field but does not act on it |
| `compatibility` | string | No | Environment requirements for the skill per the [Agent Skills](https://agentskills.io) spec, such as intended products or system prerequisites. Accepts up to 500 characters. Claude Code accepts the field but does not act on it |
| `hooks` | object | No | Hooks that Claude Code registers when the skill is invoked and keeps running for the rest of the session |

---

## Official Commands (53+)

| # | Command | Tag | Description |
|---|---------|-----|-------------|
| 1 | `/design consent`, `/design revoke` | ![Auth](https://img.shields.io/badge/Auth-2980B9?style=flat) | Grant Claude access to Claude Design (claude.ai/design), or withdraw it |
| 2 | `/design-login` | ![Auth](https://img.shields.io/badge/Auth-2980B9?style=flat) | Authorize design-system access for `/design-sync` with your claude.ai account |
| 3 | `/login` | ![Auth](https://img.shields.io/badge/Auth-2980B9?style=flat) | Sign in to your Anthropic account |
| 4 | `/logout` | ![Auth](https://img.shields.io/badge/Auth-2980B9?style=flat) | Sign out from your Anthropic account |
| 5 | `/setup-bedrock` | ![Auth](https://img.shields.io/badge/Auth-2980B9?style=flat) | Configure Amazon Bedrock authentication, region, and model pins |
| 6 | `/setup-vertex` | ![Auth](https://img.shields.io/badge/Auth-2980B9?style=flat) | Configure Google Cloud's Agent Platform authentication, project, region, and model pins |
| 7 | `/upgrade` | ![Auth](https://img.shields.io/badge/Auth-2980B9?style=flat) | Open the upgrade page in your browser to switch to a higher plan tier |
| 8 | `/auto-mode-setup` | ![Config](https://img.shields.io/badge/Config-F39C12?style=flat) | Draft `autoMode.environment` entries from your project and recent sessions |
| 9 | `/color [color\|default]` | ![Config](https://img.shields.io/badge/Config-F39C12?style=flat) | Set the prompt bar color for the current session |
| 10 | `/config [key=value ...]` | ![Config](https://img.shields.io/badge/Config-F39C12?style=flat) | Open the Settings interface or adjust settings directly |
| 11 | `/focus` | ![Config](https://img.shields.io/badge/Config-F39C12?style=flat) | Toggle the focus view |
| 12 | `/import [codex\|gemini\|cursor] [--dry-run] [--yes]` | ![Config](https://img.shields.io/badge/Config-F39C12?style=flat) | Bring configuration from other coding agents |
| 13 | `/keybindings` | ![Config](https://img.shields.io/badge/Config-F39C12?style=flat) | Open your keyboard shortcuts file |
| 14 | `/output-style [style]` | ![Config](https://img.shields.io/badge/Config-F39C12?style=flat) | List output styles or switch to one |
| 15 | `/permissions` | ![Config](https://img.shields.io/badge/Config-F39C12?style=flat) | Manage allow, ask, and deny rules for tool permissions |
| 16 | `/powerup` | ![Config](https://img.shields.io/badge/Config-F39C12?style=flat) | Discover Claude Code features through quick interactive lessons |
| 17 | `/privacy-settings` | ![Config](https://img.shields.io/badge/Config-F39C12?style=flat) | View and update your privacy settings |
| 18 | `/radio` | ![Config](https://img.shields.io/badge/Config-F39C12?style=flat) | Open Claude FM lo-fi radio in your browser |
| 19 | `/sandbox` | ![Config](https://img.shields.io/badge/Config-F39C12?style=flat) | Toggle sandbox mode |
| 20 | `/scroll-speed` | ![Config](https://img.shields.io/badge/Config-F39C12?style=flat) | Adjust mouse wheel scroll speed interactively |
| 21 | `/statusline` | ![Config](https://img.shields.io/badge/Config-F39C12?style=flat) | Configure Claude Code's status line |
| 22 | `/stickers` | ![Config](https://img.shields.io/badge/Config-F39C12?style=flat) | Check Claude Code sticker availability |
| 23 | `/terminal-setup` | ![Config](https://img.shields.io/badge/Config-F39C12?style=flat) | Install a Shift+Enter keybinding for various terminals |
| 24 | `/theme` | ![Config](https://img.shields.io/badge/Config-F39C12?style=flat) | Change the color theme |
| 25 | `/tui [default\|fullscreen]` | ![Config](https://img.shields.io/badge/Config-F39C12?style=flat) | Set the terminal UI renderer |
| 26 | `/voice [hold\|tap\|off]` | ![Config](https://img.shields.io/badge/Config-F39C12?style=flat) | Toggle voice dictation |
| 27 | `/autocompact [auto\|<tokens>]` | ![Context](https://img.shields.io/badge/Context-8E44AD?style=flat) | Set the auto-compact window |
| 28 | `/context [all]` | ![Context](https://img.shields.io/badge/Context-8E44AD?style=flat) | Visualize current context usage |
| 29 | `/cost` | ![Context](https://img.shields.io/badge/Context-8E44AD?style=flat) | Alias for `/usage` |
| 30 | `/insights` | ![Context](https://img.shields.io/badge/Context-8E44AD?style=flat) | Generate an HTML report analyzing Claude Code sessions |
| 31 | `/rate-limit-options` | ![Context](https://img.shields.io/badge/Context-8E44AD?style=flat) | Show ways to keep working when a usage limit blocks a request |
| 32 | `/stats` | ![Context](https://img.shields.io/badge/Context-8E44AD?style=flat) | Alias for `/usage`. Opens on the Stats tab |
| 33 | `/status` | ![Context](https://img.shields.io/badge/Context-8E44AD?style=flat) | Open the Settings interface on the Status tab |
| 34 | `/usage` | ![Context](https://img.shields.io/badge/Context-8E44AD?style=flat) | Show session cost, plan usage limits, and activity stats |
| 35 | `/usage-credits` | ![Context](https://img.shields.io/badge/Context-8E44AD?style=flat) | Configure usage credits or request them from your admin |
| 36 | `/bug [report]` | ![Debug](https://img.shields.io/badge/Debug-E74C3C?style=flat) | Report a bug or share your conversation |
| 37 | `/feedback [report]` | ![Debug](https://img.shields.io/badge/Debug-E74C3C?style=flat) | Send product feedback about Claude Code |
| 38 | `/heapdump` | ![Debug](https://img.shields.io/badge/Debug-E74C3C?style=flat) | Write a JavaScript heap snapshot for diagnosing high memory usage |
| 39 | `/help` | ![Debug](https://img.shields.io/badge/Debug-E74C3C?style=flat) | Show help and available commands |
| 40 | `/release-notes` | ![Debug](https://img.shields.io/badge/Debug-E74C3C?style=flat) | View the changelog in an interactive version picker |
| 41 | `/tasks` | ![Debug](https://img.shields.io/badge/Debug-E74C3C?style=flat) | View and manage background work in the current session |
| 42 | `/copy [N]` | ![Export](https://img.shields.io/badge/Export-7F8C8D?style=flat) | Copy the last assistant response to clipboard |
| 43 | `/export [filename]` | ![Export](https://img.shields.io/badge/Export-7F8C8D?style=flat) | Export the current conversation as plain text |
| 44 | `/agents` | ![Extensions](https://img.shields.io/badge/Extensions-16A085?style=flat) | Print a reminder to ask Claude to create or manage subagents |
| 45 | `/chrome` | ![Extensions](https://img.shields.io/badge/Extensions-16A085?style=flat) | Configure Claude in Chrome settings |
| 46 | `/hooks` | ![Extensions](https://img.shields.io/badge/Extensions-16A085?style=flat) | View hook configurations |
| 47 | `/ide` | ![Extensions](https://img.shields.io/badge/Extensions-16A085?style=flat) | Manage IDE integrations and show status |
| 48 | `/mcp [reconnect (<server>\|all)\|enable\|disable [<server>\|all]]` | ![Extensions](https://img.shields.io/badge/Extensions-16A085?style=flat) | Manage MCP server connections and OAuth authentication |
| 49 | `/plugin [subcommand]` | ![Extensions](https://img.shields.io/badge/Extensions-16A085?style=flat) | Manage Claude Code plugins |
| 50 | `/reload-plugins [--force]` | ![Extensions](https://img.shields.io/badge/Extensions-16A085?style=flat) | Reload all active plugins to apply pending changes |
| 51 | `/reload-skills` | ![Extensions](https://img.shields.io/badge/Extensions-16A085?style=flat) | Re-scan skill and command directories |
| 52 | `/skill-doctor` | ![Extensions](https://img.shields.io/badge/Extensions-16A085?style=flat) | Show what each of your skills costs in context |
| 53 | `/skills` | ![Extensions](https://img.shields.io/badge/Extensions-16A085?style=flat) | List available skills |
| 54 | `/bug [report]` | ![Debug](https://img.shields.io/badge/Debug-E74C3C?style=flat) | Report a bug or share your conversation |
| 55 | `/feedback [report]` | ![Debug](https://img.shields.io/badge/Debug-E74C3C?style=flat) | Send product feedback about Claude Code |