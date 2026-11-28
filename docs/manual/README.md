# contacts-organizer user manual

contacts-organizer files your unsorted iCloud contacts into lists (Contacts
groups), from the terminal. A contact that is in no list is treated as an inbox
item: the tool shows it, you pick a list, and it is filed. Re-run whenever new
contacts have piled up.

Only the **iCloud** account is touched. Google, Exchange and "On My Mac"
contacts are ignored, because macOS cannot reliably edit their groups.

## Contents

1. [Install and permissions](01_install.md)
1. [Triage: filing contacts](02_triage.md)
1. [Wishlist: who gets Diwali wishes](03_wishlist.md)
1. [Other commands: stats, lists, audit, doctor](04_commands.md)

## Quick start

```sh
contacts-organizer          # walk the unfiled contacts and file each one
contacts-organizer stats    # how many are filed and unfiled
contacts-organizer --help   # every command and key
```
