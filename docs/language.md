# Write expressions

This page explains the language, from a path to a transformation. The tests run every expression in it. The comment `/* */` after an expression is its result.

The examples use this input:

```json
{"orders": [
	{"id": "A1", "customer": "Ada", "day": "2026-03-02", "lines": [
		{"product": "pen", "price": 10, "quantity": 2},
		{"product": "ink", "price": 5, "quantity": 1}]},
	{"id": "A2", "customer": "Bob", "day": "2026-03-04", "lines": [
		{"product": "book", "price": 7, "quantity": 3}]},
	{"id": "A3", "customer": "Ada", "day": "2026-04-01", "lines": [
		{"product": "eraser", "price": 1, "quantity": 4}]}],
"customers": [
	{"name": "Ada", "city": "Lyon"},
	{"name": "Bob", "city": "Lille"}],
"odd name": null,
"empty": []}
```

## Paths

A name reads a field of the current value. A dot goes into the result and does the next step for each value there. Arrays are flattened on the way, so a path never asks whether it meets one value or several.

```jsonata
orders.id              /* ["A1", "A2", "A3"] */
orders.lines.price     /* [10, 5, 7, 1] */
customers.`name`       /* ["Ada", "Bob"] */
`odd name`             /* null */
missing.field          /* nothing */
$.customers.name       /* ["Ada", "Bob"] */
"customers".name       /* ["Ada", "Bob"] */
```

- Backquotes hold a name with spaces or signs. A string in quotes at the start of a path is a name too: `"odd name"` alone is a string, but `"odd name".x` starts with a field.
- `$` is the current value. `$$` is the input as a whole.
- A step can be any expression in parentheses, or an object or an array in its braces.

```jsonata
orders.(customer & ":" & id)       /* ["Ada:A1", "Bob:A2", "Ada:A3"] */
orders[0].lines.{"what": product}  /* [{"what": "pen"}, {"what": "ink"}] */
orders[0].lines.[price, quantity]  /* [[10, 2], [5, 1]] */
```

## Nothing, null, one value, many values

Five things are easy to confuse, and the language keeps them apart:

| | Example | Meaning |
| --- | --- | --- |
| nothing | `missing` | The path selected no value. In Pharo this is `JSONata undefined`. |
| `null` | `` `odd name` `` | A value of JSON. In Pharo this is `nil`. |
| a sequence of one | `orders[id = "A2"].customer` | The value itself: `"Bob"`, not `["Bob"]`. |
| a sequence of many | `orders.customer` | An array of the values. |
| an array | `[orders[0].id]` | Brackets make an array, also around one value or around nothing. |

```jsonata
orders[id = "A2"].customer         /* "Bob" */
orders[id = "A2"].customer[]       /* ["Bob"] */
[orders[id = "A2"].customer]       /* ["Bob"] */
[missing]                          /* [] */
{"a": missing, "b": `odd name`}    /* {"b": null} */
$count(missing)                    /* 0 */
$exists(`odd name`)                /* true */
empty                              /* [] */
```

An empty pair of brackets after a step, `[]`, keeps the array even when it has one value. Use it when your program always wants an array.

Brackets that build an array flatten the *sequences* in them, but keep the arrays:

```jsonata
[orders.id, "end"]       /* ["A1", "A2", "A3", "end"] */
[[1, 2], [3]]            /* [[1, 2], [3]] */
[1..4, 8]                /* [1, 2, 3, 4, 8] */
```

## Predicates and indexes

Brackets after a step keep some of its values. A number is an index: it starts at 0, and -1 is the last. An array of numbers gives several. Anything else is a condition.

```jsonata
orders.lines[price > 6].product    /* ["pen", "book"] */
orders[-1].id                      /* "A3" */
orders[[0..1]].id                  /* ["A1", "A2"] */
orders[customer = "Ada"][1].id     /* "A3" */
```

### The first line of each order, or the first line

A predicate belongs to its step, and the step runs once for each order. So `orders.lines[0]` is the first line **of each order**. Parentheses end the path. The predicate after them sees the lines of all the orders, and takes the first line **overall**.

```jsonata
orders.lines[0].product      /* ["pen", "book", "eraser"] */
(orders.lines)[0].product    /* "pen" */
```

[The trace](inspector.md) shows the difference stage by stage.

## Wildcards and descendants

`*` gives the values of all the fields of an object. `**` gives the value itself and everything below it.

```jsonata
customers[0].*          /* ["Ada", "Lyon"] */
**.price                /* [10, 5, 7, 1] */
*.city                  /* ["Lyon", "Lille"] */
```

## Parents, positions and variables of a path

`%` is the value that the current one comes from. `%.%` goes up twice. It works in the steps after the one that went down.

```jsonata
orders.lines.(product & " of " & %.customer)
/* ["pen of Ada", "ink of Ada", "book of Bob", "eraser of Ada"] */
```

`#$name` after a step gives the position of each value to a variable, starting at 0. `@$name` gives the value itself to a variable, and **the current value stays what it was before the step**. This makes joins possible:

```jsonata
orders#$i.($i & "=" & id)        /* ["0=A1", "1=A2", "2=A3"] */

orders@$o.customers[name = $o.customer].($o.id & " " & city)
/* ["A1 Lyon", "A2 Lille", "A3 Lyon"] */
```

In the second expression, `customers` is read from the input, because `@$o` did not go into the orders.

These operators keep more data while a path runs. [Speed](speed.md) says how much.

## Build objects and group

Braces build an object. The keys are strings.

```jsonata
orders[0].{"id": id, "total": $sum(lines.(price * quantity))}   /* {"id": "A1", "total": 25} */
```

Braces **right after a path, without a dot**, make one object for the whole path and group by the key. For each key, the expression of the value sees all the values with that key.

