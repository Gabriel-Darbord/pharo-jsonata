# JSONata for Pharo

[![Pharo](https://img.shields.io/badge/Pharo-13--15-%23aac9ff.svg)](https://github.com/pharo-project/pharo)
[![CI](https://github.com/Gabriel-Darbord/pharo-jsonata/actions/workflows/ci.yml/badge.svg?branch=main&event=push)](https://github.com/Gabriel-Darbord/pharo-jsonata/actions/workflows/ci.yml?query=branch%3Amain+event%3Apush)

[JSONata](https://jsonata.org) is a language that queries JSON and builds new JSON from it. One expression can filter, join, group, sort and compute, and it gives exactly the data that your program wants.

The same expression runs in JavaScript. This library follows [version 2.3.3](docs/compatibility.md) of the JavaScript implementation and passes its whole test suite. It is written in Pharo only, and needs no other project.

## Example

Take orders with several lines:

```json
{"orders": [
	{"id": "A1", "customer": "Ada", "lines": [
		{"product": "pen", "price": 10, "quantity": 2},
		{"product": "ink", "price": 5, "quantity": 1}]},
	{"id": "A2", "customer": "Bob", "lines": [
		{"product": "book", "price": 7, "quantity": 3}]},
	{"id": "A3", "customer": "Ada", "lines": [
		{"product": "eraser", "price": 1, "quantity": 4}]}]}
```

This expression groups them by customer and computes the totals:

```jsonata
orders{customer: {
	"orders": $count($),
	"total": $sum($.lines.(price * quantity))
}}
/* {"Ada": {"orders": 2, "total": 29}, "Bob": {"orders": 1, "total": 21}} */
```

In Pharo, compile an expression once, and evaluate it on as many inputs as you like. `JSONataExamples` holds the orders above:

```smalltalk
orders := JSONataExamples new orders.
totals := JSONata compile: 'orders{customer: $sum($.lines.(price * quantity))}'.
(totals evaluate: orders) at: 'Ada'. "29"

JSONata evaluate: 'orders.lines[price > 6].product' on: orders. "#('pen' 'book')"
```

The input and the result are ordinary dictionaries, arrays, strings and numbers, such as `STONJSON` and NeoJSON read and write.

## Load it

In Pharo 13 or later:

```st
Metacello new
	baseline: 'JSONata';
	repository: 'github://Gabriel-Darbord/pharo-jsonata:main/src';
	load
```

This loads the library, its panes for the inspector and the examples. `load: 'Core'` loads the library only. `load: 'Tests'` adds the tests.

## What it does not cover

- **Reading and writing JSON text.** Use `STONJSON`, which is in Pharo, or [NeoJSON](https://github.com/svenvc/NeoJSON).
- **Places in a document.** An expression gives values, and does not say where they were. [JSONPath](https://github.com/Gabriel-Darbord/pharo-jsonpath) does.
- **Rules of an application.** An expression has no types that are checked before it runs. [CEL](https://github.com/Gabriel-Darbord/pharo-cel) does this. [When to use it](docs/when-to-use.md) compares them.
- **Your objects.** An expression reads JSON values only. It sends no message to an object, and reaches no file and no network. It can call the blocks that you give to it.
- **Some corners of JavaScript.** [Compatibility](docs/compatibility.md) lists each known difference.

## Documentation

- [Write expressions](docs/language.md): the language, from a path to a transformation.
- [Functions](docs/functions.md): the standard library, signatures, numbers, dates and formats.
- [Regular expressions](docs/regular-expressions.md): what a pattern can have, and what it means.
- [Use the library](docs/usage.md): inputs, results, variables, blocks, time and chance.
- [Errors](docs/errors.md): what an error tells, and every code.
- [Limits](docs/limits.md): what stops an expression, and what does not.
- [See each stage](docs/inspector.md): the trace of a path, and the inspector.
- [Speed](docs/speed.md): beside the JavaScript implementation, and what the parent operator costs.
- [When to use it](docs/when-to-use.md), and when something else is better.
- [Compatibility](docs/compatibility.md): the suite, the comparison with JavaScript, and the differences.
- [Changelog](CHANGELOG.md)

## License

[MIT](LICENSE). The folder [`conformance`](conformance/README.md) holds the test suite of the JavaScript implementation, with its own MIT licence.
