# 4. Other commands

The last commands do not change anything. They report on what
[triage](02_triage.md) and the [wishlist](03_wishlist.md) have built, and help
when something looks wrong.

Run `contacts-organizer --help` for the full list. All commands take
`--container <id>` to pick an account when you have several.

## stats

```sh
contacts-organizer stats
```

Total, filed and unfiled contacts, a count per list, and a wishlist section. It
also prints account identifiers for `--container`.

## lists

```sh
contacts-organizer lists
```

Prints the lists in your iCloud account.

## audit

```sh
contacts-organizer audit
```

Lists contacts that are in more than one list (Wishlist and No Wishlist do not
count). Fix them in Contacts.app.

## doctor

```sh
contacts-organizer doctor
```

Checks that the tool can work: reads the modification dates used for ordering,
shows the account it found, its contact and list counts and how many dates
matched, then runs a small picker self-test. Use it when contacts or lists are
missing, or the order looks wrong. If dates stop matching, triage falls back to
alphabetical order.

______________________________________________________________________

[Previous: Wishlist: who gets Diwali wishes](03_wishlist.md)
