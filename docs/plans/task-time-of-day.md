# Task time of day in Neovim

> **Status:** In progress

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

- [ ] Treat `⏰` as a marker boundary in `task_utils`
- [ ] Conceal and highlight the whole `⏰ YYYY-MM-DD HH:MM` value
- [ ] Add a task snippet with a time of day

## Agent decisions

_None yet._
