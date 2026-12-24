# Use the library

The tests run the examples of this page. The comment after an expression is its value.

## Compile once, evaluate many times

```smalltalk
total := JSONata compile: '$sum(lines.(price * quantity))'.
total evaluate: (STONJSON fromString: '{"lines": [{"price": 10, "quantity": 2}, {"price": 5, "quantity": 1}]}'). "25"
total evaluate: (STONJSON fromString: '{"lines": [{"price": 7, "quantity": 3}]}'). "21"

JSONata evaluate: 'a + b' on: (STONJSON fromString: '{"a": 1, "b": 2}'). "3"
```

A compiled expression never changes when it is evaluated, and neither does the input. One evaluation knows nothing of another one. So several processes can evaluate the same expression at the same time, when nobody changes its variables, its functions or its limits meanwhile.

An expression can also start with no input. Give `nil` for `null`, or `JSONata undefined` for nothing at all.

## Input

Any library that gives the usual collections works. Nothing is copied or converted before the evaluation.

| JSON | Pharo |
| --- | --- |
| object | any kind of `Dictionary`, with strings or symbols as keys |
| array | an `Array`, an `OrderedCollection`, or another sequence |
| string | a `String` or a `Symbol` |
| number | any `Number`. Fractions and decimals become floats when an expression computes with them. |
| `true`, `false`, `null` | `true`, `false`, `nil` |

Any other object is the error `P2001` when the expression meets it. An expression never sends a message of its own choice to an object.

`STONJSON fromString:` and `NeoJSONReader fromString:` both give such values, and an expression gives the same result for both. Both make a plain `Dictionary` for an object, which does **not** keep the order of the keys. This order shows in the result of `*`, `$keys`, `$each` and in the text of `$string`. To keep it with NeoJSON:

```st
(NeoJSONReader on: '{"b": 1, "a": 2}' readStream)
	mapClass: OrderedDictionary;
	next
```

## Result

A result is made of `Array`, `OrderedDictionary`, strings, numbers, booleans and `nil`. `STONJSON toString:` and `NeoJSONWriter toString:` accept it.

```smalltalk
report := JSONata evaluate: '{"names": customers.name, "none": null}' on: (STONJSON fromString: '{"customers": [{"name": "Ada"}, {"name": "Bob"}]}').
report at: 'names'. "#('Ada' 'Bob')"
report at: 'none'. "nil"
```

- **Nothing** is `JSONata undefined`, and not `nil`, which is `null`. There is only one such object, so compare it with `==`.
- Parts of the input that go into the result are the same objects, not copies. If your program then changes the result, copy it before, or use `$clone` in the expression.
- A sequence of one value is that value. An expression that must always give an array ends with `[]`, or stands in brackets.
- A function that an expression gives as its result is a `JSONataCallback`, which understands `value:`.

```smalltalk
(JSONata evaluate: 'missing' on: nil) == JSONata undefined. "true"
JSONata evaluate: 'names[$ = "Ada"]' on: { 'names' -> #('Ada' 'Bob') } asDictionary. "'Ada'"
JSONata evaluate: 'names[$ = "Ada"][]' on: { 'names' -> #('Ada' 'Bob') } asDictionary. "#('Ada')"
```

## Variables

A variable that stays is given with `bind:to:`. The variables of one evaluation are given with it. Names are written without the dollar.

```smalltalk
price := JSONata compile: '$net * (1 + $rate)'.
price bind: 'rate' to: 0.5.
price evaluate: nil with: { 'net' -> 10 } asDictionary. "15"
price evaluate: nil with: { 'net' -> 10. 'rate' -> 0 } asDictionary. "10"
```

An expression that gives a value to one of these names hides it, for itself and for this evaluation only.

## Functions of your program

An expression can call a block when you register it. It cannot reach anything else of Pharo.

```smalltalk
greeting := JSONata compile: 'names.$greet($, "Hello")'.
greeting define: 'greet' as: [ :name :word | word , ' ' , name ].
greeting evaluate: { 'names' -> #('Ada' 'Bob') } asDictionary. "#('Hello Ada' 'Hello Bob')"
```

- The block gets plain values. A missing argument is `JSONata undefined`. Arguments that are too many are dropped.
- A function of the expression arrives as a `JSONataCallback`. It understands `value:` and works while the evaluation runs, and also after it. After it, each call has the whole of the [limits](limits.md) of the expression, and `$now()` still gives the time of that evaluation. Several processes can call it at the same time.
- You can give such a function to another expression, with `bind:to:` for example. It keeps its own variables, but it works for the expression that calls it: the limits and the time are those of that expression.
- What the expression made is copied for each call of the block. `$map`, `$filter`, `$single`, `$each`, `$sift` and `$reduce` copy the whole array or object, which is their last argument, only once. Any other large value that you give to a block again and again costs a copy each time: see [Speed](speed.md#what-a-block-costs).
- The block must give a value of the table above, or `JSONata undefined`. Anything else is the error `P2001`.
- An error in the block is not changed: it goes to your program as it is.
- The block must not change its arguments: they can be parts of the input.
- No [limit](limits.md) stops a block while it runs.

With a [signature](functions.md#signatures), the arguments are checked before the block runs:

```smalltalk
half := JSONata compile: '$half(text)'.
half define: 'half' as: [ :n | n / 2 ] signature: '<n-:n>'.
half evaluate: { 'text' -> 'four' } asDictionary. "JSONataError: Argument 1 of function ""half"" does not match function signature"
```

## Time and chance

One evaluation sees one time. `$now()` and `$millis()` give the same moment, wherever they are and however long the evaluation runs. The next evaluation takes the time again. To fix the time, or the random numbers, for a test:

```smalltalk
stamp := JSONata compile: '$now()'.
stamp timestamp: (DateAndTime fromString: '2026-01-02T03:04:05Z').
stamp evaluate: nil. "'2026-01-02T03:04:05.000Z'"

dice := JSONata compile: '$random()'.
dice random: (Random seed: 42).
(dice evaluate: nil) between: 0 and: 1. "true"
```

## Update without changing the input

```smalltalk
examples := JSONataExamples new.
raised := examples raisedPrices.
(JSONata evaluate: 'orders.lines[product = "pen"].price' on: raised). "11"
(JSONata evaluate: 'orders.lines[product = "pen"].price' on: examples orders). "10"
```

`JSONataExamples` has more of them, for totals, groups, joins and sorting. Look at its methods.

## Expressions of strangers

Text that comes from outside your program is only read by the parser of this library. It is never compiled as Pharo code. Set [limits](limits.md) before you evaluate it:

```smalltalk
endless := JSONata compile: '($f := function(){ $f() }; $f())'.
endless limits: (JSONataLimits strict steps: 10000; yourself).
endless evaluate: nil. "JSONataError: The evaluation needed more than 10000 steps"
```
