# 9. Ignore groups in the wishlist walk

This chapter extends the [wishlist walk](08_wishlist.md) so that whole groups
can be hidden from it. It adds the only state the tool keeps outside iCloud.

## Goal

I have many groups in Contacts. Some of them hold people I never send Diwali
wishes to. The wishlist walk should not ask about contacts in those groups.

## Rules

- A contact in any ignored group is hidden from the walk, even when it is also
  in a group that is not ignored.
- Unfiled contacts (in no group) are still asked about.
- Hiding writes nothing to iCloud. Un-ignoring a group brings its contacts back
  as undecided.
- Only the walk is affected. `wishlist --review` and `wishlist --export` still
  show everyone already in Wishlist or No Wishlist.
- Wishlist and No Wishlist cannot be ignored and are not offered in the picker.

## Storage

- `~/.config/contacts-organizer/config.toml`, key `wishlist.ignore`.

- Each entry holds the group identifier, with the group name as a comment, so a
  group renamed in Contacts.app stays ignored:

  ```toml
  [wishlist]
  ignore = [
    "8F2C...:ABPerson",  # Work
    "1A7D...:ABPerson",  # Clients
  ]
  ```

- `XDG_CONFIG_HOME`, when set, replaces `~/.config`.

- A missing file means nothing is ignored. Other tables and keys are skipped.
  Only basic strings with `\"` and `\\` escapes; `#` inside a string is not a
  comment.

- A malformed `ignore` value (not a list of strings, unclosed list or string)
  is an error naming the line. The walk then warns "ignore list not used" and
  ignores nothing.

- An identifier with no matching group (the group was deleted) gives one
  warning per run and stays in the file until the picker next saves.

- No dependency is added: a small built-in parser reads only this key.

- This is the only state kept outside iCloud.

## Command

`contacts-organizer wishlist ignore` opens a checkbox picker of all groups.
Each row shows the group name and its member count.

| Key     | Action                           |
| ------- | -------------------------------- |
| up/down | Move the highlight               |
| space   | Tick or untick the group         |
| type    | Filter the groups                |
| enter   | Save to the config file and exit |
| esc     | Exit without saving              |

- The header shows the config path. Saving prints how many lists are now
  ignored and their names; cancelling prints "cancelled — nothing saved".
- No lists at all: say so and stop. Takes no arguments.
- Line fallback (`ignore > `): numbers toggle (several at once, spaces or
  commas), enter saves, `:l` lists with `[x]` boxes, `:q` cancels.

## Feedback

- The walk banner shows the hidden count, e.g.
  `212 contacts hidden by 3 ignored lists`.
- `stats` adds a line for undecided contacts hidden by the ignore list.

______________________________________________________________________

[Previous: Wishlist pass for Diwali wishes](08_wishlist.md) ·
[Next: Design decisions](10_design_decisions.md)
