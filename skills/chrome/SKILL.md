---
name: chrome
description: Debug UI with chrome-cli via CDP. Use when visually verifying changes, taking screenshots, inspecting DOM, console errors, failed requests, or browser automation.
---

# UI Debugging with chrome-cli

Use `chrome-cli --help` and `chrome-cli <command> --help` for commands and flags.

For a session, capture the ID from `s=$(chrome-cli launch --url http://localhost:3000)` and pass `-s "$s"` to subsequent commands. Run `chrome-cli kill -s "$s"` when finished.

- Use a snapshot uid when a role and name match multiple elements.
- Find matching uids in the ambiguous-target error.
- Actions wait for navigation, network idle, and a quiet DOM unless `--no-wait` is set.
- Dialogs are accepted automatically and their text appears in the action output.
- Start the dev server and navigate without polling: `navigate` retries refused connections until its timeout.
- Screenshots print paths that can be read for visual verification.
- On Linux, `kill-all --include-orphans` stops all chrome-cli daemons and browsers for the current user, including other agents' sessions.
