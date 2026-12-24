# Regular expressions

A pattern stands between slashes: `/ab+c/`. The flag `i` after it ignores the difference between small and large letters, and `m` lets `^` and `$` match at each line. No other flag exists. A `/` in a pattern is written `\/`, except between brackets.

The library has its own engine for them, because the ones of Pharo have other rules. It follows the regular expressions of JavaScript, **without** its flags `u`, `v`, `s`, `g` and `y`. The tests run the examples of this page.

```json
{"text": "pen: 10, ink: 5", "date": "2026-03-02"}
```

## What a pattern can have

| Pattern | Matches |
| --- | --- |
| `.` | any character, except the end of a line |
| `[abc]` `[^abc]` `[a-z]` | one of these, none of these, a range |
| `\d` `\w` `\s` `\D` `\W` `\S` | a digit 0 to 9, a letter without accent or a digit or `_`, white space, and the opposites |
| `^` `$` `\b` `\B` | the start, the end, the edge of a word, no edge |
| `a*` `a+` `a?` `a{2}` `a{2,}` `a{2,5}` | repetitions, as many as possible |
| `a*?` `a+?` `a??` `a{2,5}?` | the same, as few as possible |
| `a\|b` | one or the other, tried from the left |
| `(a)` `(?:a)` `(?<name>a)` | a group, a group that is not kept, a group with a name |
| `\1` `\k<name>` | the text of a group again |
| `(?=a)` `(?!a)` `(?<=a)` `(?<!a)` | looks ahead or behind, without taking text |
| `\n` `\t` `\x41` `\u0041` `\cA` | single characters |

It does not have flags inside a pattern, `(?i:a)`, properties of Unicode, `\p{L}`, and two groups with the same name. A pattern with an error is found when the expression is compiled, with the code `P3001`.

## Use it

```jsonata
$contains(text, /ink/)                                   /* true */
$match(text, /(\w+): (\d+)/)[1]                          /* {"match": "ink: 5", "index": 9, "groups": ["ink", "5"]} */
$split(text, /\s*,\s*/)                                  /* ["pen: 10", "ink: 5"] */
/b+/("abba").end                                           /* 3 */
```

A pattern is also a function. It takes a string and gives the first match, with a field `next` that is a function for the match after it. Your own function of this form works in every place where a pattern does.

## Replace

In a replacement string, `$1` to `$9` and further stand for the groups, `$0` for the whole match, and `$$` for a dollar. When there are fewer than ten groups, `$12` is the first group and then a `2`. A group that did not take part gives an empty string. Names of groups and the other signs of JavaScript have no meaning here.

```jsonata
$replace(date, /(\d+)-(\d+)-(\d+)/, "$3.$2.$1")          /* "02.03.2026" */
$replace(text, /\d+/, function($m){ $string($number($m.match) * 2) })   /* "pen: 20, ink: 10" */
$replace("5 euros", /(\d) euros/, "$$$1")                /* "$5" */
```

A function gets the object of the match, and must give a string. Otherwise the error is `D3012`.

A pattern that matches an empty text, such as `/x*/`, is the error `D1004` in the functions that go through a string.

## Positions

Without the flag `u`, JavaScript sees a string as units of UTF-16. A character after U+FFFF, such as an emoji, is two units. The engine does the same, so that `index` is the same number in both implementations. `.` then matches half of an emoji.

`$length` and `$substring` count characters. So for a text with such characters, do not use the `index` of `$match` in `$substring`. Use `$substringAfter`, or a group.

```jsonata
$match("\uD83D\uDE00a", /a/).index                       /* 2 */
$length("\uD83D\uDE00a")                                 /* 2 */
$substringAfter("\uD83D\uDE00a", "\uD83D\uDE00")         /* "a" */
```

Without the flag `u`, the flag `i` compares each unit after making it a large letter. So `/ß/i` does not match `SS`.

## Time

The engine tries one way after another, as the one of JavaScript does. A pattern such as `/(a+)+$/` can need a very long time for a text that nearly matches. Each try counts as work of the evaluation, so the [limits](limits.md) on steps and on time stop it.
