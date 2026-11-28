# 2. Triage: filing contacts

With the tool installed and allowed in (see
[Install and permissions](01_install.md)), this is the command you will run
most: it files the contacts that are in no list.

```sh
contacts-organizer          # same as: contacts-organizer triage
```

The tool walks every iCloud contact that is in no list, newest changed first.
For each one it shows the card and your lists. Move to a list, or type to
filter, and press `enter`: the contact is filed at once.

Each contact goes into exactly one list. Wishlist and No Wishlist do not count
as lists here (see [Wishlist](03_wishlist.md)), so a contact that is only in
those still shows up.

## Keys

| Key            | Action                                                                                                    |
| -------------- | --------------------------------------------------------------------------------------------------------- |
| `↑` `↓`        | Move the highlight. `ctrl-p` / `ctrl-n` also work.                                                        |
| *type*         | Filter the lists: exact match first, then prefix, then substring, so `work` puts *Work* above *Workshop*. |
| `enter`        | File into the highlighted list. If nothing matches what you typed, it offers to create that list.         |
| `ctrl-s`       | Skip. Nothing is written, so the contact comes back next run.                                             |
| `ctrl-u`       | Undo the last filing and show that contact again.                                                         |
| `ctrl-o`       | Open the contact in Contacts.app.                                                                         |
| `ctrl-d`       | Delete the contact. Asks first; the delete syncs to every device and cannot be undone.                    |
| `ctrl-q` `esc` | Quit. Everything filed so far is already saved.                                                           |

## Without arrow keys

Over a pipe, or on a terminal without raw mode, the tool uses a numbered prompt
instead: type a number, or text to match, `enter` to skip, `:q` to quit, `:?`
for help. To force this mode:

```sh
CONTACTS_ORGANIZER_SIMPLE=1 contacts-organizer
```

## Common tasks

- **Make a new list while filing:** type its name; when nothing matches,
  `enter` offers to create it. The names Wishlist and No Wishlist are kept for
  the [wishlist walk](03_wishlist.md) and are refused here.
- **Filed into the wrong list:** press `ctrl-u` right away. Later, move it in
  Contacts.app.
- **Several iCloud-like accounts:** the tool stops with "Multiple CardDAV
  containers found" and lists each account's identifier; add
  `--container <id>` to pick one.
- **A contact ended up in two lists:** run `contacts-organizer audit`.

______________________________________________________________________

[Previous: Install and permissions](01_install.md) ·
[Next: Wishlist: who gets Diwali wishes](03_wishlist.md)
