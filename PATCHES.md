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
| `fix/enumerator-all-objects` | `-[CPEnumerator allObjects]` answers the objects `-nextObject` has left, for any enumerator | — | not sent |
| `fix/data-coding` | `CPData` can be archived (by its raw string, under `CP.rawString`) | — | not sent |
| `fix/function-expression-archiving` | a built-in function's expression can be archived: a constant value that is a class (`CPPredicateUtilities`) is archived by its name | — | not sent |
| `fix/array-controller-new-object` | `-[CPArrayController add:]` and `-insert:` always ask for `-newObject` (breaking) | — | not sent |
| `fix/array-controller-content-set` | an array controller bound by `contentSet` adds to and removes from the model's set (`-mutableSetValueForKey:`), of a selection's one object too | — | not sent |
| `fix/foundation-imports-counted-set` | `Foundation.j` imports `CPCountedSet` | — | not sent |
| `fix/function-uppercase-lowercase` | the `uppercase:` and `lowercase:` functions of `CPExpression` | — | not sent |
| `fix/function-decimal-arguments` | an expression's arithmetic functions take a `CPDecimalNumber` by its value (`add:to:` of 18 and 1 was "181"); `min:` and `max:` compare numbers, not their texts | — | not sent |
| `fix/predicate-like` | LIKE as NSPredicate reads it: `?` is one character, `*` and `?` match line breaks, a backslash escapes, everything else is literal (breaking: no character classes) | — | not sent |
| `fix/decimal-number-equals-number` | a `CPDecimalNumber` and a plain number of its value are `-isEqual:`; their UIDs stay apart, so with `fix/set-member-search` a set still keeps both | — | not sent |
| `fix/sort-descriptor-compare` | `-sortUsingDescriptors:` asks a `CPSortDescriptor` subclass that overrides `-compareObject:withObject:` | — | not sent |
| `fix/url-path-at-sign` | an `@` in a URL's path, query or fragment is not the end of its user info (`-[CPURL path]`, `-host`); in `Objective-J/CFURL.js`, so the Node runtime `@objj/runtime` needs the same change | — | not sent |
| `fix/dictionary-equal-falsy-values` | `-[CPDictionary isEqualToDictionary:]` asks a value of 0, NO or the empty string whether it is equal to the other dictionary's | — | not sent |
| `fix/nib2cib-double-action` | nib2cib carries a table view's double action and its target (a XIB's `<action trigger="doubleAction">`, compiled to an `NSNibAuxiliaryActionConnector`) into the cib as a `CPCibAuxiliaryActionConnector`, where it stopped with "Could not find bundle" | — | not sent |
| `fix/number-formatter-grouping` | `-[CPNumberFormatter numberFromString:]` reads the grouping separators the formatter writes ("61,000" is 61000); a separator out of its place is not a number | — | not sent |
| `fix/number-formatter-generates-decimal-numbers` | a new `CPNumberFormatter` generates plain numbers, as a new `NSNumberFormatter` does | **yes**: code that wants a `CPDecimalNumber` from a formatter sets `generatesDecimalNumbers` | not sent |
| `fix/nib2cib-number-formatter` | nib2cib carries a number formatter's fraction digits, rounding mode, `generatesDecimalNumbers`, grouping separator (empty when `usesGroupingSeparator` is off) and currency code and symbol, where it read only the style and the bounds | — | not sent |
| `fix/return-in-text-field-default-button` | the Return that ends the editing of a table view's cell, or that a text field's action takes, does not press the window's default button as well | **yes**: a text field's action that relied on the default button being pressed after it does the button's work itself | not sent |
| `fix/predicate-any-all-nil` | ANY, ALL and NONE over nil or `CPNull` do not raise: ANY is false, ALL and NONE true, as over an empty collection | — | not sent |
| `fix/predicate-any-all-booleans` | ANY and ALL compare a collection's Boolean members with YES, NO, 1 and 0 as a Boolean left value is compared | — | not sent |
| `fix/predicate-in-booleans` | IN and CONTAINS find YES and NO in a collection of Booleans (`flag IN {NO, YES}`, `flags CONTAINS YES`), and 1 and 0 there as well | — | not sent |
| `fix/subquery-over-nil` | a SUBQUERY over nil is nil, not an empty array: its `.@count == 0` is false and `!= 0` true (breaking: a predicate that took an absent collection's subquery to count 0 says so, `tags == nil OR …`) | — | not sent |
| `fix/function-expression-description` | a function expression's description quotes the selector, `FUNCTION($source, "valueForKey:" , "location.latitude")`, and so can be parsed back; no comma after the selector of a function without arguments | — | not sent |
| `fix/string-compare-code-point-order` | `-[CPString compare:]` and its `options:` forms order characters past U+FFFF by code point, after U+E000 to U+FFFF; `CPLiteralSearch` (without the case or diacritic option) keeps the order of the UTF-16 code units, as in NSString. Conflicts with `fix/string-compare-replace` in `CPString.j`: whichever is merged second makes the `CPNumericSearch` comparison order by code point too, as the merge into `patched` does | — | not sent |
| `fix/decimal-subtract-zero` | 0 - 0 is 0, not a negative zero ordered below 0 (`CPDecimalSubtract()`); `CPDecimalCompare()` takes zeros of either sign as the same | — | not sent |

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
