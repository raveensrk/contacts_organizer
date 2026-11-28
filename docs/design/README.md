# contacts-organizer

The design of contacts-organizer: what it does, the rules it keeps, and the
decisions behind them. An agent should be able to rebuild the whole tool from
this file alone, in any language.

## Overview

### Goal

Contacts that belong to no group are an inbox. The tool walks them one at a
time in the terminal, shows each card, and files it into one of my existing
lists (iCloud groups). Re-running it picks up whatever has piled up since.

### Platform decision

- macOS 13 or later, a single command-line binary with no runtime
  dependencies. Reason: the only reliable way to read and write iCloud
  contact groups is the system Contacts framework.
- A rebuild must keep every behaviour below. It may change the language, the
  internal structure and how the terminal is driven.

### Scope

- Only the iCloud (CardDAV) account is read or written. Google, Exchange and
  "On My Mac" accounts are ignored: macOS cannot reliably edit their groups.
- Account choice, in order:
  1. `--container <id>` (accepted anywhere on the line) picks that account;
     an unknown id is an error that lists every account.
  1. Exactly one CardDAV account: use it.
  1. Several: use the one whose name contains "icloud" (any case).
  1. Otherwise error: "Multiple CardDAV containers found; pass --container
     <id> to choose", with the list of CardDAV accounts.
  1. None: error "No iCloud (CardDAV) container found", listing accounts.
- Accounts are listed one per line as `[type] "name"  identifier`.
- Contacts are read as separate records, never merged across linked
  accounts, because a merged record has no identifier that can be written.

### Permissions

- Contacts access is granted to the terminal app, not the binary. The first
  run asks for it and waits for the answer.
- If access is denied or restricted, the error explains the real fix: switch
  the terminal on under System Settings, Privacy & Security, Contacts, or run
  `tccutil reset AddressBook`.
