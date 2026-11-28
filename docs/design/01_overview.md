# 1. Overview

This chapter says what the tool is for, where it runs, which account it touches
and what permissions it needs. Every later chapter builds on these limits.

## Goal

Contacts that belong to no group are an inbox. The tool walks them one at a
time in the terminal, shows each card, and files it into one of my existing
lists (iCloud groups). Re-running it picks up whatever has piled up since.

## Platform decision

- macOS 13 or later, a single command-line binary with no runtime dependencies.
  Reason: the only reliable way to read and write iCloud contact groups is the
  system Contacts framework.
- A rebuild must keep every behaviour below. It may change the language, the
  internal structure and how the terminal is driven.

## Scope

- Only the iCloud (CardDAV) account is read or written. Google, Exchange and
  "On My Mac" accounts are ignored: macOS cannot reliably edit their groups.
- Account choice, in order:
  1. `--container <id>` (accepted anywhere on the line) picks that account; an
     unknown id is an error that lists every account.
  1. Exactly one CardDAV account: use it.
  1. Several: use the one whose name contains "icloud" (any case).
  1. Otherwise error: "Multiple CardDAV containers found; pass --container <id>
     to choose", with the list of CardDAV accounts.
  1. None: error "No iCloud (CardDAV) container found", listing accounts.
- Accounts are listed one per line as `[type] "name"  identifier`.
- Contacts are read as separate records, never merged across linked accounts,
  because a merged record has no identifier that can be written.

## Permissions

- Contacts access is granted to the terminal app, not the binary. The first run
  asks for it and waits for the answer.
- If access is denied or restricted, the error explains the real fix: switch
  the terminal on under System Settings, Privacy & Security, Contacts, or run
  `tccutil reset AddressBook`.
- Writes to note-bearing cards go through Contacts.app (see
  [Writes and note-bearing cards](05_writes.md)), so the terminal also needs
  Automation permission for Contacts.

______________________________________________________________________

[Back to contents](README.md) · [Next: Commands](02_commands.md)
