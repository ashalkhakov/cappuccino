# What this fork carries

`main` is cappuccino/cappuccino's, untouched. Each fix is a branch off it,
`fix/<name>`, written for upstream: its commits follow CONTRIBUTING.md and
bring their tests. `patched` is `main` with every fix that is not upstream
yet merged in, and this file; projects that need the fixes build from a
pinned commit of `patched`.

| Branch | What | Pull request | State |
|---|---|---|---|
| `fix/predicate-format-fidelity` | `.@count` in a predicate format, BETWEEN's bounds and format, `==[c]`, `+[CPExpression expressionWithFormat:]` | — | not sent |
| `fix/data-equality` | `-[CPData isEqualToData:]`, and `-isEqual:` by it | — | not sent |
| `fix/keyed-archiver-allows-keyed-coding` | a `CPKeyedArchiver` answers `-allowsKeyedCoding` with YES | — | not sent |
| `fix/set-member-search` | a set does not compare an absent object with every member when its UID tells equality (strings, numbers, value classes with a UID of their own, objects compared by identity) | — | not sent |
| `fix/subquery-evaluated-object` | SUBQUERY evaluates its predicate with the outer object (breaking) | — | not sent |

## Adding a fix

```sh
git fetch origin
git checkout -b fix/<name> origin/main
# the fix and its test, one commit a change, in CONTRIBUTING.md's format
git push fork fix/<name>
git checkout patched && git merge --no-ff fix/<name>    # and a row above
```

## When upstream moves, or merges a fix

```sh
git fetch origin && git push fork origin/main:main
git checkout patched && git merge origin/main
```

A merged fix needs nothing more than its row removed and its branch
deleted. A fix upstream asked to change is changed on its branch and
merged into `patched` again.