- Writes to note-bearing cards go through Contacts.app (see
  [Writes and note-bearing cards](#writes-and-note-bearing-cards)), so the
  terminal also needs Automation permission for Contacts.

## Commands

| Command        | Does                                                      |
| -------------- | --------------------------------------------------------- |
| (none), triage | Walk unfiled contacts, filing each one                    |
| wishlist       | Walk undecided contacts into Wishlist or No Wishlist      |
| stats          | Counts for the account                                    |
| lists          | Print the list names, one per line                        |
| audit          | Report contacts in more than one list                     |
| doctor         | Diagnose permissions, account detection and date matching |
| help           | Print usage (also `--help`, `-h`)                         |

- An unknown command is an error followed by the usage text.
- Every error prints `error: <message>` on stderr and exits with status 1.
- `help` and `doctor` run before Contacts access is requested.

## Triage

### Which contacts

- A contact is unfiled when it is in no list. Wishlist and No Wishlist do not
  count as lists (see [Effect on existing commands](#effect-on-existing-commands)).
- Nothing unfiled: print "Nothing to triage — every contact in "<account>" is
  in a list." and stop.
- No lists yet: say so and that typing a name at the picker creates the first.
- Banner: `<n> unfiled in "<account>" · ordered by <order>`.

### Order

- Most recently modified first, ties by name (case-insensitive).
- The contacts API has no modification date, so dates are read read-only from
  the AddressBook Core Data stores under
  `~/Library/Application Support/AddressBook` (the main store and every store
  under `Sources/`). Record ids look like `<UUID>:ABPerson`; the UUID half is
  the contact identifier. A contact in several stores keeps its newest date.
- The read must see rows still in the `-wal` file: those are the newest cards.
  So the stores are opened read-only, never "immutable".
- If fewer than half the contacts match a date, the schema is assumed to have
  moved: order by name, and the banner says why ("modification dates
  unavailable" or "only N% of contacts matched the AddressBook store").
- Any failure reading the stores is silent and falls back the same way.

### Card

- A rule line `── <position>/<total> ──…`, then the display name in bold.
- Then job title, department and company joined by commas, if any.
- Then one line per phone, email, URL and postal address (address on one
  line), each with its localized label in lower case (`—` when none), then
  the birthday as `YYYY-MM-DD` (`————` for an unknown year), and
  `(company record)` for organisation cards.
- Display name falls back in order: full name, nickname, company, first
  phone, first email, `(no name)`.
- Notes are never fetched or shown: reading them needs an Apple entitlement
  and makes the whole fetch fail.

### Actions

- File: add to the chosen list, print `→ <list>`, move on.
- Create: when typed text matches no list, enter offers to create it, after a
  `[y/N]` confirmation (anything but `y` is no), so a typo cannot create a
  junk list that syncs to the phone. Wishlist and No Wishlist (any case) are
  refused as new names.
- Skip: nothing is written; the contact comes back next run.
- Undo: only the last assignment. It removes the membership and re-shows that
  contact next. "nothing to undo" otherwise.
- Open: opens `addressbook://<identifier>` in Contacts.app, then re-shows the
  contact.
- Delete: warns that it removes the card from iCloud and every synced device,
  asks `[y/N]`, then deletes. Clears undo if it was the undo target.
- Quit: each write is already saved, so nothing is lost.
- A failed write costs that contact, not the session: print `failed: <reason>`
  and re-show it.
- Two lists with the same name are shown as `<name> [<first 6 chars of id>]`.
- Summary at the end: filed, skipped, deleted (if any), new lists (if any),
  and how many are still unfiled.

## Pickers

### Interactive picker

Used when stdin and stdout are terminals and `CONTACTS_ORGANIZER_SIMPLE` is
not set.

- Shows the options with one highlighted (reverse video) and a key hint.
- Typing filters, ranked exact, then prefix, then substring, all
  case-insensitive, so `work` puts Work above Workshop.
- Up/down (and ctrl-p/ctrl-n) move the highlight, wrapping around.
- With no match, the row says `no match — enter creates "<text>"` (triage
  only).
- Keys: enter, ctrl-s, ctrl-u, ctrl-o, ctrl-d, ctrl-q or esc, as in
  [Actions](#actions).
- Key decoding handles arrow keys in normal and application cursor mode,
  escape sequences split across reads, a lone esc, and partial UTF-8.
- Redraw rules (each fixed a real bug where the frame walked up the screen):
  - The whole frame is one write, wrapped in a synchronized update (DEC
    2026), so nothing flickers.
  - Every row is clipped below the terminal width, so no row wraps.
  - Rows erase only their own tail as rewritten; the block is not blanked
    first.
  - Consecutive frames start on the same screen row.
- The terminal is always restored (echo, cursor, mode) on normal exit, at
  process exit, and on SIGTERM, SIGHUP and SIGQUIT.

### Line picker fallback

Used over a pipe, on a terminal without raw mode, or when
`CONTACTS_ORGANIZER_SIMPLE` is set. Prompt `list > `.

| Input       | Action                                                   |
| ----------- | -------------------------------------------------------- |
| number      | File into that list                                      |
| text        | File into the one matching list; else offer to create    |
| enter       | Skip                                                     |
| `:u`        | Undo                                                     |
| `:o`        | Open in Contacts.app                                     |
| `:d`        | Delete                                                   |
| `:new NAME` | Create a list named NAME, even if it looks like a number |
| `:l`        | Reprint the lists                                        |
| `:q`        | Quit (end of input also quits)                           |
| `:?`        | Help                                                     |

- Several matches list them and ask to narrow down or use the number.
- An out-of-range number or unknown `:` command prints a hint and asks again.

## Writes and note-bearing cards

- Since macOS 13 a card's note sits behind an Apple-granted entitlement. A
  native save touching such a card fails with Cocoa error 134092 (possibly
  wrapped in other errors) and the change never lands.
- On that error the same change (add member, remove member, delete) is made by
  asking Contacts.app through AppleScript (`osascript`). The output then adds
  `(via Contacts.app: this card has a note)`.
- Identifiers embedded in the script are quoted so they cannot break out of
  the string literal.
- During the native attempt stderr is silenced, because the system logs its
  own fault message there and it would land in the picker. Stderr comes back
  even when the save fails.

## Other commands

### stats

- Account name and container id.
- Contacts: total, filed, unfiled.
- Lists with their member counts, names padded to one column.
- The wishlist section (see [Feedback](#feedback)).
- `Triage order: <order>`.
- Other accounts, marked "not touched", in the account-list format.

### lists

Every group name, one per line, or `No lists in "<account>".`

### audit

- "Every filed contact is in exactly one list." when true.
- Otherwise `<n> contact(s) in more than one list:` and one line each,
  `<name>  →  <list>, <list>`, most lists first.

### doctor

Independent sections, so an early failure still lets the rest report:

- AddressBook modification dates: how many keys, two sample keys.
- Contacts: account, container, contact count, two sample identifiers, the
  date match rate (green at 50% or more, red below), list count and up to
  five list names. Errors print in red inside the section.
- Picker self-test: a line picker over red, green, blue that prints what was
  chosen.

## Output style

- Colour (bold, dim, green, yellow, red, reverse) only when stdout is a
  terminal. `NO_COLOR` turns it off; `CLICOLOR_FORCE` other than `0` turns it
  on even when piped.

## Design decisions

- One list per contact: the queue is "contacts in no list", so a filed
  contact lands in exactly one. `audit` catches drift made elsewhere.
- iCloud is the state for every decision; skipped contacts come back by
  design. The only local state is the wishlist ignore list, a preference.
- No dependencies: the config parser reads one key only.
- The README screenshot is made from the program's real output with invented
  names. No real address-book data goes into the repository.

## Wishlist pass for Diwali wishes

### Goal

Decide once, for every iCloud contact, whether they get my Diwali wishes.
Contacts I say yes to go in **Wishlist**; contacts I say no to go in
**No Wishlist**. A later run asks only about contacts not yet decided.

Sending the wishes is out of scope. This feature only builds the list.

### Command

- `contacts-organizer wishlist` walks the undecided contacts.
- `contacts-organizer wishlist --review` walks contacts already in either
  group, so an old choice can be changed.
- `contacts-organizer wishlist --export` prints every contact in Wishlist as
  CSV, see [Export](#export).
- `--review` and `--export` cannot be combined; any other option is an
  error.

### Which contacts

- All contacts in the iCloud account, filed or not.
- A contact is undecided when it is in neither Wishlist nor No Wishlist.
- Other accounts (Google, Exchange, On My Mac) stay ignored, as today.

### Where decisions are kept

- Both choices are iCloud groups named exactly `Wishlist` and `No Wishlist`.
- Created on first use if missing.
- Each choice is saved as it is made; quitting loses nothing.
- No local state file: iCloud stays the only state.
- Decisions are permanent. They are not reset each year.
- Cards that carry a note are filed through Contacts.app, as triage does.

### Banner and walk

- Banner: `<n> undecided in "<account>" · ordered by <order>`.
- Nothing left: "Nothing to decide — every contact in "<account>" is in
  Wishlist or No Wishlist" (adding ", or hidden by the ignore list" when some
  are hidden).
- Review walks Wishlist first, then No Wishlist, each by name. With nobody
  decided it says to run `contacts-organizer wishlist` first.
- Choosing the group a contact is already in prints `already in <group>` and
  moves on. Choosing the other group moves it and prints `(was <group>)`.
- Undo restores the previous group, if any.
- If several groups share a reserved name, use the first and warn to merge
  them in Contacts.app. Creating a missing one prints `created list "<name>"`.

### Picker

- Same arrow-key picker as triage, with two fixed choices: Wishlist and
  No Wishlist.

- Typing filters the two choices; it never creates a new list.

- Triage keys keep their meaning:

  | Key    | Action                                        |
  | ------ | --------------------------------------------- |
  | enter  | File into the highlighted group               |
  | ctrl-s | Skip; asked again next run                    |
  | ctrl-u | Undo the last choice and re-show that contact |
  | ctrl-o | Open the contact in Contacts.app              |
  | ctrl-d | Delete the contact, confirmed separately      |
  | ctrl-q | Quit                                          |

- The numbered line picker fallback works too, for pipes and dumb terminals.

### Order

- Contacts with a WhatsApp chat first, most recent chat first.
- Then contacts with no chat or no phone number, alphabetical.
- Recency comes from wacli's local store, `~/.wacli/wacli.db`, read-only.
- If wacli or its store is missing, warn once and fall back to the triage
  order (most recently modified first).

### Card

Each card shows, besides what triage shows today:

- Last WhatsApp chat, e.g. `last chat 3 days ago`.
- Lists the contact is already in, e.g. `in: Family, Work`.
- WhatsApp name, when it differs from the card name.
- Whether I messaged them around last Diwali: a message sent by me within
  3 days of 20 Oct 2025 (from 17 Oct to the end of 23 Oct, local time).
- In review, `now in <group>`.
- Lines, as `label  value`: `now in`, `in`, `whatsapp` (`last chat <when>` or
  `no chat found`), `wa name`, `diwali`. The WhatsApp lines appear only when
  the store was read. Names compare ignoring case and accents.
- `<when>` is today, yesterday, `N days ago` (under 60), `N months ago`
  (days/30, under 730), else `N years ago` (days/365).

### WhatsApp store

- The store directory is `WACLI_STORE_DIR` when set, else `~/.wacli`.
- Last chat per phone: the later of the chat's own last-message time and its
  newest stored message.
- WhatsApp name: the push name, else the business name.
- The LID-to-phone map is read from `session.db` in the same directory. If
  it is unreadable, warn that `@lid` chats are not matched.
- Group chats, newsletters and status are ignored.
- Warnings start with `whatsapp:`; they go to stderr during `--export` so the
  CSV stays clean.
- Several phones on one card merge: latest chat, first name found, Diwali if
  any.

### Export

- Header `name,phone,whatsapp`, one row per Wishlist contact, by name.
- phone: the first saved number WhatsApp knows, else the first saved number,
  as `+<digits>`; empty if none.
- whatsapp: `yes`, `no`, or `unknown` when the store could not be read.
- Fields holding a comma, quote or line break are quoted, quotes doubled.
- No Wishlist group yet is an error saying to run the walk first.

### Phone matching

- Keep only digits. A leading `+` or `00` means a country code follows;
  drop leading zeros after it.
- Otherwise drop leading trunk zeros; a 10-digit number gets `91` (India)
  in front; a longer one is taken as already carrying its country code.
- Nothing dialable left means no number.
- A JID's user part drops the `@server` and any `:device` suffix.
- Match against wacli's phone JIDs, and against `@lid` JIDs through wacli's
  LID-to-phone map.
- A contact with no match counts as "no chat".

### Effect on existing commands

- Triage: Wishlist and No Wishlist do not count as filing. A contact in
  only those groups is still unfiled.
- Triage picker: hides the two groups.
- `audit`: ignores the two groups when looking for contacts in more than
  one list.
- `stats`: adds counts for Wishlist, No Wishlist and undecided.

### Known risks

- WhatsApp Web history is best effort: the store held 7208 messages on
  2026-11-08. Last chat and last Diwali can be blank for people I did talk
  to.
- Many chats sit under `@lid` JIDs. Those the LID map cannot resolve fall to
  the "no chat" part of the order.
- The store is opened `mode=ro`, which sees the `-wal` file. Only if that
  fails does it fall back to `mode=ro&immutable=1`, which skips the WAL, and
  the walk prints a warning saying so.

## Ignore groups in the wishlist walk

Depends on: [Wishlist pass for Diwali wishes](#wishlist-pass-for-diwali-wishes).

### Goal

I have many groups in Contacts. Some of them hold people I never send
Diwali wishes to. The wishlist walk should not ask about contacts in those
groups.

### Rules

- A contact in any ignored group is hidden from the walk, even when it is
  also in a group that is not ignored.
- Unfiled contacts (in no group) are still asked about.
- Hiding writes nothing to iCloud. Un-ignoring a group brings its contacts
  back as undecided.
- Only the walk is affected. `wishlist --review` and `wishlist --export`
  still show everyone already in Wishlist or No Wishlist.
- Wishlist and No Wishlist cannot be ignored and are not offered in the
  picker.

### Storage

- `~/.config/contacts-organizer/config.toml`, key `wishlist.ignore`.

- Each entry holds the group identifier, with the group name as a comment,
  so a group renamed in Contacts.app stays ignored:

  ```toml
  [wishlist]
  ignore = [
    "8F2C...:ABPerson",  # Work
    "1A7D...:ABPerson",  # Clients
  ]
  ```

- `XDG_CONFIG_HOME`, when set, replaces `~/.config`.

- A missing file means nothing is ignored. Other tables and keys are
  skipped. Only basic strings with `\"` and `\\` escapes; `#` inside a
  string is not a comment.

- A malformed `ignore` value (not a list of strings, unclosed list or
  string) is an error naming the line. The walk then warns "ignore list not
  used" and ignores nothing.

- An identifier with no matching group (the group was deleted) gives one
  warning per run and stays in the file until the picker next saves.

- No dependency is added: a small built-in parser reads only this key.

- This is the only state kept outside iCloud.

### Command

`contacts-organizer wishlist ignore` opens a checkbox picker of all groups.
Each row shows the group name and its member count.

| Key     | Action                           |
| ------- | -------------------------------- |
| up/down | Move the highlight               |
| space   | Tick or untick the group         |
| type    | Filter the groups                |
| enter   | Save to the config file and exit |
| esc     | Exit without saving              |

- The header shows the config path. Saving prints how many lists are now
  ignored and their names; cancelling prints "cancelled — nothing saved".
- No lists at all: say so and stop. Takes no arguments.
- Line fallback (`ignore > `): numbers toggle (several at once, spaces or
  commas), enter saves, `:l` lists with `[x]` boxes, `:q` cancels.

### Feedback

- The walk banner shows the hidden count, e.g.
  `212 contacts hidden by 3 ignored lists`.
- `stats` adds a line for undecided contacts hidden by the ignore list.
