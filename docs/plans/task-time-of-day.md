# Task time of day in Neovim

> **Status:** Implemented

## Goal

Teach the Neovim side about the `⏰ YYYY-MM-DD HH:MM` marker added to taskdash:
conceal the whole value alongside the other date markers, and give the task
snippet a way to type one.

## Scope

In scope:
- `⏰` counted as a marker boundary by `task_utils.parse_task`
- The datetime concealed, and highlighted, as one unit
- A snippet for a task carrying a time

Out of scope:
- Parsing into `time`/`time_minutes`, the `set_time` action and the agenda sort
  (those live in taskdash.nvim and landed there)
- Start/stop timers and reminders (later PRs)

## Tasks

- [x] Treat `⏰` as a marker boundary in `task_utils`
- [x] Conceal and highlight the whole `⏰ YYYY-MM-DD HH:MM` value
- [x] Add a task snippet with a time of day

## Agent decisions

- `⏰` is matched as one unit (`TIME_PATTERN`, a module constant) in both repos, so a bare date after the marker is never read as a time.
- `find_date_ranges` gains a separate loop for `⏰` rather than a flag on the existing one; the existing loop is per-symbol and date-only, and folding a datetime case into it would have made the common path harder to read.
- The snippet is `tt`, following the existing `task` / `td` naming rather than inventing a new scheme.
- Snippet expansion is not verified by a test: the file requires the real config's `fmta`/`get_visual` helpers, which `-u NONE` does not provide. Only syntax is checked. Flagged rather than claimed as working.
- The dashboard and markdown keymaps (`st`, `<leader>mt`) are wired here rather than in taskdash.nvim, since this repo owns the plugin config. Added after the plan was implemented; the action had no caller without them.
