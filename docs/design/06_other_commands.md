# 6. Other commands

Besides triage, [Commands](02_commands.md) lists four read-only commands. This
chapter gives what each one prints.

## stats

- Account name and container id.
- Contacts: total, filed, unfiled.
- Lists with their member counts, names padded to one column.
- The wishlist section (see [Feedback](09_ignore_groups.md#feedback)).
- `Triage order: <order>`.
- Other accounts, marked "not touched", in the account-list format.

## lists

Every group name, one per line, or `No lists in "<account>".`

## audit

- "Every filed contact is in exactly one list." when true.
- Otherwise `<n> contact(s) in more than one list:` and one line each,
  `<name>  →  <list>, <list>`, most lists first.

## doctor

Independent sections, so an early failure still lets the rest report:

- AddressBook modification dates: how many keys, two sample keys.
- Contacts: account, container, contact count, two sample identifiers, the date
  match rate (green at 50% or more, red below), list count and up to five list
  names. Errors print in red inside the section.
- Picker self-test: a line picker over red, green, blue that prints what was
  chosen.

______________________________________________________________________

[Previous: Writes and note-bearing cards](05_writes.md) ·
[Next: Output style](07_output_style.md)
