# Speed

Each expression was compiled once, and evaluated on the same data here and in the reference, jsonata 2.3.3 with Node 26. The table has the best time of five runs. This was on a laptop with an Apple processor that also did other work, so take the numbers as an order of size.

| Expression | Data | Reference | This library, Pharo 14 |
| --- | --- | --- | --- |
| `quantity * price`, evaluated for each row | 100,000 rows | 137 ms | 225 ms |
| `rows.id` | 100,000 rows | 13 ms | 21 ms |
| `rows[quantity > 5 and price < 20].id` | 100,000 rows | 106 ms | 87 ms |
| `$sum(rows.(quantity * price))` | 100,000 rows | 140 ms | 146 ms |
| `rows.{"id": id, "total": quantity * price}` | 100,000 rows | 238 ms | 758 ms |
| `rows^(>price, id).id` | 100,000 rows | 1597 ms | 526 ms |
| `rows{customer: $sum(quantity)}` | 100,000 rows, 1,000 groups | 78 ms | 142 ms |
| `rows{"all": {"count": $count($), …}}` | 100,000 rows, one group | 20679 ms | 188 ms |
| `$map(rows, function($row, $i){$row.price + $i})` | 100,000 rows | 139 ms | 113 ms |
| `$reduce(rows.quantity, function($a, $b){$a + $b})` | 100,000 rows | 79 ms | 52 ms |
| `$count(rows[$contains(customer, /^c[0-9]7$/)])` | 100,000 rows | 140 ms | 314 ms |
| `$ ~> \|rows[quantity = 1]\|{"price": price * 2}, "region"\|` | 100,000 rows | 174 ms | 1200 ms |
| `$sum(**.value)` | 1,000 levels, 50 values in each | 14 ms | 50 ms |
| a function that calls itself for each level | 1,000 levels | 3 ms | 3 ms |
| `$length($string($))` | 1,000 levels, 50 values in each | 12 ms | 43 ms |

- Most expressions take between half and three times the time of the reference.
- New objects are slower here: an `OrderedDictionary` costs more than an object of JavaScript. This is also what makes the change of a copy slow, since it copies the whole input.
- The reference makes a new array each time that it adds a value to a group. One large group takes it a time that grows with the square of the number of values. It was run once.
- Compile an expression once and keep it, when you evaluate it often.

## What the parent and the variables of a path cost

A step normally needs only its values. With `%`, `@$v` or `#$v` in a path, each value must know where it came from. The library then keeps, for **each value of each stage**, one more object. It holds the value, the values of the variables, and the object of the value before it. They stay until the whole path has ended.

1,000 orders with 100 lines each, which is 100,000 lines:

| Expression | Reference | This library |
| --- | --- | --- |
| `orders.lines.{"line": id, "order": 1}` | 137 ms | 703 ms |
| `orders.lines.{"line": id, "order": %.id}` | 276 ms | 948 ms |
| `orders@$o.$o.lines.{"line": id, "order": $o.id}` | 271 ms | 964 ms |
| `orders#$o.lines.{"line": id, "order": $o}` | 209 ms | 839 ms |
| `orders@$o.customers@$c[$c.id = $o.customer].{…}`, 500 orders with 200 customers | 198 ms | 247 ms |

The new objects hide a part of the cost. So here is the same with a number for each line, and with the memory that was allocated:

| Expression, inside `$count( )` | Reference | This library | Allocated |
| --- | --- | --- | --- |
| `orders.lines` | 1 ms | 1 ms | 3 MB |
| `orders.lines.(id)` | 60 ms | 76 ms | 158 MB |
| `orders.lines.(%.id)` | 141 ms | 141 ms | 246 MB |
| `orders@$o.$o.lines.($o.id)` | 170 ms | 135 ms | 222 MB |
| `orders#$o.lines.($o)` | 108 ms | 46 ms | 73 MB |

So a parent or a variable makes a step take about twice the time and half as much memory again. What to do when this matters:

- Read what you need from the order in the step where the order is the current value: `orders.($id := id; lines.{"line": id, "order": $id})`. No context is kept.
- Filter first. A predicate before `@` or `#` makes fewer contexts.
- A join written with `@` compares each order with each customer. For large data, group one side once, and look the other side up: `($by := customers{$string(id): $}; orders.{"order": id, "name": $lookup($by, $string(customer)).name})`.

## What a block costs

A [block of your program](usage.md#functions-of-your-program) gets plain collections. The arrays and the objects of the input are given as they are. Those that the expression made are copied, with all that they contain, at each call.

- `$map(rows.{"v": v}, $block)` copies each object once. The time grows with the number of rows, also when the block takes the whole array as its third argument: this array is copied once for all the calls.
- `($all := rows.{"v": v}; rows.$block(v, $all))` copies the whole array for each row. The time grows with the square of the number of rows. Give the array once, and let the block go through it, or write this function in the expression.

A function of the language copies nothing, also when it comes from another expression.

## Measure it again

In Pharo, with the group `Tests` loaded:

```st
JSONataBenchmark new report
```

For the reference:

```bash
npm ci --prefix tools
node tools/benchmark.js
```

Both read the expressions of [`conformance/large/workloads.json`](../conformance/large/workloads.json) and make the same data. A test compares each result with the one of the reference.
