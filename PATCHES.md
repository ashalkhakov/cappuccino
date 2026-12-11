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
| `fix/url-request-copy-timeout-headers` | a copy of a `CPURLRequest` has its own headers and the original's timeout and cache policy, `-setTimeoutInterval:`, a nil header value removes the header | — | not sent |
| `fix/dictionary-proto-key` | a dictionary takes the key `__proto__` (and `constructor`, `toString`); in `Objective-J/CFDictionary.js`, so the Node runtime `@objj/runtime` needs the same change | — | not sent |
| `fix/empty-data` | empty `CPData` (`+data`, an empty base64 string) has a length, bytes and a string; setting data's contents replaces the earlier ones; in `Objective-J/CFData.js`, so the Node runtime `@objj/runtime` needs the same change | — | not sent |
| `fix/string-compare-replace` | `-[CPString compare:options:]` does `CPNumericSearch`; a replacement string's `$&`, `$1`, `$$` are text, an empty target finds nothing | — | not sent |
| `fix/number-decimal-value` | `-[CPNumber decimalValue]` | — | not sent |
| `fix/predicate-variable-matches-subtract` | a format's `$s` has the string "s" for `-variable`, and so a SUBQUERY's; MATCHES matches the whole string (breaking); `from:subtract:` for `from:substract:` (breaking); a compound predicate keeps its subpredicates when variables are substituted | — | not sent |
| `fix/predicate-key-path-format` | on top of `fix/predicate-format-fidelity`: a dotted key path in a format is one key path expression (breaking), `.@sum.unitPrice` keeps the operator | — | not sent |
| `fix/url-query` | `-[CPURL query]` | — | not sent |
| `fix/http-status-string` | `+[CPHTTPURLResponse localizedStringForStatusCode:]` | — | not sent |
| `fix/predicate-with-block` | `+[CPPredicate predicateWithBlock:]` | — | not sent |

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
