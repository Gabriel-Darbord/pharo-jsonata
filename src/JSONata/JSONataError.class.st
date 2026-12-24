"
I am an error in an expression, found while it was read or while it was evaluated.

My `code` says which one. The codes that start with S, T or D are those of the reference implementation in JavaScript, with its messages. The codes that start with P are the ones this implementation adds.

I know where the error is:
- `position` is what the reference reports: the number of characters read when the failing token ended. When functions were running, it is the place of the outermost call.
- `start` and `stop` are the first and the last character of the innermost expression that failed, counted from 1.
- `excerpt` shows the line of the source, with that part underlined.
- `calls` are the positions of the function calls that were running, from the outermost.

`token`, `value`, `value2` and `index` give what the message speaks about, when there is something.

```smalltalk
[ JSONata evaluate: '1 + ""a""' on: nil ]
	on: JSONataError
	do: [ :error | { error code. error messageText. error position. error excerpt } ]
```
"
Class {
	#name : 'JSONataError',
	#superclass : 'Error',
	#instVars : [
		'code',
		'source',
		'position',
		'start',
		'stop',
		'inserts',
		'calls'
	],
	#classVars : [
		'Messages'
	],
	#category : 'JSONata-Errors',
	#package : 'JSONata',
	#tag : 'Errors'
}

