# 3. Triage

Triage is the default command from [Commands](02_commands.md): it walks the
contacts that are in no list and files each one. This chapter covers which
contacts it picks, their order, the card it shows and the actions you can take.

## Which contacts

- A contact is unfiled when it is in no list. Wishlist and No Wishlist do not
  count as lists (see
  [Effect on existing commands](08_wishlist.md#effect-on-existing-commands)).
- Nothing unfiled: print "Nothing to triage — every contact in "<account>" is
  in a list." and stop.
- No lists yet: say so and that typing a name at the picker creates the first.
- Banner: `<n> unfiled in "<account>" · ordered by <order>`.

## Order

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

## Card

- A rule line `── <position>/<total> ──…`, then the display name in bold.
- Then job title, department and company joined by commas, if any.
- Then one line per phone, email, URL and postal address (address on one line),
  each with its localized label in lower case (`—` when none), then the
  birthday as `YYYY-MM-DD` (`————` for an unknown year), and `(company record)`
  for organisation cards.
- Display name falls back in order: full name, nickname, company, first phone,
  first email, `(no name)`.
- Notes are never fetched or shown: reading them needs an Apple entitlement and
  makes the whole fetch fail.

## Actions

- File: add to the chosen list, print `→ <list>`, move on.
- Create: when typed text matches no list, enter offers to create it, after a
  `[y/N]` confirmation (anything but `y` is no), so a typo cannot create a junk
  list that syncs to the phone. Wishlist and No Wishlist (any case) are refused
  as new names.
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
- Summary at the end: filed, skipped, deleted (if any), new lists (if any), and
  how many are still unfiled.

______________________________________________________________________

[Previous: Commands](02_commands.md) · [Next: Pickers](04_pickers.md)
