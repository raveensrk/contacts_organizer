# 3. Wishlist: who gets Diwali wishes

The wishlist walk works like [triage](02_triage.md), with the same picker and
keys, but it sorts every contact into Wishlist or No Wishlist.

```sh
contacts-organizer wishlist           # ask about undecided contacts
contacts-organizer wishlist --review  # walk decided contacts, to change a choice
contacts-organizer wishlist --export  # print Wishlist as CSV: name,phone,whatsapp
contacts-organizer wishlist ignore    # pick lists whose contacts are never asked about
```

The walk asks about every iCloud contact that is in neither **Wishlist** nor
**No Wishlist**, and files it into one of them. Both are ordinary iCloud
groups, created on first use, so a choice survives reinstalls and shows on your
phone. A later run asks only about contacts not yet decided.

## Keys

The picker has two fixed choices. Arrows move, typing filters (it never creates
a list), `enter` picks. `ctrl-s` skips, `ctrl-u` undoes, `ctrl-o` opens the
card, `ctrl-d` deletes, `ctrl-q` quits.

## WhatsApp order and card

If [wacli](https://github.com/openclaw/wacli) is set up, contacts you chatted
with most recently come first, then the rest by name. The card also shows the
last chat, the contact's lists, their WhatsApp name when it differs, and
whether you messaged them within three days of Diwali 2025.

The tool only reads wacli's store, at `~/.wacli` or `WACLI_STORE_DIR`. Without
wacli the walk says so once and uses the triage order. Numbers saved without a
country code are taken as India (`+91`).

## Ignore lists

`wishlist ignore` shows a checkbox list of your lists: arrows move, `space`
ticks, type to filter, `enter` saves, `esc` cancels. A contact in any ticked
list is hidden from the walk, even if it is also in other lists. Nothing is
written to iCloud, so un-ticking brings it back. Review and export are not
affected.

The choice is saved in `~/.config/contacts-organizer/config.toml` (or under
`XDG_CONFIG_HOME`) by group identifier, so renaming a list keeps it ignored.

## Common tasks

- **Send the wishes:** `contacts-organizer wishlist --export > wishes.csv`.
- **Skip all work contacts:** run `wishlist ignore` and tick the work lists.
- **Change your mind about someone:** `wishlist --review`.

______________________________________________________________________

[Previous: Triage: filing contacts](02_triage.md) ·
[Next: Other commands](04_commands.md)
