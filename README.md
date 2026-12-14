# claude-do-task

A [Claude Code](https://code.claude.com/docs/en/overview) skill for scoped, verified task execution.

Type `/do-task` followed by a request. The skill tells Claude to read the whole request, respect exact limits, act when you ask for action, and check the result before calling it done.

```text
/do-task Fix the failing date test in src/dates.js. Change only that file, then run the tests and tell me the result.
```

You choose when it runs. The skill sets `disable-model-invocation: true`, so Claude doesn't start it by itself.

**What it doesn't do:** the skill is guidance, not enforcement. It shapes how Claude behaves, and Claude can still make mistakes, so review the diff. It grants no permissions: Claude Code's normal permission prompts, modes, and rules still apply.

## Prerequisites

- [Claude Code](https://code.claude.com/docs/en/setup), installed and signed in
- Git, only if you install from a clone
- Node.js, only if you want to run the [smoke tests](docs/smoke-tests.md)

## Install

### One command

Run this in a terminal to install the skill for every project on this machine.

Windows PowerShell:

```powershell
irm https://raw.githubusercontent.com/cbevss/claude-do-task/main/install.ps1 | iex
```

macOS/Linux:

```bash
curl -fsSL https://raw.githubusercontent.com/cbevss/claude-do-task/main/install.sh | bash
```

This covers Claude Code in the terminal and the Code tab in the Claude desktop app, because both read the same skills folder on your computer. Chat and Cowork don't read that folder. They use the skills saved to your Claude account.

The command downloads a script and runs it, so you may want to read [`install.ps1`](install.ps1) or [`install.sh`](install.sh) first. The script writes only to the `do-task` skill folder, and it backs up a `SKILL.md` that differs from the new one. It doesn't add the [standing instructions](#optional-standing-instructions).

### From a clone

Use this if you want to read the files first or install the skill in a single project. Clone the repo and stay in its folder for the commands below:

```text
git clone https://github.com/cbevss/claude-do-task.git
cd claude-do-task
```

To try the skill without installing it, start `claude` in this folder. The repo's own copy loads there.

#### Global: every project on this machine

The commands use `CLAUDE_CONFIG_DIR` if you set it, and `~/.claude` otherwise. An existing `SKILL.md` is backed up next to the new one.

Windows PowerShell:

```powershell
$config = if ($env:CLAUDE_CONFIG_DIR) { $env:CLAUDE_CONFIG_DIR } else { Join-Path $HOME ".claude" }
$dest = Join-Path $config "skills\do-task"
New-Item -ItemType Directory -Force $dest | Out-Null
if (Test-Path "$dest\SKILL.md") { Copy-Item "$dest\SKILL.md" "$dest\SKILL.md.$(Get-Date -Format yyyyMMddHHmmss).bak" }
Copy-Item ".claude\skills\do-task\SKILL.md" "$dest\SKILL.md"
```

macOS/Linux:

```bash
dest="${CLAUDE_CONFIG_DIR:-$HOME/.claude}/skills/do-task"
mkdir -p "$dest"
if [ -f "$dest/SKILL.md" ]; then cp "$dest/SKILL.md" "$dest/SKILL.md.$(date +%Y%m%d%H%M%S).bak"; fi
cp .claude/skills/do-task/SKILL.md "$dest/SKILL.md"
```

#### Per project: one repository

Change the first line to your project's path. Commit the new file in that project if you want your team to have it.

Windows PowerShell:

```powershell
$project = "C:\path\to\your-project"
$dest = Join-Path $project ".claude\skills\do-task"
New-Item -ItemType Directory -Force $dest | Out-Null
if (Test-Path "$dest\SKILL.md") { Copy-Item "$dest\SKILL.md" "$dest\SKILL.md.$(Get-Date -Format yyyyMMddHHmmss).bak" }
Copy-Item ".claude\skills\do-task\SKILL.md" "$dest\SKILL.md"
```

macOS/Linux:

```bash
project="/path/to/your-project"
dest="$project/.claude/skills/do-task"
mkdir -p "$dest"
if [ -f "$dest/SKILL.md" ]; then cp "$dest/SKILL.md" "$dest/SKILL.md.$(date +%Y%m%d%H%M%S).bak"; fi
cp .claude/skills/do-task/SKILL.md "$dest/SKILL.md"
```

If both copies exist, `/do-task` runs the global one.

## Use it

| You type | What should happen |
| :- | :- |
| `/do-task Rename the "Sign in" button to "Log in" in Header.jsx. Keep everything else as it is.` | One label changes. Other "Sign in" text is left alone and may be mentioned. |
| `/do-task Plan only: how would you split utils.js into smaller modules?` | You get a plan. No files change. |
| `/do-task List the routes in server.js. Output only a JSON array of paths.` | The reply is the JSON array and nothing else. |
| `/do-task Add input validation to the signup handler and run the tests.` | The change is made, the tests run, and failures are reported as failures. |
| `/do-task` | Continues the active task if its goal is clear. Otherwise Claude asks what you want done. |

Corrections go in a normal follow-up message, such as "The limit should be 50, not 100." Claude should fix that point and keep your earlier constraints.

## Optional: standing instructions

`/do-task` applies when you type it. To give everyday requests the same defaults, add a short section to your user-level `CLAUDE.md`. Read that file first. If it already covers some of these points, merge them by hand instead.

These commands skip the change if the section is already there, so they are safe to repeat.

Windows PowerShell:

```powershell
$config = if ($env:CLAUDE_CONFIG_DIR) { $env:CLAUDE_CONFIG_DIR } else { Join-Path $HOME ".claude" }
$file = Join-Path $config "CLAUDE.md"
$section = @'


## Do task defaults

- Read the whole request first; treat file limits, output formats, and words like "only," "exactly," "keep," and "preserve" as requirements.
- When I ask for a change, make it in the same turn; when I ask for an explanation, review, or plan only, give me that and change nothing.
- Make ordinary, reversible decisions yourself and state the assumptions that matter; ask only when the answer materially changes the result.
- Apply my corrections within the original scope and keep every earlier requirement that still fits.
- Before saying it's done, check the result and diff against the request, run the relevant checks, and report what passed, failed, or wasn't verified.

'@
if ((Test-Path $file) -and (Select-String -Path $file -Pattern '^## Do task defaults' -Quiet)) { "Already present; nothing changed." } else { New-Item -ItemType Directory -Force $config | Out-Null; [IO.File]::AppendAllText($file, $section) }
```

macOS/Linux:

```bash
config="${CLAUDE_CONFIG_DIR:-$HOME/.claude}"
mkdir -p "$config"
if grep -qs '^## Do task defaults' "$config/CLAUDE.md"; then
  echo "Already present; nothing changed."
else
  cat >> "$config/CLAUDE.md" <<'SECTION'


## Do task defaults

- Read the whole request first; treat file limits, output formats, and words like "only," "exactly," "keep," and "preserve" as requirements.
- When I ask for a change, make it in the same turn; when I ask for an explanation, review, or plan only, give me that and change nothing.
- Make ordinary, reversible decisions yourself and state the assumptions that matter; ask only when the answer materially changes the result.
- Apply my corrections within the original scope and keep every earlier requirement that still fits.
- Before saying it's done, check the result and diff against the request, run the relevant checks, and report what passed, failed, or wasn't verified.
SECTION
fi
```

## Update

Run the one-command install again. If nothing has changed, it says so and leaves the file alone.

If you installed from a clone, pull the latest version there, then run the same install commands again:

```text
git pull
```

Backups are saved next to `SKILL.md`. Delete the `.bak` files when you no longer need them.

## Uninstall

These commands delete the global skill folder, including any `.bak` files in it. For a per-project install, delete `.claude/skills/do-task` in that project instead.

Windows PowerShell:

```powershell
$config = if ($env:CLAUDE_CONFIG_DIR) { $env:CLAUDE_CONFIG_DIR } else { Join-Path $HOME ".claude" }
Remove-Item -Recurse -Force (Join-Path $config "skills\do-task")
```

macOS/Linux:

```bash
rm -r "${CLAUDE_CONFIG_DIR:-$HOME/.claude}/skills/do-task"
```

If you added the standing instructions, open your user-level `CLAUDE.md` and delete the `## Do task defaults` section.

## If `/do-task` doesn't appear

1. **Check the path.** The file must be at `skills/do-task/SKILL.md` inside your Claude config folder, or `.claude/skills/do-task/SKILL.md` inside the project. Watch for an extra nested folder or a `SKILL.md.txt` file.
2. **Check the config folder.** If `CLAUDE_CONFIG_DIR` is set, Claude Code reads that folder instead of `~/.claude`.
3. **Reload.** Run `/reload-skills`, or start a new session.
4. **Look in the right place.** Run `/skills` or type `/do-task` yourself. Asking Claude which skills it has isn't a good test, because manual-only skills aren't in its context.
5. **Check where you started.** A per-project copy loads only for sessions in that project. A global install on your computer isn't available in cloud sessions.
6. **Check the file.** The opening `---` must be the first line. To check the frontmatter, run `claude plugin validate ~/.claude/skills`.

## Contents

- [`.claude/skills/do-task/SKILL.md`](.claude/skills/do-task/SKILL.md): the skill, and its only copy in this repo
- [`install.ps1`](install.ps1) and [`install.sh`](install.sh): the one-command installers
- [`docs/smoke-tests.md`](docs/smoke-tests.md): a small fixture, test prompts, and expected results

## License

[MIT](LICENSE)
