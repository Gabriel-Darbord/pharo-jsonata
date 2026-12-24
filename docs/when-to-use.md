# When to use it

Use JSONata when **a nested answer must become other data**: another shape, with groups, totals, joins or new names. It is a good choice when:

- the transformation is text, such as a field of a configuration, and changes without a new release of the program
- the same transformation runs in a program in JavaScript
- a chain of `collect:`, `select:` and `groupedBy:` on dictionaries becomes hard to read

## When something else is better

| You want to | Use |
| --- | --- |
| read JSON text, write it, or map it to your classes | `STONJSON` in Pharo, or [NeoJSON](https://github.com/svenvc/NeoJSON) |
| know *where* values are, change them in place, or delete them | [pharo-jsonpath](https://github.com/Gabriel-Darbord/pharo-jsonpath) |
| let users write conditions on the objects of your program | [pharo-cel](https://github.com/Gabriel-Darbord/pharo-cel) |
| transform millions of rows as fast as possible | a method of Pharo |

**NeoJSON** comes before and after. It makes dictionaries, arrays or your own objects from text, and text from them. It does not select, group or compute. An expression takes what it read, and gives what it writes: see [Use the library](usage.md).

**JSONPath** answers *where*. `$.orders[?@.total > 100]` gives the values with their locations, and can edit exactly those places. It cannot build an object with another shape, and has no arithmetic and no groups. JSONata gives new values and forgets where they were. Its transform operator changes a copy, and never the document.

**CEL** answers *whether*. A rule is checked against declared types before it runs, reads the objects of your program, always ends, and has a cost that can be estimated. JSONata has functions that call themselves, so an expression can run for ever if you set no [limits](limits.md), and a wrong type is found only when it is met. Take CEL for the rules of an application, and JSONata for the data that goes into it or comes out of it.

**A method of Pharo** is much faster than an expression, has your classes and the debugger. If your own team writes the transformation and nobody else needs it, a method is the better choice.
