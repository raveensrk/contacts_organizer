# 5. Writes and note-bearing cards

Every action in [Triage](03_triage.md) that changes a list or deletes a card is
a write. Most writes go straight through the Contacts framework; this chapter
covers the cards where that fails and how the tool still makes the change.

- Since macOS 13 a card's note sits behind an Apple-granted entitlement. A
  native save touching such a card fails with Cocoa error 134092 (possibly
  wrapped in other errors) and the change never lands.
- On that error the same change (add member, remove member, delete) is made by
  asking Contacts.app through AppleScript (`osascript`). The output then adds
  `(via Contacts.app: this card has a note)`.
- Identifiers embedded in the script are quoted so they cannot break out of the
  string literal.
- During the native attempt stderr is silenced, because the system logs its own
  fault message there and it would land in the picker. Stderr comes back even
  when the save fails.

______________________________________________________________________

[Previous: Pickers](04_pickers.md) ·
[Next: Other commands](06_other_commands.md)
