# 2. Commands

With the scope set in [Overview](01_overview.md), this chapter lists the
commands and the rules every one of them shares. The chapters after it describe
each command in turn.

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

______________________________________________________________________

[Previous: Overview](01_overview.md) · [Next: Triage](03_triage.md)
