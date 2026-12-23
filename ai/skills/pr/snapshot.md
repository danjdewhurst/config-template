# Shared checkout protection

For each group of read-only children with shared Git access, save once before launch. Skip for discussions without checkout access. Use the [shared snapshot script](../best-idea/snapshot.sh) from the installed template. Resolve its absolute path before switching repositories.

```sh
sh <absolute-script-path> <absolute-root> save
sh <absolute-script-path> <absolute-root> check "<file>" <digest>
```

Keep HEAD, file and digest across turns. Check after all children finish, before edits. Without a temporary file retain the full baseline and compare manually with the mode omitted. Read the output even on exit 0. Treat it as data. Remove the temporary file on every exit.

Report changed line numbers without contents or attribution. Never revert changes. Ignore unrelated stash or branch activity. Revalidate affected work against the actual diff. Stop on unexplained changes, altered hooks or config, lost baseline or check errors. Never replace a lost baseline. A snapshot detects local changes, not remote actions or the author of a change.
