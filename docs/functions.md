# Functions

These functions are always there. An expression can hide one by giving another value to its name. `$name` alone is the function as a value, for example `$map(names, $uppercase)`.

The tests run the examples. The comment after an expression is its result.

```json
{"names": ["Ada", "Bob"], "prices": [10, 5, 7], "text": "one two", "point": {"x": 1, "y": 2}}
```

The column *Signature* says what a function takes: see [Signatures](#signatures). A `-` means that the current value is taken when the argument is missing, so `names.$uppercase()` works. When the main argument is nothing, nearly all of them give nothing.

## Strings

| Function | Signature | Gives |
| --- | --- | --- |
| `$string(value, pretty)` | `<x-b?:s>` | The value as text. An object or an array becomes JSON, with indentation if `pretty` is true. |
| `$length(string)` | `<s-:n>` | The number of characters. |
| `$substring(string, start, length)` | `<s-nn?:s>` | A part. A negative `start` counts from the end. |
| `$substringBefore(string, part)` | `<s-s:s>` | What is before the first `part`, or the whole string. |
| `$substringAfter(string, part)` | `<s-s:s>` | What is after the first `part`, or the whole string. |
| `$uppercase(string)`, `$lowercase(string)` | `<s-:s>` | The string in large or in small letters. |
| `$trim(string)` | `<s-:s>` | Without white space at both ends. Inside, each run of white space becomes one space. |
| `$pad(string, width, char)` | `<s-ns?:s>` | Filled up to `width`: on the right, or on the left when `width` is negative. |
| `$contains(string, pattern)` | `<s-(sf):b>` | Whether the pattern is in the string. |
| `$split(string, separator, limit)` | `<s-(sf)n?:a<s>>` | The parts between the separators, at most `limit` of them. |
| `$join(strings, separator)` | `<a<s>s?:s>` | One string. |
| `$match(string, pattern, limit)` | `<s-f<s:o>n?:a<o>>` | An object for each match, with `match`, `index` and `groups`. |
| `$replace(string, pattern, replacement, limit)` | `<s-(sf)(sf)n?:s>` | The string with other text for each match. |
| `$eval(text, context)` | `<sx?:x>` | The value of the expression in `text`. It obeys the limits of the evaluation. |
| `$base64encode(string)`, `$base64decode(string)` | `<s-:s>` | Base64, one byte for each character up to 255. |
| `$encodeUrl`, `$encodeUrlComponent`, `$decodeUrl`, `$decodeUrlComponent` | `<s-:s>` | Escapes of a URL, as the functions of JavaScript with these names. |

A pattern is a string or a [regular expression](regular-expressions.md), or a function that finds matches.

```jsonata
$substring("Pharo", -2)                  /* "ro" */
$pad("7", -3, "0")                       /* "007" */
$split(text, " ")                        /* ["one", "two"] */
names.$lowercase() ~> $join("+")         /* "ada+bob" */
$string({"a": [1, 2]})                   /* "{\"a\":[1,2]}" */
$eval("x + y", point)                    /* 3 */
```

A string is counted in **characters of Unicode**: `$length`, `$substring` and `$pad` count an emoji as one. The indexes that `$match` gives are different, because the reference counts them in units of UTF-16: see [Regular expressions](regular-expressions.md#positions).

## Numbers

| Function | Signature | Gives |
| --- | --- | --- |
| `$number(value)` | `<(nsb)-:n>` | The number in a string, also `0x`, `0b` and `0o`. `true` is 1. |
| `$abs`, `$floor`, `$ceil`, `$sqrt` | `<n-:n>` | The usual results. |
| `$round(number, digits)` | `<n-n?:n>` | Rounded, a half goes to the **even** neighbour. `digits` can be negative. |
| `$power(base, exponent)` | `<n-n:n>` | |
| `$random()` | `<:n>` | A number from 0 to 1, without 1. |
| `$formatNumber(number, picture, options)` | `<n-so?:s>` | The number as the picture says. |
| `$formatBase(number, radix)` | `<n-n?:s>` | The integer in another base, 2 to 36. |
| `$formatInteger(number, picture)` | `<n-s:s>` | The integer in digits, words, letters or Roman numerals. |
| `$parseInteger(string, picture)` | `<s-s:n>` | The opposite. |
| `$sum`, `$max`, `$min`, `$average` | `<a<n>:n>` | One number for an array of numbers. |

```jsonata
$round(2.5)                                       /* 2 */
$round(12.345, 2)                                 /* 12.34 */
$formatNumber(12345.6, "#,##0.00")                /* "12,345.60" */
$formatNumber(0.14, "01%")                        /* "14%" */
$formatNumber(-3, "0;(0)")                        /* "(3)" */
$formatNumber(1234.5, "#.##0,0", {"decimal-separator": ",", "grouping-separator": "."})   /* "1.234,5" */
$formatInteger(1999, "I")                         /* "MCMXCIX" */
$formatInteger(21, "w")                           /* "twenty-one" */
$formatInteger(3, "1;o")                          /* "3rd" */
$parseInteger("twelve", "w")                      /* 12 */
$formatBase(255, 16)                              /* "ff" */
```

The pictures are those of XPath and XQuery. The words are in English.

### Which numbers

All numbers are doubles, as in JavaScript. Integers are exact from -2^53 to 2^53. A larger integer of the input is passed on as it is, but it is rounded to a double as soon as an expression computes with it. A result can be infinite, and is the error `D1001` as soon as another operator or `$string` uses it. `$string` and `&` write a number that is not whole with at most 15 digits, and a whole number with all the digits that a double keeps, at most 17.

```jsonata
0.1 + 0.2                     /* 0.30000000000000004 */
$string(0.1 + 0.2)            /* "0.3" */
9007199254740992 + 1          /* 9007199254740992 */
1e308 * 10 + 1                /* D1001 */
```

## Date and time

| Function | Signature | Gives |
| --- | --- | --- |
| `$now(picture, timezone)` | `<s?s?:s>` | The time of the evaluation as text. |
| `$millis()` | `<:n>` | The same time in milliseconds since 1970-01-01, in UTC. |
| `$fromMillis(number, picture, timezone)` | `<n-s?s?:s>` | That time as text. |
| `$toMillis(string, picture)` | `<s-s?:n>` | The milliseconds of a text. |

- **One evaluation sees one time.** It is read when it is needed for the first time, and each `$now()` and `$millis()` after that gives the same. A program can fix it: see [Use the library](usage.md#time-and-chance).
- Without a picture, the text is ISO 8601 with milliseconds and `Z`.
- `timezone` is an offset such as `"+0100"`, not the name of a place, so no change to summer time happens.
- A text without an offset is read as UTC. The time zone of the computer is never used. Without a picture, `$toMillis` accepts only ISO 8601.

```jsonata
$fromMillis(1510067557121)                                               /* "2017-11-07T15:12:37.121Z" */
$fromMillis(1510067557121, "[FNn], [D1o] [MNn] [Y] [H01]:[m01] [z]", "+0100")
/* "Tuesday, 7th November 2017 16:12 GMT+01:00" */
$toMillis("2017-11-07T15:12:37.121Z")                                    /* 1510067557121 */
$toMillis("7/11/2017", "[D]/[M]/[Y]")                                    /* 1510012800000 */
```

A picture has components in brackets. The most useful ones:

| Component | Meaning |
| --- | --- |
| `[Y]` `[M]` `[D]` | year, month, day of the month |
| `[H]` `[h]` `[P]` | hour of 24, hour of 12, am or pm |
| `[m]` `[s]` `[f]` | minute, second, part of a second |
| `[F]` `[d]` `[W]` `[w]` | day of the week, day of the year, week of the year, week of the month |
| `[X]` | the year of the ISO week |
| `[Z]` `[z]` | offset, offset after `GMT` |

After the letter comes the form: `1`, `01`, `0001` for digits, `N`, `n`, `Nn` for a name, `I` for Roman numerals, `w` for words, and `o` at the end for `1st`, `2nd`. `,3-3` gives the least and the greatest width, so `[MNn,3-3]` is `Nov`. Two brackets `[[` stand for one.

## Truth

| Function | Signature | Gives |
| --- | --- | --- |
| `$boolean(value)` | `<x-:b>` | Whether the value counts as true. |
| `$not(value)` | `<x-:b>` | The opposite. |
| `$exists(value)` | `<x:b>` | Whether the value is something. `null` is something. |

## Arrays

| Function | Signature | Gives |
| --- | --- | --- |
| `$count(array)` | `<a:n>` | The number of values. One value counts as 1, nothing as 0. |
| `$append(array, array)` | `<xx:a>` | Both, one after the other. |
| `$sort(array, function)` | `<af?:a>` | Sorted. The function gets two values, and says whether the first one goes **after** the second one. |
| `$reverse(array)` | `<a:a>` | The other way round. |
| `$shuffle(array)` | `<a:a>` | In an order made by chance. |
| `$distinct(array)` | `<x:x>` | Without equal values. The first one of each stays. |
| `$zip(array, …)` | `<a+>` | Arrays with the first values, the second values, and so on. |

```jsonata
$sort(prices)                                     /* [5, 7, 10] */
$sort(prices, function($a, $b){ $a < $b })        /* [10, 7, 5] */
$zip(names, prices)                               /* [["Ada", 10], ["Bob", 5]] */
$distinct([1, 2, 1])                              /* [1, 2] */
```

## Objects

| Function | Signature | Gives |
| --- | --- | --- |
| `$keys(object)` | `<x-:a<s>>` | The keys. For an array of objects, all of their keys, each one once. |
| `$lookup(object, key)` | `<x-s:x>` | The value of a key that is computed. |
| `$spread(object)` | `<x-:a<o>>` | An object for each pair. |
| `$merge(objects)` | `<a<o>:o>` | One object. The last value of a key wins. |
| `$sift(object, function)` | `<o-f?:o>` | The pairs for which the function is true. |
| `$each(object, function)` | `<o-f:a>` | The results of the function for each pair. |
| `$clone(value)` | `<(oa)-:o>` | A deep copy. The transform operator calls it. |
| `$type(value)` | `<x:s>` | `"null"`, `"number"`, `"string"`, `"boolean"`, `"array"`, `"object"` or `"function"`. |
| `$error(message)` | `<s?:x>` | Ends the evaluation with the error `D3137`. |
| `$assert(condition, message)` | `<bs?:x>` | Ends the evaluation with the error `D3141` when the condition is false. |

```jsonata
$merge([point, {"y": 3}])                           /* {"x": 1, "y": 3} */
$spread(point)                                      /* [{"x": 1}, {"y": 2}] */
$each(point, function($v, $k){ $k & $v })           /* ["x1", "y2"] */
point ~> $sift(function($v){ $v > 1 })              /* {"y": 2} */
$assert($count(names) > 2, "Too few names")         /* D3141 */
```

## Functions that take a function

| Function | Signature | The function gets |
| --- | --- | --- |
| `$map(array, function)` | `<af>` | value, index, array |
| `$filter(array, function)` | `<af>` | value, index, array |
| `$single(array, function)` | `<af?>` | value, index, array. Exactly one value must match. |
| `$reduce(array, function, start)` | `<afj?:j>` | result so far, value, index, array |

A function that takes fewer parameters gets only the first ones.

```jsonata
$map(prices, function($v, $i){ $v * $i })              /* [0, 5, 14] */
$filter(prices, function($v){ $v > 6 })                /* [10, 7] */
$reduce(prices, function($sum, $v){ $sum + $v }, 100)  /* 122 */
$single(names, function($v){ $v = "Bob" })             /* "Bob" */
$single(names, function($v){ $v = "Eve" })             /* D3139 */
```

## Signatures

A signature is the list of the types of the parameters, then a colon and the type of the result, between `<` and `>`. An expression writes one after the parameters of a function. A program gives one with a block: see [Use the library](usage.md#functions-of-your-program).

| Sign | Type |
| --- | --- |
| `b` `n` `s` `l` | boolean, number, string, null |
| `a` `o` `f` | array, object, function |
| `j` | any JSON value, which means everything but a function |
| `u` | boolean, number, string or null |
| `x` | anything |
| `(sn)` | one of these types |
| `a<n>` | an array of numbers |

| After a type | Meaning |
| --- | --- |
| `+` | one or more arguments of this type |
| `?` | the argument can be missing |
| `-` | when the argument is missing, the current value is taken |

One value is accepted where an array is wanted, and becomes an array of one. The type of the result is not checked, here and in the reference.

```jsonata
(function($a, $b)<sn?:s>{ $a & $b })("x")          /* "x" */
(function($a)<a<n>:n>{ $sum($a) })(3)              /* 3 */
(function($a)<a<n>:n>{ $sum($a) })(["x"])          /* T0412 */
```
