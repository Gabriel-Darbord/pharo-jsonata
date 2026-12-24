# See each stage

A path that gives the wrong values is easier to understand when you see what each of its stages selected. `trace:` evaluates the expression once, and remembers this.

```smalltalk
orders := JSONataExamples new orders.
trace := (JSONata compile: 'orders.lines[0].product') trace: orders.
trace result. "#('pen' 'book' 'eraser')"
trace stages collect: [ :stage | stage label -> stage count ] as: Array. "{'orders'->3. 'lines'->4. 'lines[0]'->3. 'product'->3}"
```

`lines[0]` has 3 values: the first line of each order. With parentheses around the path, the predicate sees all the lines:

```smalltalk
trace := (JSONata compile: '(orders.lines)[0].product') trace: orders.
trace result. "'pen'"
```

## In the inspector

Inspect a trace: `(JSONata compile: '…') trace: input`, or `JSONataExamples new traceOfFirstLines`. These panes come with the package `JSONata-Inspector`:

- **Stages** has the paths and their stages as a tree, with the number of values and the values. A path inside a stage, such as the one in a predicate, is below this stage. Select a stage to see all of its values, and what `@` and `#` gave to each of them.
- **Result** is the value of the expression.
- A `JSONataError` shows the **Place** in the expression.

## Nothing runs again

A trace holds the values that were noted while the expression ran. To look at it evaluates nothing and calls no block. So a block with an effect has this effect once:

```smalltalk
calls := 0.
counted := JSONata compile: 'orders.$note(id)'.
counted define: 'note' as: [ :id | calls := calls + 1. id ].
trace := counted trace: orders.
trace stages second items. "#('A1' 'A2' 'A3')"
trace result. "#('A1' 'A2' 'A3')"
calls. "3"
```

## When it fails

`trace:` does not signal the error. The trace holds it, together with the stages before it:

```smalltalk
failed := (JSONata compile: 'orders.lines.(price + product)') trace: orders.
failed hasFailed. "true"
failed error code. "'T2002'"
(failed stages first: 2) collect: [ :stage | stage count ] as: Array. "#(3 4)"
```

## What a trace keeps

- A trace keeps the first 10,000 values of all of its stages together, so that it stays small. `count` is always the real number of a stage, and `isComplete` says whether nothing was left out.
- The values are the objects of the input, not copies. If your program changes the input later, the trace shows the change.
- The same path can be evaluated many times, for example inside a function. Each time has its own `JSONataTracedPath`.
- A trace makes the evaluation slower. `evaluate:` does not pay for it.