```jsonata
orders{customer: $count($)}                    /* {"Ada": 2, "Bob": 1} */
orders{customer: [id]}                         /* {"Ada": ["A1", "A3"], "Bob": ["A2"]} */
orders{customer: lines{product: quantity}}
/* {"Ada": {"pen": 2, "ink": 1, "eraser": 4}, "Bob": {"book": 3}} */
```

The keys are in the order in which they were met first. A key that is not a string is the error `T1003`. The same key from two pairs is the error `D1009`.

## Sort

`^( )` sorts. `<` is ascending and is the default, `>` is descending. Values that are equal keep their order.

```jsonata
orders.lines^(price).product                        /* ["eraser", "ink", "book", "pen"] */
orders.lines^(>quantity, product).product           /* ["eraser", "book", "pen", "ink"] */
orders^(>$sum(lines.(price * quantity))).id         /* ["A1", "A2", "A3"] */
```

## Operators

From the ones that bind first to the ones that bind last:

| Operators | Meaning |
| --- | --- |
| `.` `[ ]` `{ }` `( )` `@` `#` | step, predicate, grouping, call, variables of a path |
| `*` `/` `%` | multiply, divide, remainder |
| `+` `-` `&` | add, subtract, join as strings |
| `=` `!=` `<` `<=` `>` `>=` `in` `^( )` `~>` `?:` `??` | compare, is in an array, sort, chain, defaults |
| `and` | |
| `or` | |
| `..` `? :` | range inside brackets, condition |
| `:=` | give a value to a variable |

```jsonata
1 + 2 * 3                  /* 7 */
-7 % 3                     /* -1 */
"a" & 1 & true & missing   /* "a1true" */
"ink" in orders.lines.product                      /* true */
[1, 2] = [1, 2]            /* true */
missing > 1                /* nothing */
"a" > 1                    /* T2009 */
"1" + 1                    /* T2001 */
```

- `+ - * / %` need numbers. There is no silent conversion: use `$number`. When a side is nothing, the result is nothing.
- `/` divides after a value, and starts a pattern where a value is expected: `a / b` and `$match(a, /b/)`.
- `*` and `%` are also a wildcard and a parent, where a value is expected.
- `and`, `or` and `? :` use the truth of `$boolean`: `false`, `null`, 0, `""`, `[]`, `{}`, nothing, and an array with only such values are false.

## Conditions and defaults

```jsonata
orders.(customer = "Ada" ? id)              /* ["A1", "A3"] */
orders[0].(lines[1] ? "many" : "one")       /* "many" */
missing ?? "none"                           /* "none" */
`odd name` ?? "none"                        /* null */
`odd name` ?: "none"                        /* "none" */
```

`??` replaces nothing. `?:` replaces every value that is false.

## Variables, blocks and functions

Parentheses hold several expressions with `;` between them. The value is that of the last one. A variable lives until its parentheses end. An inner one can hide it, but cannot change it.

```jsonata
($rate := 0.2; $net := 50; $net * (1 + $rate))     /* 60 */
($x := 1; ($x := 2); $x)                           /* 1 */
```

`function($a, $b){ … }` makes a function, and `λ` is a shorter word for it. A function sees the variables around the place where it was written, and it keeps them. It can call itself through its variable.

```jsonata
($times := function($n){ function($x){ $x * $n } }; $double := $times(2); $double(21))   /* 42 */
($fact := function($n){ $n < 2 ? 1 : $n * $fact($n - 1) }; $fact(10))                    /* 3628800 */
($even := function($n){ $n = 0 ? true : $odd($n - 1) };
 $odd := function($n){ $n = 0 ? false : $even($n - 1) };
 $even(50001))                                                                           /* false */
```

The last thing that a function does can be another call. Such a *tail call* takes no more depth, so a loop of this kind can run as long as the [limits](limits.md) allow.

A question mark in a call leaves an argument open and gives a function. `~>` gives the value on its left as the first argument to the function on its right. Between two functions, it makes one function of them.

```jsonata
($first := $substring(?, 0, 1); orders.customer.$first($))           /* ["A", "B", "A"] */
orders.lines.price ~> $sum() ~> $string()                            /* "23" */
($shout := $trim ~> $uppercase; $shout("  ada "))                    /* "ADA" */
```

A signature after the parameters checks the arguments: see [Functions](functions.md#signatures).

```jsonata
($twice := function($n)<n:n>{ $n * 2 }; $twice("a"))    /* T0410 */
```

## Change a copy

`| place | changes | deletes |` is a function that changes a copy of its argument. `place` selects objects. `changes` gives an object, which is merged into each of them. `deletes`, which can be left out, names the fields to take away. The current value of each part is the object that was selected.

```jsonata
orders[1] ~> |lines|{"price": price + 1}, "quantity"|
/* {"id": "A2", "customer": "Bob", "day": "2026-03-04", "lines": [{"product": "book", "price": 8}]} */
```

The input is never changed. An object that is in the input at two places is two objects in the copy: a change at one place does not show at the other one.

## Text with expressions in it

A template holds expressions between braces. It begins with `«` and ends with `»`, or with `<<` and `>>`. A template can be inside an expression of another one. Write `\{` and `\}` for the braces themselves.

```jsonata
orders[0].«Order {id} of {customer}»                    /* "Order A1 of Ada" */
orders[0].<<{id}: {$join(lines.<<{product}>>, ", ")}>>  /* "A1: pen, ink" */
```

## Literals and comments

```jsonata
'single' & "double"           /* "singledouble" */
"tab\u0009"                   /* "tab\t" */
1.5e3                         /* 1500 */
[true, false, null]           /* [true, false, null] */
/a+/i("xAAy").match           /* "AA" */
```

A comment is between `/*` and `*/`. It can be wherever a space can be.
