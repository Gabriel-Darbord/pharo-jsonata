# Errors

An expression that is wrong, or that fails, signals a `JSONataError`. This page says what it tells, and lists every code. The tests run the examples.

```smalltalk
error := [ JSONata evaluate: 'price * "2"' on: { 'price' -> 10 } asDictionary ]
	on: JSONataError
	do: [ :signalled | signalled ].
error code. "'T2002'"
error messageText. "'The right side of the ""*"" operator must evaluate to a number'"
error value. "'2'"
{ error start. error stop. error line. error column }. "#(1 11 1 1)"
```

## What an error knows

| Message | Answer |
| --- | --- |
| `code` | which error it is |
| `messageText` | what went wrong, with the names and the values. Of a long value, only the first 1,000 characters are shown, and then `...`. |
| `position` | the place that the reference reports: how many characters were read when the token of the error ended. When functions were running, it is the place of the outermost call. |
| `start`, `stop` | the first and the last character of the smallest expression that failed. The first character of the text is 1. |
| `line`, `column` | the place of `start` |
| `excerpt` | that line of the expression, with the part underlined |
| `calls` | the positions of the calls of functions that were running, from the outermost |
| `token`, `value`, `value2`, `index` | what the message speaks about, when there is something. A value is there as a whole. |
| `cause` | the error inside, when `$eval` failed |
| `isLimit` | whether a [limit](limits.md) stopped the evaluation |

```smalltalk
source := '($twice := function($n){
	$n * 2
};
$twice("a"))'.
error := [ JSONata evaluate: source on: nil ]
	on: JSONataError
	do: [ :signalled | signalled ].
error line. "2"
error excerpt lines second trimBoth. "'^^^^^^'"
```

- The errors of the syntax are signalled by `compile:`, the others by `evaluate:`. When an expression has several errors of syntax, you get the first one.
- Inside `$eval`, the places are those in the text that `$eval` was given.
- The parts of an array and of an object are evaluated from left to right. When several of them fail, you get the first one.

## The codes

The first letter tells the kind:

| Letter | Kind |
| --- | --- |
| `S` | The syntax is wrong. |
| `T` | A value has the wrong type. |
| `D` | The evaluation failed for another reason. |
| `P` | An error that only this library has. |

