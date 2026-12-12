# Automation (work continues even when a chat limit ends)

What is real:
- GitHub Actions can run on a schedule (cron) for free on public repos and with limits on private ones.
- `.github/workflows/godot-check.yml` (already added) checks the project on every push and tells you about errors.
- `TASKS.md` is the memory: any new AI session (Claude Code, or this chat) reads it and continues from the first unchecked task.

Optional (needs your own paid API key, so check the cost first): a scheduled workflow that runs Claude Code on the repo
using the official `anthropics/claude-code-action` and a repository secret `ANTHROPIC_API_KEY`.
Template (verify inputs against the action's current README before using; keep it disabled until you add the key):

```yaml
# .github/workflows/daily-claude.yml.disabled
name: Daily progress
on:
  schedule:
    - cron: "0 6 * * *"   # every day 06:00 UTC
  workflow_dispatch:
permissions:
  contents: write
  pull-requests: write
jobs:
  work:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: anthropics/claude-code-action@v1
        with:
          anthropic_api_key: ${{ secrets.ANTHROPIC_API_KEY }}
          prompt: |
            Read CLAUDE.md and TASKS.md. Do ONLY the first unchecked task, keep changes small,
            tick it, add a Log line, and open a pull request.
```

A chat session cannot set its own timer. This repo setup is how work resumes.
