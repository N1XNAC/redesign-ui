# Publish this repo with an agent

Paste the block below into a coding agent (Claude Code, Codex, OpenCode, Antigravity, or similar) that has `git` and the GitHub CLI (`gh`) installed and authenticated.

```
Publish this repository to GitHub. Follow these steps in order.

1. Verify the repo is valid: run `bash scripts/validate.sh`. It must print OK. If it does not, stop and report the error.
2. Check `git status`. Commit any uncommitted work with a clear message. Do not commit screenshots, node_modules or secrets.
3. Replace every `N1XNAC` placeholder in README.md and this file with the authenticated GitHub username (`gh api user --jq .login`).
4. Create the repository as public:
   gh repo create redesign-ui --public --source=. --remote=origin --push
   If origin already exists, push with `git push -u origin HEAD`.
5. Set the description and topics so people can find it:
   gh repo edit --description "Agent skill that audits and fixes UI code: responsive layout, text containment, design tokens, AI-pattern removal." --add-topic ai-agents --add-topic claude-code --add-topic codex --add-topic opencode --add-topic design-system --add-topic ui --add-topic accessibility
6. Report the repository URL, the branch pushed, and the result of `gh repo view --json name,visibility,url`.
7. Do not claim success unless step 6 succeeded.
```

After pushing, upload `assets/logo-badge.svg` as the repository social preview under **Settings → General → Social preview** if you want a branded link card.
