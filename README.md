<p align="center">
  <img src="assets/logo-badge.svg" width="128" alt="redesign-ui logo">
</p>

<h1 align="center">redesign-ui</h1>

<p align="center">
  An agent skill that makes UI code robust, consistent and human-looking.
</p>

<p align="center">
  <a href="LICENSE"><img alt="MIT license" src="https://img.shields.io/badge/license-MIT-black"></a>
  <img alt="works with Claude Code, Codex, OpenCode, Antigravity" src="https://img.shields.io/badge/works%20with-Claude%20Code%20%C2%B7%20Codex%20%C2%B7%20OpenCode%20%C2%B7%20Antigravity-black">
</p>

---

An agent skill that audits and fixes UI code so it doesn't break at different window sizes and aspect ratios, keeps text inside buttons and containers, enforces one spacing/type/color system, and replaces common AI-generated UI patterns with human-style code.

Works with any coding agent that reads `SKILL.md` skills: Claude Code, Codex, OpenCode, Antigravity, and others.

## What it does

- **Layout that doesn't break**: tested at 4:3, 16:9, 16:10 and 21:9, at the app's minimum size, and at 150% zoom.
- **Text stays inside borders**: rules for button labels, long paths and model names, tabs, tables and tooltips.
- **One design system**: spacing, type, radius, color and z-index tokens instead of magic numbers.
- **AI-pattern detector**: finds purple gradients, emoji icons, identical card grids, all-caps eyebrows, ambient animation and filler copy, and replaces them.
- **Verifies its work**: grep checks plus a Playwright script that flags overflow, overlap, clipped text and tiny click targets.
- Covers web, Electron/Tauri, Tkinter and Qt.

## Install (humans)

### Option A: script (macOS / Linux)

```bash
git clone https://github.com/N1XNAC/redesign-ui.git
cd redesign-ui

# install into the current project for every supported agent
./install.sh --project-dir /path/to/your/project

# or one agent only
./install.sh --agent claude --project-dir /path/to/your/project

# or for all your projects (your home directory)
./install.sh --agent claude --global
```

Run `./install.sh --help` for all options. Remove it with the same command plus `--uninstall`.

### Option B: script (Windows PowerShell)

```powershell
git clone https://github.com/N1XNAC/redesign-ui.git
cd redesign-ui
.\install.ps1 -ProjectDir C:\path\to\your\project
.\install.ps1 -Agent claude -Global
```

### Option C: copy it by hand

Copy the folder `skills/redesign-ui/` (the whole folder, not only `SKILL.md`) into your agent's skills directory:

| Agent | Project folder | Global folder |
|---|---|---|
| Claude Code | `.claude/skills/` | `~/.claude/skills/` |
| OpenCode | `.opencode/skills/` | `~/.config/opencode/skills/` |
| Codex | `.codex/skills/` | `~/.codex/skills/` |
| Antigravity | `.agent/skills/` | `~/.gemini/antigravity/skills/` |

The result must look like `<skills folder>/redesign-ui/SKILL.md`.

> These agents change quickly. If your tool doesn't find the skill, check its documentation for the current skills directory and copy the folder there.

### Option D: ask your agent to install it

Paste this into your agent:

```
Install the redesign-ui skill from https://github.com/N1XNAC/redesign-ui
Follow INSTALL.md in that repository exactly. Ask me whether I want a project or global install before copying anything.
```

### If your agent has no skills support

Add one line to its instructions file (`AGENTS.md`, `CLAUDE.md`, `GEMINI.md`, or your editor's rules file):

```
For any UI work (layout, styling, redesign, bug fixes), first read skills/redesign-ui/SKILL.md and follow it.
```

## Use it

Restart your agent session after installing, then try:

- `Use redesign-ui to audit and fix the UI in this project.`
- `The chat panel overlaps the sidebar when I shrink the window. Fix it with redesign-ui.`
- `Make this look like an Apple app, not an AI template. Use redesign-ui.`

Most agents will also pick it up on their own when you mention broken layouts, overflow, clipped text, or "AI-looking" UI.

Check that it's installed by asking: `Which skills do you have?` You should see `redesign-ui`.

## Customize

Open `skills/redesign-ui/SKILL.md` and edit section 1 (tokens): spacing scale, font sizes, radii and colors. Keep the `name:` line equal to the folder name. Run `bash scripts/validate.sh` after editing.

## Troubleshooting

| Problem | Fix |
|---|---|
| Agent doesn't list the skill | Restart the session; check the path in the table above; make sure the file is `redesign-ui/SKILL.md` |
| Skill listed but never used | Name it in your request: "use redesign-ui" |
| Validation fails | `name:` must equal the folder name, and the file must start with `---` on line 1 |
| Playwright script fails | `npm i -D playwright && npx playwright install chromium` |

## Repository layout

```
skills/redesign-ui/SKILL.md   the skill
install.sh / install.ps1      installers
scripts/validate.sh           checks the skill file is well-formed
INSTALL.md                    install steps written for AI agents
assets/logo.svg               logo mark
assets/logo-badge.svg         logo on a light card, used in this README
```

## License

MIT. See `LICENSE`.
