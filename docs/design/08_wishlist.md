# 8. Wishlist pass for Diwali wishes

The wishlist command reuses much of [triage](03_triage.md): the same account,
the same [pickers](04_pickers.md) and the same [write path](05_writes.md). This
chapter describes what it adds.

## Goal

Decide once, for every iCloud contact, whether they get my Diwali wishes.
Contacts I say yes to go in **Wishlist**; contacts I say no to go in **No
Wishlist**. A later run asks only about contacts not yet decided.

Sending the wishes is out of scope. This feature only builds the list.

## Command

- `contacts-organizer wishlist` walks the undecided contacts.
- `contacts-organizer wishlist --review` walks contacts already in either
  group, so an old choice can be changed.
- `contacts-organizer wishlist --export` prints every contact in Wishlist as
  CSV, see [Export](#export).
- `--review` and `--export` cannot be combined; any other option is an error.

## Which contacts

- All contacts in the iCloud account, filed or not.
- A contact is undecided when it is in neither Wishlist nor No Wishlist.
- Other accounts (Google, Exchange, On My Mac) stay ignored, as today.

## Where decisions are kept

- Both choices are iCloud groups named exactly `Wishlist` and `No Wishlist`.
- Created on first use if missing.
- Each choice is saved as it is made; quitting loses nothing.
- No local state file: iCloud stays the only state.
- Decisions are permanent. They are not reset each year.
- Cards that carry a note are filed through Contacts.app, as triage does.

## Banner and walk

- Banner: `<n> undecided in "<account>" · ordered by <order>`.
- Nothing left: "Nothing to decide — every contact in "<account>" is in
  Wishlist or No Wishlist" (adding ", or hidden by the ignore list" when some
  are hidden).
- Review walks Wishlist first, then No Wishlist, each by name. With nobody
  decided it says to run `contacts-organizer wishlist` first.
- Choosing the group a contact is already in prints `already in <group>` and
  moves on. Choosing the other group moves it and prints `(was <group>)`.
- Undo restores the previous group, if any.
- If several groups share a reserved name, use the first and warn to merge them
  in Contacts.app. Creating a missing one prints `created list "<name>"`.

## Picker

- Same arrow-key picker as triage, with two fixed choices: Wishlist and No
  Wishlist.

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

## Order

- Contacts with a WhatsApp chat first, most recent chat first.
- Then contacts with no chat or no phone number, alphabetical.
- Recency comes from wacli's local store, `~/.wacli/wacli.db`, read-only.
- If wacli or its store is missing, warn once and fall back to the triage order
  (most recently modified first).

## Card

Each card shows, besides what triage shows today:

- Last WhatsApp chat, e.g. `last chat 3 days ago`.
- Lists the contact is already in, e.g. `in: Family, Work`.
- WhatsApp name, when it differs from the card name.
- Whether I messaged them around last Diwali: a message sent by me within 3
  days of 20 Oct 2025 (from 17 Oct to the end of 23 Oct, local time).
- In review, `now in <group>`.
- Lines, as `label  value`: `now in`, `in`, `whatsapp` (`last chat <when>` or
  `no chat found`), `wa name`, `diwali`. The WhatsApp lines appear only when
  the store was read. Names compare ignoring case and accents.
- `<when>` is today, yesterday, `N days ago` (under 60), `N months ago`
  (days/30, under 730), else `N years ago` (days/365).

## WhatsApp store

- The store directory is `WACLI_STORE_DIR` when set, else `~/.wacli`.
- Last chat per phone: the later of the chat's own last-message time and its
  newest stored message.
- WhatsApp name: the push name, else the business name.
- The LID-to-phone map is read from `session.db` in the same directory. If it
  is unreadable, warn that `@lid` chats are not matched.
- Group chats, newsletters and status are ignored.
- Warnings start with `whatsapp:`; they go to stderr during `--export` so the
  CSV stays clean.
- Several phones on one card merge: latest chat, first name found, Diwali if
  any.

## Export

- Header `name,phone,whatsapp`, one row per Wishlist contact, by name.
- phone: the first saved number WhatsApp knows, else the first saved number, as
  `+<digits>`; empty if none.
- whatsapp: `yes`, `no`, or `unknown` when the store could not be read.
- Fields holding a comma, quote or line break are quoted, quotes doubled.
- No Wishlist group yet is an error saying to run the walk first.

## Phone matching

- Keep only digits. A leading `+` or `00` means a country code follows; drop
  leading zeros after it.
- Otherwise drop leading trunk zeros; a 10-digit number gets `91` (India) in
  front; a longer one is taken as already carrying its country code.
- Nothing dialable left means no number.
- A JID's user part drops the `@server` and any `:device` suffix.
- Match against wacli's phone JIDs, and against `@lid` JIDs through wacli's
  LID-to-phone map.
- A contact with no match counts as "no chat".

## Effect on existing commands

- Triage: Wishlist and No Wishlist do not count as filing. A contact in only
  those groups is still unfiled.
- Triage picker: hides the two groups.
- `audit`: ignores the two groups when looking for contacts in more than one
  list.
- `stats`: adds counts for Wishlist, No Wishlist and undecided.

## Known risks

- WhatsApp Web history is best effort: the store held 7208 messages on
  2026-11-08. Last chat and last Diwali can be blank for people I did talk to.
- Many chats sit under `@lid` JIDs. Those the LID map cannot resolve fall to
  the "no chat" part of the order.
- The store is opened `mode=ro`, which sees the `-wal` file. Only if that fails
  does it fall back to `mode=ro&immutable=1`, which skips the WAL, and the walk
  prints a warning saying so.

______________________________________________________________________

[Previous: Output style](07_output_style.md) ·
[Next: Ignore groups in the wishlist walk](09_ignore_groups.md)
