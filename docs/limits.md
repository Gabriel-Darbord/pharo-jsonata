# Limits

An expression can call itself, so it can run for ever, or fill the memory. Limits stop it. This page says what each limit covers, and what no limit covers. The tests run the examples.

```smalltalk
expression := JSONata compile: '[1..100000].($ * $)'.
expression limits: (JSONataLimits new
	steps: 5000;
	yourself).
expression evaluate: nil. "JSONataError: The evaluation needed more than 5000 steps"
```

| Limit | What it counts | Error | Default | `JSONataLimits strict` |
| --- | --- | --- | --- | --- |
| `steps:` | Each part of an expression, each time that it is evaluated. Each value that a function of the library goes through. Each move of the pattern engine. | `P1001` | none | 1,000,000 |
| `depth:` | How deep evaluations are inside each other: a call that is not a tail call, and the parts of an expression. One call can take several levels. A function that another function calls, such as the one given to `$map`, takes one level more. | `D1011` | 10,000 | 1,000 |
| | How deep a value is that is searched with `**`, compared, copied or written. | `P1003` | | |
| `length:` | The values of one sequence or array that the evaluation makes. | `D2015` | 10,000,000 | 100,000 |
| | The characters of a string, and the size of the whole result. | `P1002` | | |
| | The choices that a pattern keeps for later. | `P1004` | | |
| `milliseconds:` | The time since the evaluation began. | `D1012` | none | 2,000 |

- `nil` takes a limit away.
- The defaults only protect the memory of the image. For an expression that you did not write, use `JSONataLimits strict` or limits of your own.
- `D1011`, `D1012` and `D2015` are the codes of the reference for the same limits.
- `error isLimit` is true for all of them. The language cannot catch an error, and `$eval` lets these ones pass, so they always reach your program.

```smalltalk
deep := JSONata compile: '($sum := function($n){ $n = 0 ? 0 : $n + $sum($n - 1) }; $sum(1000))'.
deep evaluate: nil. "500500"
deep limits: JSONataLimits strict.
([ deep evaluate: nil ] on: JSONataError do: [ :error | error code ]). "'D1011'"
```

## All of the work of one evaluation counts together

- **Functions that call themselves.** A tail call takes no depth, but it takes steps. A loop of tail calls that never ends is stopped by `steps:` or `milliseconds:` only.
- **Functions given to functions.** `$map`, `$sort`, `$reduce`, `$replace` and the others count each call. The function works inside them, so a recursion that goes through one of them always takes depth, even with tail calls. The same is true for `~>` between functions and for partial applications.
- **`$eval`.** The text is compiled, and then its evaluation goes on with the counts of the evaluation around it. It does not get new limits.
- **Patterns.** A pattern that tries very many ways is stopped by `steps:` and `milliseconds:`. The engine does not call itself, so a long text cannot fill the stack.
- **Functions that call each other through the program.** When a block calls a function that it received, the work counts for the evaluation that is running, and it takes depth. This is also true for a function that comes from another expression.
- **Functions of another expression.** A function works for the expression that calls it, and uses the limits of that expression. The limits of the expression that made it do not count there.
- **Values that hold themselves.** JSON has none, but the collections of a program can. `**` and `$string` stop at the depth.

A function that an expression gives back to your program can be called after the evaluation. Each such call has the whole of the limits that the expression had: the steps start at zero, and the time starts at the call. Several processes can call the function at the same time, and each call counts for itself. The handler of an error can call it too, for example to give a default value when another expression has reached a limit.

```smalltalk
count := JSONata compile: '($count := function($n){ $n = 0 ? "done" : $count($n - 1) }; $count)'.
count limits: (JSONataLimits new
	steps: 100;
	yourself).
function := count evaluate: nil.
(1 to: 50) allSatisfy: [ :each | (function value: 5) = 'done' ]. "true"
function value: 1000. "JSONataError: The evaluation needed more than 100 steps"
```

Two limits are fixed. `1..n` makes at most 10,000,000 numbers (`D2014`), as in the reference. The text of an expression can have 2,000 levels inside each other (`P1003`), and this is checked by `compile:`.

The text of an error stays short. A value that an error speaks about can be very large, so the message shows at most the first 1,000 characters of its JSON, and then `...`. `error value` answers the whole value: be careful when you write it to a log. A text that the expression itself gives to `$error` or `$assert` is not cut, and `length:` covers it.

## What no limit covers

- **A block of your program.** The library calls it and waits. The time is looked at again when the block has ended. If a block can be slow, it needs a limit of its own. When a block evaluates an expression with `evaluate:`, that is a new evaluation, with its own limits. So a recursion that goes through `evaluate:` in a block has no limit.
- **One operation of Pharo.** The time is looked at between the steps. A single step such as a sum of very large numbers, the sort of an array without a function, or the copy of a long string is not interrupted. `length:` keeps such an operation small. So `milliseconds:` can be passed by a little.
- **The text of the expression.** Reading it takes time that grows with its length. If strangers send expressions, refuse the ones that are too long.
- **The input.** Your program made it. Its size is not checked, only what is made of it.
- **The memory as a whole.** `length:` is for one array or string. An expression can make many of them, one for each few steps, so `steps:` bounds their number.
- **The other processes of the image.** An evaluation runs in the process that called it, with its priority.
