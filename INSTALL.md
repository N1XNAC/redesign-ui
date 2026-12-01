# Install instructions for AI agents

You are an AI coding agent asked to install the `redesign-ui` skill. Follow these steps in order. Do not skip verification.

## Constraints

- Do not edit `skills/redesign-ui/SKILL.md` while installing.
- Do not use `sudo`, change global settings, or write outside the target skills directory.
- The only network action allowed is `git clone` of this repository, if you are not already inside it.
- If any step fails, stop and tell the user what failed. Do not work around it.

## Steps

1. **Get the files.** If you are not inside this repository, clone it into a temporary directory. Confirm `skills/redesign-ui/SKILL.md` exists.
2. **Validate.** Run `bash scripts/validate.sh`. It must print `OK`. (On Windows without bash, check by hand: line 1 is `---`, `name: redesign-ui`, description present and under 1024 characters.)
3. **Ask the user** two things, in one message:
   - Which agent(s): Claude Code, OpenCode, Codex, Antigravity, or all.
   - Scope: this project only, or global (all projects).
4. **Install.** Preferred: run `./install.sh --agent <agent> [--global] [--project-dir <dir>]` (macOS/Linux) or `.\install.ps1 -Agent <agent> [-Global] [-ProjectDir <dir>]` (Windows).
   Manual alternative: copy the whole folder `skills/redesign-ui/` to the matching directory:

   | Agent | Project | Global |
   |---|---|---|
   | Claude Code | `.claude/skills/` | `~/.claude/skills/` |
   | OpenCode | `.opencode/skills/` | `~/.config/opencode/skills/` |
   | Codex | `.codex/skills/` | `~/.codex/skills/` |
   | Antigravity | `.agent/skills/` | `~/.gemini/antigravity/skills/` |

   If your own documentation lists a different skills directory than this table, use yours and tell the user.
5. **Verify.** Confirm `<skills dir>/redesign-ui/SKILL.md` exists, starts with `---`, and its `name:` equals `redesign-ui`.
6. **Report.** Tell the user exactly which paths were written, and that the session must be restarted (or skills reloaded) before the skill becomes active. Do not claim the skill is active until it has been loaded.

## If skills are not supported

Add this line to the project's instructions file (`AGENTS.md`, `CLAUDE.md`, `GEMINI.md`, or the editor's rules file), creating it only if the user agrees:

```
For any UI work (layout, styling, redesign, bug fixes), first read skills/redesign-ui/SKILL.md and follow it.
```

If the repository is not present in the project, copy `skills/redesign-ui/` into the project first so the path in that line is valid.

## Uninstall

Run the install script with `--uninstall` (or `-Uninstall`), or delete the `redesign-ui` folder from the skills directory you used.