The codes with `S`, `T` and `D` and their messages are those of the reference, version 2.3.3. In the messages below, *value* and other words in italics stand for a part that changes. Some codes exist in the reference and cannot happen here: the compatibility report [names them](compatibility.md#codes-that-do-not-happen).

### Syntax

| Code | Message |
| --- | --- |
| `S0101` | String literal must be terminated by a matching quote |
| `S0102` | Number out of range: *token* |
| `S0103` | Unsupported escape sequence: `\`*token* |
| `S0104` | The escape sequence `\u` must be followed by 4 hex digits |
| `S0105` | Quoted property name must be terminated with a backquote |
| `S0106` | Comment has no closing tag |
| `S0107` | Template string must be terminated with *value* |
| `S0108` | A `}` in template string text must be escaped as `\}` |
| `S0201` | Syntax error: *token* |
| `S0202` | Expected *value*, got *token* |
| `S0203` | Expected *value* before end of expression |
| `S0204` | Unknown operator: *token* |
| `S0205` | Unexpected token: *token* |
| `S0206` | Unknown expression type: *token* |
| `S0207` | Unexpected end of expression |
| `S0208` | Parameter *value* of function definition must be a variable name (start with $) |
| `S0209` | A predicate cannot follow a grouping expression in a step |
| `S0210` | Each step can only have one grouping expression |
| `S0211` | The symbol *token* cannot be used as a unary operator |
| `S0212` | The left side of := must be a variable name (start with $) |
| `S0213` | The literal value *value* cannot be used as a step within a path expression |
| `S0214` | The right side of *token* must be a variable name (start with $) |
| `S0215` | A context variable binding must precede any predicates on a step |
| `S0216` | A context variable binding must precede the 'order-by' clause on a step |
| `S0217` | The object representing the 'parent' cannot be derived from this expression |
| `S0301` | Empty regular expressions are not allowed |
| `S0302` | No terminating / in regular expression |
| `S0401` | Type parameters can only be applied to functions and arrays |
| `S0402` | Choice groups containing parameterized types are not supported |
| `S0500` | Attempted to evaluate an expression containing syntax error(s) |

### Operators, calls and paths

| Code | Message |
| --- | --- |
| `D1001` | Number out of range: *value* |
| `D1002` | Cannot negate a non-numeric value: *value* |
| `D1004` | Regular expression matches zero length string |
| `D1009` | Multiple key definitions evaluate to same key: *value* |
| `D1010` | Attempted to access the Javascript object prototype |
| `D1011` | Stack overflow. Check for non-terminating recursive function. Consider rewriting as tail-recursive |
| `D1012` | Evaluation timeout after *value* milliseconds. Check for infinite loop |
| `D1013` | Object property names starting with `_jsonata_` are reserved for internal use: *value* |
| `D1014` | The location in a transform expression can only match objects in the copy that is being transformed |
| `D2014` | The size of the sequence allocated by the range operator (..) must not exceed 1e7. Attempted to allocate *value*. |
| `D2015` | The maximum sequence length of *value* was exceeded. |
| `T0410` | Argument *index* of function *token* does not match function signature |
| `T0411` | Context value is not a compatible type with argument *index* of function *token* |
| `T0412` | Argument *index* of function *token* must be an array of *type* |
| `T1003` | Key in object structure must evaluate to a string; got: *value* |
| `T1005` | Attempted to invoke a non-function. Did you mean $*token*? |
| `T1006` | Attempted to invoke a non-function |
| `T1007` | Attempted to partially apply a non-function. Did you mean $*token*? |
| `T1008` | Attempted to partially apply a non-function |
| `T1010` | The matcher function argument passed to function *token* does not return the correct object structure |
| `T2001` | The left side of the *token* operator must evaluate to a number |
| `T2002` | The right side of the *token* operator must evaluate to a number |
| `T2003` | The left side of the range operator (..) must evaluate to an integer |
| `T2004` | The right side of the range operator (..) must evaluate to an integer |
| `T2006` | The right side of the function application operator ~> must be a function |
| `T2007` | Type mismatch when comparing values *value* and *value2* in order-by clause |
| `T2008` | The expressions within an order-by clause must evaluate to numeric or string values |
| `T2009` | The values *value* and *value2* either side of operator *token* must be of the same data type |
| `T2010` | The expressions either side of operator *token* must evaluate to numeric or string values |
| `T2011` | The insert/update clause of the transform expression must evaluate to an object: *value* |
| `T2012` | The delete clause of the transform expression must evaluate to a string or array of strings: *value* |
| `T2013` | The transform expression clones the input object using the $clone() function. This has been overridden in the current scope by a non-function. |

### Functions

| Code | Message |
| --- | --- |
| `D2016` | The size of the string requested by the $pad function must not exceed 1e7. Attempted to allocate *value*. |
| `D3001` | Attempting to invoke string function on Infinity or NaN |
| `D3010` | Second argument of replace function cannot be an empty string |
| `D3011` | Fourth argument of replace function must evaluate to a positive number |
| `D3012` | Attempted to replace a matched string with a non-string value |
| `D3020` | Third argument of split function must evaluate to a positive number |
| `D3030` | Unable to cast value to a number: *value* |
| `D3040` | Third argument of match function must evaluate to a positive number |
| `D3050` | The second argument of reduce function must be a function with at least two arguments |
| `D3060` | The sqrt function cannot be applied to a negative number: *value* |
| `D3061` | The power function has resulted in a value that cannot be represented as a JSON number: base=*value*, exponent=*exp* |
| `D3070` | The single argument form of the sort function can only be applied to an array of strings or an array of numbers. Use the second argument to specify a comparison function |
| `D3110` | The argument of the toMillis function must be an ISO 8601 formatted timestamp. Given *value* |
| `D3120` | Syntax error in expression passed to function eval: *value* |
| `D3121` | Dynamic error evaluating the expression passed to function eval: *value* |
| `D3137` | *message* |
| `D3138` | The $single() function expected exactly 1 matching result. Instead it matched more. |
| `D3139` | The $single() function expected exactly 1 matching result. Instead it matched 0. |
| `D3140` | Malformed URL passed to $*functionName*(): *value* |
| `D3141` | *message* |

### Formats of numbers and dates

| Code | Message |
| --- | --- |
| `D3080` | The picture string must only contain a maximum of two sub-pictures |
| `D3081` | The sub-picture must not contain more than one instance of the 'decimal-separator' character |
| `D3082` | The sub-picture must not contain more than one instance of the 'percent' character |
| `D3083` | The sub-picture must not contain more than one instance of the 'per-mille' character |
| `D3084` | The sub-picture must not contain both a 'percent' and a 'per-mille' character |
| `D3085` | The mantissa part of a sub-picture must contain at least one character that is either an 'optional digit character' or a member of the 'decimal digit family' |
| `D3086` | The sub-picture must not contain a passive character that is preceded by an active character and that is followed by another active character |
| `D3087` | The sub-picture must not contain a 'grouping-separator' character that appears adjacent to a 'decimal-separator' character |
| `D3088` | The sub-picture must not contain a 'grouping-separator' at the end of the integer part |
| `D3089` | The sub-picture must not contain two adjacent instances of the 'grouping-separator' character |
| `D3090` | The integer part of the sub-picture must not contain a member of the 'decimal digit family' that is followed by an instance of the 'optional digit character' |
| `D3091` | The fractional part of the sub-picture must not contain an instance of the 'optional digit character' that is followed by a member of the 'decimal digit family' |
| `D3092` | A sub-picture that contains a 'percent' or 'per-mille' character must not contain a character treated as an 'exponent-separator' |
| `D3093` | The exponent part of the sub-picture must comprise only of one or more characters that are members of the 'decimal digit family' |
| `D3100` | The radix of the formatBase function must be between 2 and 36. It was given *value* |
| `D3130` | Formatting or parsing an integer as a sequence starting with *value* is not supported by this implementation |
| `D3131` | In a decimal digit pattern, all digits must be from the same decimal group |
| `D3132` | Unknown component specifier *value* in date/time picture string |
| `D3133` | The 'name' modifier can only be applied to months and days in the date/time picture string, not *value* |
| `D3134` | The timezone integer format specifier cannot have more than four digits |
| `D3135` | No matching closing bracket ']' in date/time picture string |
| `D3136` | The date/time picture string is missing specifiers required to parse the timestamp |
| `D3142` | A width modifier in a date/time picture string cannot be greater than 100: *value* |

### Only in this library

| Code | Message |
| --- | --- |
| `P1001` | The evaluation needed more than *value* steps |
| `P1002` | The evaluation built a string or a result larger than *value* |
| `P1003` | The expression is nested deeper than *value* levels |
| `P1004` | A regular expression left more than *value* ways to try |
| `P2001` | A value of the class *value* has no meaning in JSON |
| `P3001` | Invalid regular expression: *message* |
| `P3002` | Invalid function signature: *value* |
| `P3003` | The option *value* of the formatNumber function must be a string, of one character unless it names a value |
