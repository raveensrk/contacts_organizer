# 10. Design decisions

The chapters before describe what the tool does. This last chapter records the
decisions behind them, so a rebuild keeps them on purpose.

- One list per contact: the queue is "contacts in no list", so a filed contact
  lands in exactly one. `audit` catches drift made elsewhere.
- iCloud is the state for every decision; skipped contacts come back by design.
  The only local state is the wishlist ignore list, a preference.
- No dependencies: the config parser reads one key only.
- The README screenshot is made from the program's real output with invented
  names. No real address-book data goes into the repository.

______________________________________________________________________

[Previous: Ignore groups in the wishlist walk](09_ignore_groups.md)
