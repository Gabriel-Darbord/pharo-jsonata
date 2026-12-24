# Compatibility

This library follows [jsonata 2.3.3](https://github.com/jsonata-js/jsonata/tree/b0e8c8b391ea95ad803430dc9b2b9696a603b326), commit `b0e8c8b`, which this page calls the reference. This page says how this is checked, and lists each difference that is known.

## The test suite of the reference

The suite is stored without any change in [`conformance/test-suite`](../conformance/README.md). `JSONataSuiteTest` runs **every case**, and none is skipped:

| | |
| --- | --- |
| Directories of groups | 103 |
| JSON files in them | 1,414 |
| Cases | 2,020 |
| … that give a result | 1,553 |
| … that give nothing | 139 |
| … that expect a code | 296 |
| … that expect an error object | 32 |
| Expressions in their own file | 28 |

- A test checks these numbers, and another one compares the SHA-256 of each file with [the list](../conformance/test-suite.sha256). A file that is changed, replaced, missing or added makes the tests fail. So do a file that cannot be read, a dataset that does not exist, and a case without an expectation.
- A case that says the same as another one makes the tests fail too. The reference itself has 8 of them, and the test names these.
- A result is compared with the types of its values. The order of the keys of an object does not count, as in the runner of the reference.
- For an error, the code is compared, and each other field that the case names: the token, the position, the value.
- The 11 cases with a time limit get the limits of the case: its depth, and its time. The runner of the reference sets both in the same way. When such a case expects an error, only the error of that limit is right.
- An error of the test runner, a wrong exception or a limit of this library never counts as an expected error.
- Each case that gives a result runs a second time with the [trace](inspector.md), which must give the same.

All of them pass. No case of the suite was found to be wrong.

## Generated expressions

[`tools/generate.js`](../tools/README.md) makes expressions and inputs from a seed, and asks the reference under Node for the results. The library is compared with it: the result with its types and the order of its keys, whether there is a result at all, or the code and the position of the error.

- CI makes 10,000 cases from the seed 1 and compares all of them on one version of Pharo. A stored sample of 1,000 cases runs on every version.
- Each difference that was found was made smaller by a program, and is kept in `conformance/differential/counterexamples.jsonl`. A test runs them.
- Two tests damage the library on purpose. In one, a sequence of one value is no longer that value. In the other, a variable is missing. The comparison must find both.
- `$now`, `$millis`, `$random` and `$shuffle` do not give the same twice. They are not generated, and have tests of what is always true: one time in one evaluation, numbers from 0 to 1, the same values in another order.

A few generated cases are left out, because the reference itself fails on them. The first line of the file counts them, with the reason.

## Nothing, and numbers

| JavaScript | Pharo |
| --- | --- |
| `undefined` | `JSONata undefined` |
| `null` | `nil` |
| a number | An `Integer` when it is whole and at most 2^53, otherwise a `Float`. The input keeps its own classes. |
| an integer beyond 2^53 | Passed through as it is, with all of its digits. JavaScript has already lost some of them when it reads the JSON. It becomes a double as soon as it is computed with. |
| `-0` | Kept inside an evaluation, so `1 / -0` is negative infinity. As a result it is `0`. |
| `Infinity`, `NaN` | The same floats. JSON cannot write them. |
| an array, a sequence | `Array` |
| an object | `OrderedDictionary` |
| a function | `JSONataCallback` |

An object of JavaScript puts keys that look like an index, such as `"10"`, first and in the order of the numbers. The objects that an expression makes do the same here.

## Differences

### Where the reference depends on chance or has a fault

| Expression | Reference | Here |
| --- | --- | --- |
| Several parts of one array or object fail | evaluates them side by side: the error that needs the fewest steps | from left to right: the first one |
| `items{name: $count($)}` when `items` is `[]` | adds an empty value to the array of the input | does not change the input |
| A pattern on the left of `?:` | loses the pattern, then fails or never ends | works |
| `$fromMillis(0, "[q1]")` | writes the text `undefined` | `D3133` |
| `$formatInteger(1 / 0, "001")` | writes `Infinity` | `D1001` |
| `$replace("a", "a", function($m){"b"})` | writes the source of a function of JavaScript | `D3012` |
| `/un/()` | searches in the text `undefined` | nothing |
| `/1/(123)` | searches in the text of the number | `T0410` |

### Where the reference is stopped by JavaScript

| Expression | Reference | Here |
| --- | --- | --- |
| `/a/ii`, `/+a/` | an exception of JavaScript | `P3001`, with a place |
| `$sift({"a": 1})` | an exception of JavaScript | `T0410` |
| `$ ~> \|**\|{"zz": 1}\|` when the pattern selects a `null` | an exception of JavaScript | leaves the `null` as it is |
| A wrong signature of a function | sometimes an exception | `S0401`, `S0402` or `P3002` |

### Functions

| Expression | Reference | Here |
| --- | --- | --- |
| `($f := $substring(?, 0, 1); $f({}))` | does not check the arguments of its own functions after a partial application | `T0410` |
| `$string(?)` | `S0208` | a function |
| `$power(7, 19)` | the last digit depends on the computer: Node 24 gives 11398895185373142 on a Mac with an ARM processor, and 11398895185373144 on the Linux machine of CI | the exact power, rounded once: 11398895185373144 |
| `$toMillis("2018.5")` | leaves the text to JavaScript, which guesses, and uses the time zone of the computer | `NaN` |
| A separator of two characters in `$formatNumber` | is taken, and another fault is found later | `P3003` |

### Patterns

[Regular expressions](regular-expressions.md) has the whole list of what a pattern can have. Two groups with the same name, and flags inside a pattern, are not there. When a pattern has ten groups or more, the reference reads `$ 1`, with a space, as `$1` in a replacement. Here the `$` stays.

### Places of errors

- A place counts characters. An emoji counts as one, and as two in the reference.
- After `~> $f`, the reference can report the place of an earlier call of the same function. Here it is the place of this call.
- Some errors have no place in the reference. Here each one has one.

### Texts of errors

The reference writes the whole value in the text of an error. Here a long value is cut after 1,000 characters, because its text could fill the memory.

### Codes that do not happen

`S0205` and `S0206` are for faults inside the reference. `S0500` is for its mode that goes on after an error of syntax. `D1010` is about prototypes of JavaScript. They are in the [list of codes](errors.md), and no expression gives them here.

### Not there

- The mode `recover` of the parser, which gives a tree and a list of errors for an editor.
- Another engine for patterns (`RegexEngine`), and functions of the program that answer a promise.
- `ast()`: the tree of an expression is private here.

## Run the tests

Load the group `Tests` from a clone of the repository, because the tests read its files:

```st
Metacello new
	baseline: 'JSONata';
	repository: 'tonel://path/to/pharo-jsonata/src';
	load: 'Tests'
```

Then run the package `JSONata-Tests` in the test runner. The tests also run the examples in the comments of the classes and on these pages.

For the large comparison, make the file, and give its path in the environment variable `JSONATA_DIFFERENTIAL` before Pharo starts:

```bash
npm ci --prefix tools
node tools/generate.js 1 10000 > cases.jsonl
```
