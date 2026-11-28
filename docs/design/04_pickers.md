# 4. Pickers

The [triage](03_triage.md) actions are chosen in a picker. There are two: an
interactive one for real terminals and a line picker for everything else. Both
take the same actions.

## Interactive picker

Used when stdin and stdout are terminals and `CONTACTS_ORGANIZER_SIMPLE` is not
set.

- Shows the options with one highlighted (reverse video) and a key hint.
- Typing filters, ranked exact, then prefix, then substring, all
  case-insensitive, so `work` puts Work above Workshop.
- Up/down (and ctrl-p/ctrl-n) move the highlight, wrapping around.
- With no match, the row says `no match — enter creates "<text>"` (triage
  only).
- Keys: enter, ctrl-s, ctrl-u, ctrl-o, ctrl-d, ctrl-q or esc, as in
  [Actions](03_triage.md#actions).
- Key decoding handles arrow keys in normal and application cursor mode, escape
  sequences split across reads, a lone esc, and partial UTF-8.
- Redraw rules (each fixed a real bug where the frame walked up the screen):
  - The whole frame is one write, wrapped in a synchronized update (DEC 2026),
    so nothing flickers.
  - Every row is clipped below the terminal width, so no row wraps.
  - Rows erase only their own tail as rewritten; the block is not blanked
    first.
  - Consecutive frames start on the same screen row.
- The terminal is always restored (echo, cursor, mode) on normal exit, at
  process exit, and on SIGTERM, SIGHUP and SIGQUIT.

## Line picker fallback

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

______________________________________________________________________

[Previous: Triage](03_triage.md) ·
[Next: Writes and note-bearing cards](05_writes.md)