{ #category : 'instance creation' }
JSONataError class >> code: aString [

	^ self new
		  code: aString;
		  yourself
]

{ #category : 'accessing' }
JSONataError class >> codes [
	"Answer every code, in order."

	^ self messages keys sorted
]

{ #category : 'private - messages' }
JSONataError class >> formatMessages [

	^ #( 'D3080' 'The picture string must only contain a maximum of two sub-pictures'
	     'D3081' 'The sub-picture must not contain more than one instance of the ''decimal-separator'' character'
	     'D3082' 'The sub-picture must not contain more than one instance of the ''percent'' character'
	     'D3083' 'The sub-picture must not contain more than one instance of the ''per-mille'' character'
	     'D3084' 'The sub-picture must not contain both a ''percent'' and a ''per-mille'' character'
	     'D3085' 'The mantissa part of a sub-picture must contain at least one character that is either an ''optional digit character'' or a member of the ''decimal digit family'''
	     'D3086' 'The sub-picture must not contain a passive character that is preceded by an active character and that is followed by another active character'
	     'D3087' 'The sub-picture must not contain a ''grouping-separator'' character that appears adjacent to a ''decimal-separator'' character'
	     'D3088' 'The sub-picture must not contain a ''grouping-separator'' at the end of the integer part'
	     'D3089' 'The sub-picture must not contain two adjacent instances of the ''grouping-separator'' character'
	     'D3090' 'The integer part of the sub-picture must not contain a member of the ''decimal digit family'' that is followed by an instance of the ''optional digit character'''
	     'D3091' 'The fractional part of the sub-picture must not contain an instance of the ''optional digit character'' that is followed by a member of the ''decimal digit family'''
	     'D3092' 'A sub-picture that contains a ''percent'' or ''per-mille'' character must not contain a character treated as an ''exponent-separator'''
	     'D3093' 'The exponent part of the sub-picture must comprise only of one or more characters that are members of the ''decimal digit family'''
	     'D3100' 'The radix of the formatBase function must be between 2 and 36.  It was given {{value}}'
	     'D3130' 'Formatting or parsing an integer as a sequence starting with {{value}} is not supported by this implementation'
	     'D3131' 'In a decimal digit pattern, all digits must be from the same decimal group'
	     'D3132' 'Unknown component specifier {{value}} in date/time picture string'
	     'D3133' 'The ''name'' modifier can only be applied to months and days in the date/time picture string, not {{value}}'
	     'D3134' 'The timezone integer format specifier cannot have more than four digits'
	     'D3135' 'No matching closing bracket '']'' in date/time picture string'
	     'D3136' 'The date/time picture string is missing specifiers required to parse the timestamp'
	     'D3142' 'A width modifier in a date/time picture string cannot be greater than 100: {{value}}' )
]

{ #category : 'private - messages' }
JSONataError class >> functionMessages [

	^ #( 'D2016' 'The size of the string requested by the $pad function must not exceed 1e7.  Attempted to allocate {{value}}.'
	     'D3001' 'Attempting to invoke string function on Infinity or NaN' 'D3010' 'Second argument of replace function cannot be an empty string'
	     'D3011' 'Fourth argument of replace function must evaluate to a positive number'
	     'D3012' 'Attempted to replace a matched string with a non-string value'
	     'D3020' 'Third argument of split function must evaluate to a positive number'
	     'D3030' 'Unable to cast value to a number: {{value}}' 'D3040' 'Third argument of match function must evaluate to a positive number'
	     'D3050' 'The second argument of reduce function must be a function with at least two arguments'
	     'D3060' 'The sqrt function cannot be applied to a negative number: {{value}}'
	     'D3061' 'The power function has resulted in a value that cannot be represented as a JSON number: base={{value}}, exponent={{exp}}'
	     'D3070' 'The single argument form of the sort function can only be applied to an array of strings or an array of numbers.  Use the second argument to specify a comparison function'
	     'D3110' 'The argument of the toMillis function must be an ISO 8601 formatted timestamp. Given {{value}}'
	     'D3120' 'Syntax error in expression passed to function eval: {{value}}'
	     'D3121' 'Dynamic error evaluating the expression passed to function eval: {{value}}'
	     'D3137' '{{{message}}}' 'D3138' 'The $single() function expected exactly 1 matching result.  Instead it matched more.'
	     'D3139' 'The $single() function expected exactly 1 matching result.  Instead it matched 0.'
	     'D3140' 'Malformed URL passed to ${{{functionName}}}(): {{value}}'
	     'D3141' '{{{message}}}' )
]

{ #category : 'class initialization' }
JSONataError class >> initialize [

	Messages := nil
]

{ #category : 'accessing' }
JSONataError class >> messageFor: aCode [
	"Answer the template of the message: a name between two braces stands for a value written as JSON, between three for the text itself."

	^ self messages at: aCode ifAbsent: [ nil ]
]

{ #category : 'accessing' }
JSONataError class >> messages [

	^ Messages ifNil: [
			  Messages := Dictionary new.
			  {
				  self syntaxMessages.
				  self operatorMessages.
				  self functionMessages.
				  self formatMessages.
				  self ownMessages } do: [ :table | table pairsDo: [ :code :message | Messages at: code put: message ] ].
			  Messages ]
]

{ #category : 'private - messages' }
JSONataError class >> operatorMessages [

	^ #( 'T0410' 'Argument {{index}} of function {{token}} does not match function signature'
	     'T0411' 'Context value is not a compatible type with argument {{index}} of function {{token}}'
	     'T0412' 'Argument {{index}} of function {{token}} must be an array of {{type}}'
	     'D1001' 'Number out of range: {{value}}' 'D1002' 'Cannot negate a non-numeric value: {{value}}'
	     'T1003' 'Key in object structure must evaluate to a string; got: {{value}}'
	     'D1004' 'Regular expression matches zero length string' 'T1005' 'Attempted to invoke a non-function. Did you mean ${{{token}}}?'
	     'T1006' 'Attempted to invoke a non-function' 'T1007' 'Attempted to partially apply a non-function. Did you mean ${{{token}}}?'
	     'T1008' 'Attempted to partially apply a non-function' 'D1009' 'Multiple key definitions evaluate to same key: {{value}}'
	     'D1010' 'Attempted to access the Javascript object prototype' 'T1010' 'The matcher function argument passed to function {{token}} does not return the correct object structure'
	     'D1011' 'Stack overflow. Check for non-terminating recursive function.  Consider rewriting as tail-recursive'
	     'D1012' 'Evaluation timeout after {{value}} milliseconds. Check for infinite loop'
	     'D1013' 'Object property names starting with _jsonata_ are reserved for internal use: {{value}}'
	     'D1014' 'The location in a transform expression can only match objects in the copy that is being transformed'
	     'T2001' 'The left side of the {{token}} operator must evaluate to a number'
	     'T2002' 'The right side of the {{token}} operator must evaluate to a number'
	     'T2003' 'The left side of the range operator (..) must evaluate to an integer'
	     'T2004' 'The right side of the range operator (..) must evaluate to an integer'
	     'T2006' 'The right side of the function application operator ~> must be a function'
	     'T2007' 'Type mismatch when comparing values {{value}} and {{value2}} in order-by clause'
	     'T2008' 'The expressions within an order-by clause must evaluate to numeric or string values'
	     'T2009' 'The values {{value}} and {{value2}} either side of operator {{token}} must be of the same data type'
	     'T2010' 'The expressions either side of operator {{token}} must evaluate to numeric or string values'
	     'T2011' 'The insert/update clause of the transform expression must evaluate to an object: {{value}}'
	     'T2012' 'The delete clause of the transform expression must evaluate to a string or array of strings: {{value}}'
	     'T2013' 'The transform expression clones the input object using the $clone() function.  This has been overridden in the current scope by a non-function.'
	     'D2014' 'The size of the sequence allocated by the range operator (..) must not exceed 1e7.  Attempted to allocate {{value}}.'
	     'D2015' 'The maximum sequence length of {{value}} was exceeded.' )
]

{ #category : 'private - messages' }
JSONataError class >> ownMessages [

	^ #( 'P1001' 'The evaluation needed more than {{value}} steps' 'P1002' 'The evaluation built a string or a result larger than {{value}}'
	     'P1003' 'The expression is nested deeper than {{value}} levels' 'P1004' 'A regular expression left more than {{value}} ways to try'
	     'P2001' 'A value of the class {{{value}}} has no meaning in JSON' 'P3001' 'Invalid regular expression: {{{message}}}'
	     'P3002' 'Invalid function signature: {{value}}' 'P3003' 'The option {{value}} of the formatNumber function must be a string, of one character unless it names a value' )
]

{ #category : 'private - messages' }
JSONataError class >> syntaxMessages [

	^ #( 'S0101' 'String literal must be terminated by a matching quote' 'S0102' 'Number out of range: {{token}}'
	     'S0103' 'Unsupported escape sequence: \{{token}}' 'S0104' 'The escape sequence \u must be followed by 4 hex digits'
	     'S0105' 'Quoted property name must be terminated with a backquote (`)'
	     'S0106' 'Comment has no closing tag' 'S0107' 'Template string must be terminated with {{value}}'
	     'S0108' 'A } in template string text must be escaped as \}' 'S0201' 'Syntax error: {{token}}' 'S0202' 'Expected {{value}}, got {{token}}'
	     'S0203' 'Expected {{value}} before end of expression' 'S0204' 'Unknown operator: {{token}}' 'S0205' 'Unexpected token: {{token}}'
	     'S0206' 'Unknown expression type: {{token}}' 'S0207' 'Unexpected end of expression' 'S0208' 'Parameter {{value}} of function definition must be a variable name (start with $)'
	     'S0209' 'A predicate cannot follow a grouping expression in a step'
	     'S0210' 'Each step can only have one grouping expression' 'S0211' 'The symbol {{token}} cannot be used as a unary operator'
	     'S0212' 'The left side of := must be a variable name (start with $)'
	     'S0213' 'The literal value {{value}} cannot be used as a step within a path expression'
	     'S0214' 'The right side of {{token}} must be a variable name (start with $)'
	     'S0215' 'A context variable binding must precede any predicates on a step'
	     'S0216' 'A context variable binding must precede the ''order-by'' clause on a step'
	     'S0217' 'The object representing the ''parent'' cannot be derived from this expression'
	     'S0301' 'Empty regular expressions are not allowed' 'S0302' 'No terminating / in regular expression'
	     'S0402' 'Choice groups containing parameterized types are not supported'
	     'S0401' 'Type parameters can only be applied to functions and arrays'
	     'S0500' 'Attempted to evaluate an expression containing syntax error(s)' )
]

{ #category : 'accessing' }
JSONataError >> calls [
	"Answer the positions of the function calls that were running, from the outermost. They are positions in the source of the expression, or, inside $eval, in the source it was given."

	^ calls ifNil: [ #(  ) ]
]

{ #category : 'accessing' }
JSONataError >> calls: aCollection [

	calls := aCollection
]

{ #category : 'accessing' }
JSONataError >> cause [
	"Answer the error of the expression that was given to `$eval`, or nil."

	^ self insertAt: 'cause'
]

{ #category : 'accessing' }
JSONataError >> code [

	^ code
]

{ #category : 'accessing' }
JSONataError >> code: aString [

	code := aString
]

{ #category : 'accessing - place' }
JSONataError >> column [

	^ start - self lineStart + 1
]

{ #category : 'printing' }
JSONataError >> description [
	"Answer the code, the message and the place, with the excerpt under them."

	^ String streamContents: [ :stream |
			  stream << code << ': ' << self messageText.
			  start ifNotNil: [
					  stream << ' (line '.
					  stream print: self line.
					  stream << ', column '.
					  stream print: self column.
					  stream
						  << ')';
						  cr;
						  << self excerpt ] ]
]

{ #category : 'accessing - place' }
JSONataError >> excerpt [
	"Answer the line where the failing part starts, and under it a mark for each of its characters. Only the part of a long line that is around the mark is shown."

	| first last lineStart lineStop marks |
	start ifNil: [ ^ '' ].
	lineStart := self lineStart.
	lineStop := self lineStop.
	first := lineStart max: start - 40.
	last := lineStop min: start + 60.
	marks := (stop min: last) - start + 1 max: 1.
	^ String streamContents: [ :stream |
			  first > lineStart ifTrue: [ stream << '...' ].
			  stream << (source copyFrom: first to: last).
			  last < lineStop ifTrue: [ stream << '...' ].
			  stream cr.
			  first > lineStart ifTrue: [ stream << '   ' ].
			  first to: start - 1 do: [ :index |
					  stream nextPut: ((source at: index) == Character tab
							   ifTrue: [ Character tab ]
							   ifFalse: [ Character space ]) ].
			  marks timesRepeat: [ stream nextPut: $^ ] ]
]

{ #category : 'accessing' }
JSONataError >> from: aStart to: aStop [

	start := aStart.
	stop := aStop
]

{ #category : 'accessing' }
JSONataError >> index [
	"Answer which argument of the function is wrong, counted from 1."

	^ self insertAt: 'index'
]

{ #category : 'accessing' }
JSONataError >> index: anInteger [

	self insertAt: 'index' put: anInteger
]

{ #category : 'initialization' }
JSONataError >> initialize [

	super initialize.
	inserts := Dictionary new
]

{ #category : 'accessing' }
JSONataError >> insertAt: aName [
	"Answer what the message inserts under a name, or nil."

	^ inserts at: aName ifAbsent: [ nil ]
]

{ #category : 'accessing' }
JSONataError >> insertAt: aName put: anObject [

	inserts at: aName put: anObject
]

{ #category : 'private' }
JSONataError >> insertFrom: input on: output [
	"Two braces ask for JSON, three for the text itself. A value can be too large to be written, or to be read by a person: only its beginning is shown."

	| braces name |
	braces := 0.
	[ input peekFor: ${ ] whileTrue: [ braces := braces + 1 ].
	name := input upTo: $}.
	input next: braces - 1.
	output nextPutAll: (braces = 3
			 ifTrue: [ (self insertAt: name) asString ]
			 ifFalse: [ JSONataWriter beginningOf: (inserts at: name ifAbsent: [ JSONataUndefined soleInstance ]) size: 1000 ])
]

{ #category : 'testing' }
JSONataError >> isLimit [
	"Answer whether the evaluation used more than its limits allow. `$eval` does not wrap these errors, so they always reach the program."

	^ #( 'D1011' 'D1012' 'D2015' 'P1001' 'P1002' 'P1003' 'P1004' ) includes: code
]

{ #category : 'private' }
JSONataError >> isLineEndAt: index [
	"A line ends with a line feed, or with a carriage return that no line feed follows."

	| character |
	character := source at: index.
	^ character == Character lf or: [ character == Character cr and: [ (source at: index + 1 ifAbsent: [ nil ]) ~~ Character lf ] ]
]

{ #category : 'accessing - place' }
JSONataError >> line [
	"Answer the line of the source where the failing part starts."

	| line |
	line := 1.
	1 to: start - 1 do: [ :index | (self isLineEndAt: index) ifTrue: [ line := line + 1 ] ].
	^ line
]

{ #category : 'private' }
JSONataError >> lineStart [

	^ (start - 1 to: 1 by: -1) detect: [ :index | self isLineEndAt: index ] ifFound: [ :index | index + 1 ] ifNone: [ 1 ]
]

{ #category : 'private' }
JSONataError >> lineStop [

	^ (start to: source size)
		  detect: [ :index | (source at: index) == Character lf or: [ (source at: index) == Character cr ] ]
		  ifFound: [ :index | index - 1 ]
		  ifNone: [ source size ]
]

{ #category : 'printing' }
JSONataError >> messageText [

	^ messageText ifNil: [ messageText := self writeMessage ]
]

{ #category : 'accessing' }
JSONataError >> position [
	"Answer how many characters were read when the failing token ended, or nil when the error has no place."

	^ position
]

{ #category : 'accessing' }
JSONataError >> position: anInteger [

	position := anInteger
]

{ #category : 'accessing' }
JSONataError >> source [

	^ source
]

{ #category : 'accessing' }
JSONataError >> source: aString [

	source := aString
]

{ #category : 'accessing' }
JSONataError >> start [
	"Answer the first character of the failing part, counted from 1."

	^ start
]

{ #category : 'accessing' }
JSONataError >> stop [
	"Answer the last character of the failing part."

	^ stop
]

{ #category : 'accessing' }
JSONataError >> token [
	"Answer the operator, the name of the function or the piece of text that failed."

	^ self insertAt: 'token'
]

{ #category : 'accessing' }
JSONataError >> token: anObject [

	self insertAt: 'token' put: anObject
]

{ #category : 'evaluating' }
JSONataError >> value [
	"Answer the value that was refused."

	^ self insertAt: 'value'
]

{ #category : 'accessing' }
JSONataError >> value2 [

	^ self insertAt: 'value2'
]

{ #category : 'accessing' }
JSONataError >> value2: anObject [

	self insertAt: 'value2' put: anObject
]

{ #category : 'accessing' }
JSONataError >> value: anObject [

	self insertAt: 'value' put: anObject
]

{ #category : 'private' }
JSONataError >> writeMessage [
	"Fill the template. The text that is inserted is not looked at again."

	| template |
	template := (self class messageFor: code) ifNil: [ ^ code asString ].
	^ String streamContents: [ :output |
			  | input |
			  input := template readStream.
			  [ input atEnd ] whileFalse: [
					  (input peek == ${ and: [ (template at: input position + 2 ifAbsent: [ nil ]) == ${ ])
						  ifTrue: [ self insertFrom: input on: output ]
						  ifFalse: [ output nextPut: input next ] ] ]
]
