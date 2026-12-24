"
I cut the source of an expression into tokens, one at a time.

The parser tells me whether an infix operator may come next. That is how I know a division from a regular expression, and a comparison from a template string.

```smalltalk
scanner := JSONataScanner on: 'a / 2'.
(scanner nextInfix: false) value.	""'a'""
(scanner nextInfix: true) value	""#/""
```
"
Class {
	#name : 'JSONataScanner',
	#superclass : 'Object',
	#instVars : [
		'source',
		'position',
		'templates'
	],
	#classVars : [
		'Escapes',
		'Operators',
		'Pairs'
	],
	#category : 'JSONata-Parsing',
	#package : 'JSONata',
	#tag : 'Parsing'
}

{ #category : 'class initialization' }
JSONataScanner class >> initialize [

	Operators := #( '.' '[' ']' '{' '}' '(' ')' ',' '@' '#' ';' ':' '?' '+' '-' '*' '/' '%' '|' '=' '<' '>' '^' '&' '!' '~' )
		             collect: [ :each | each first ]
		             as: Set.
	Pairs := #( '..' ':=' '!=' '>=' '<=' '**' '~>' '?:' '??' ) collect: [ :each | each asSymbol ] as: Set.
	Escapes := Dictionary new.
	Escapes
		at: $" put: $";
		at: $\ put: $\;
		at: $/ put: $/;
		at: $b put: Character backspace;
		at: $f put: Character newPage;
		at: $n put: Character lf;
		at: $r put: Character cr;
		at: $t put: Character tab
]

{ #category : 'instance creation' }
JSONataScanner class >> on: aString [

	^ self new setSource: aString
]

{ #category : 'private - errors' }
JSONataScanner >> error: aCode from: aStart [

	^ (JSONataError code: aCode)
		  source: source;
		  position: position;
		  from: aStart to: (position max: aStart);
		  yourself
]

{ #category : 'private - reading' }
JSONataScanner >> isAtEnd [

	^ position >= source size
]

{ #category : 'private - reading' }
JSONataScanner >> isBlank: aCharacter [

	^ aCharacter == Character space or: [
		  aCharacter isNotNil and: [ (aCharacter asInteger between: 9 and: 13) and: [ aCharacter asInteger ~= 12 ] ] ]
]

{ #category : 'private - reading' }
JSONataScanner >> isDigit: aCharacter [

	^ aCharacter isNotNil and: [ aCharacter between: $0 and: $9 ]
]

{ #category : 'private - patterns' }
JSONataScanner >> isEscaped [
	"Answer whether an odd number of backslashes stands before the next character."

	| index |
	index := position.
	[ index > 0 and: [ (source at: index) == $\ ] ] whileTrue: [ index := index - 1 ].
	^ (position - index) odd
]

{ #category : 'private - reading' }
JSONataScanner >> isNext: aString [

	position + aString size > source size ifTrue: [ ^ false ].
	1 to: aString size do: [ :index | (source at: position + index) == (aString at: index) ifFalse: [ ^ false ] ].
	^ true
]

{ #category : 'scanning' }
JSONataScanner >> nextInfix: aBoolean [
	"Answer the next token. The argument tells whether an infix operator may stand here."

	(templates isNotEmpty and: [ templates last isInText and: [ self peek ~~ ${ ] ]) ifTrue: [ ^ self scanTemplateText ].
	self skipBlanks.
	self isAtEnd ifTrue: [ ^ self token: #end value: '(end)' from: source size + 1 ].
	aBoolean ifFalse: [ self peek == $/ ifTrue: [ ^ self scanRegex ] ].
	^ (self scanTemplateStartInfix: aBoolean) ifNil: [ self scanOperator ifNil: [ self scanTerm ] ]
]

{ #category : 'private - reading' }
JSONataScanner >> peek [
	"Answer the next character, or nil at the end."

	^ source at: position + 1 ifAbsent: [ nil ]
]

{ #category : 'private - reading' }
JSONataScanner >> peekSecond [

	^ source at: position + 2 ifAbsent: [ nil ]
]

{ #category : 'private - patterns' }
JSONataScanner >> regex: aPattern flags: aString from: aStart [
	"The object of the pattern reports what is wrong in it, but only I know where it stands."

	^ [ JSONataRegex pattern: aPattern flags: aString ]
		  on: JSONataError
		  do: [ :error |
				  error
					  source: source;
					  position: position;
					  from: aStart to: position;
					  pass ]
]

{ #category : 'private - text' }
JSONataScanner >> scanCharacterOn: aStream alsoEscaped: aString [

	self peek == $\
		ifTrue: [
				self skip: 1.
				aStream nextPut: (self scanEscape: aString) ]
		ifFalse: [
				aStream nextPut: self peek.
				self skip: 1 ]
]

{ #category : 'private - text' }
JSONataScanner >> scanEscape: aString [
	"The backslash is behind. Answer the character that is meant; those of the argument mean themselves."

	| character digits |
	character := self peek.
	Escapes at: character ifPresent: [ :meant |
			self skip: 1.
			^ meant ].
	(character isNotNil and: [ aString includes: character ]) ifTrue: [
			self skip: 1.
			^ character ].
	character == $u ifFalse: [
			^ (self error: 'S0103' from: position)
				  from: position to: (position + 1 min: source size);
				  token: (character ifNil: [ '' ] ifNotNil: [ character asString ]);
				  signal ].
	digits := source copyFrom: position + 2 to: (position + 5 min: source size).
	(digits size = 4 and: [ digits allSatisfy: [ :digit | '0123456789abcdefABCDEF' includes: digit ] ]) ifFalse: [
		^ ((self error: 'S0104' from: position) from: position to: (position + 5 min: source size)) signal ].
	self skip: 5.
	^ Character value: (Integer readFrom: digits asUppercase base: 16)
]

{ #category : 'private - tokens' }
JSONataScanner >> scanName [
	"A name goes up to a blank or to a character that starts an operator."

	| start text |
	start := position + 1.
	[ self isAtEnd or: [ (self isBlank: self peek) or: [ Operators includes: self peek ] ] ] whileFalse: [ self skip: 1 ].
	text := source copyFrom: start to: position.
	text first == $$ ifTrue: [ ^ self token: #variable value: text allButFirst asSymbol from: start ].
	(#( 'and' 'or' 'in' ) includes: text) ifTrue: [ ^ self token: #operator value: text asSymbol from: start ].
	text = 'true' ifTrue: [ ^ self token: #value value: true from: start ].
	text = 'false' ifTrue: [ ^ self token: #value value: false from: start ].
	text = 'null' ifTrue: [ ^ self token: #value value: nil from: start ].
	^ self token: #name value: text from: start
]

{ #category : 'private - tokens' }
JSONataScanner >> scanNumber [
	"A number is written as in JSON: a zero at its start is a number of its own."

	| start number |
	start := position + 1.
	self peek == $0
		ifTrue: [ self skip: 1 ]
		ifFalse: [ self skipDigits ].
	(self peek == $. and: [ self isDigit: self peekSecond ]) ifTrue: [
			self skip: 1.
			self skipDigits ].
	(self peek == $e or: [ self peek == $E ]) ifTrue: [ self skipExponent ].
	number := JSONataNumbers parse: (source copyFrom: start to: position).
	(JSONataNumbers isFinite: number) ifFalse: [
			| stop |
			stop := position.
			position := start - 1.
			^ (self error: 'S0102' from: start)
				  from: start to: stop;
				  token: (source copyFrom: start to: stop);
				  signal ].
	^ self token: #number value: number from: start
]

{ #category : 'private - tokens' }
JSONataScanner >> scanOperator [
	"Answer the operator that is next, or nil."

	| start first pair |
	start := position + 1.
	first := self peek.
	(Operators includes: first) ifFalse: [ ^ nil ].
	self peekSecond ifNotNil: [ :second |
			pair := (String with: first with: second) asSymbol.
			(Pairs includes: pair) ifTrue: [
					self skip: 2.
					^ self token: #operator value: pair from: start ] ].
	self skip: 1.
	templates ifNotEmpty: [ templates last readOperator: first asSymbol ].
	^ self token: #operator value: first asSymbol from: start
]

{ #category : 'private - tokens' }
JSONataScanner >> scanQuotedName [

	| start |
	start := position + 1.
	self skip: 1.
	[ self peek == $` ] whileFalse: [
			self isAtEnd ifTrue: [ ^ (self error: 'S0105' from: start) signal ].
			self skip: 1 ].
	self skip: 1.
	^ self token: #name value: (source copyFrom: start + 1 to: position - 1) from: start
]

{ #category : 'private - patterns' }
JSONataScanner >> scanRegex [
	"A slash ends the pattern when it is not escaped and stands outside all brackets."

	| start pattern flags |
	start := position + 1.
	self skip: 1.
	self skipPattern ifFalse: [ ^ (self error: 'S0302' from: start) signal ].
	pattern := source copyFrom: start + 1 to: position.
	pattern ifEmpty: [ ^ (self error: 'S0301' from: start) signal ].
	self skip: 1.
	flags := position.
	[ self peek == $i or: [ self peek == $m ] ] whileTrue: [ self skip: 1 ].
	^ self token: #regex value: (self regex: pattern flags: (source copyFrom: flags + 1 to: position) from: start) from: start
]

{ #category : 'private - text' }
JSONataScanner >> scanString [

	| start quote text |
	start := position + 1.
	quote := self peek.
	self skip: 1.
	text := String streamContents: [ :stream |
			        [ self peek == quote ] whileFalse: [
					        self isAtEnd ifTrue: [ ^ (self error: 'S0101' from: start) signal ].
					        self scanCharacterOn: stream alsoEscaped: '' ] ].
	self skip: 1.
	^ self token: #string value: (JSONataStrings joinSurrogates: text) from: start
]

{ #category : 'private - templates' }
JSONataScanner >> scanTemplateStartInfix: aBoolean [
	"Two less-than signs open a template only where no infix operator may stand."

	| start |
	start := position + 1.
	self peek asInteger = 16rAB ifTrue: [
			self skip: 1.
			templates add: (JSONataOpenTemplate closedBy: (Character value: 16rBB) asString).
			^ self token: #template value: (source at: start) asString from: start ].
	(aBoolean not and: [ self isNext: '<<' ]) ifTrue: [
			self skip: 2.
			templates add: (JSONataOpenTemplate closedBy: '>>').
			^ self token: #template value: '<<' from: start ].
	^ nil
]

{ #category : 'private - templates' }
JSONataScanner >> scanTemplateText [
	"Answer the text up to an expression or to the end of the template, or the token that ends it."

	| start closing text |
	start := position + 1.
	closing := templates last closing.
	self isAtEnd ifTrue: [ ^ self token: #end value: '(end)' from: start ].
	(self isNext: closing) ifTrue: [
			self skip: closing size.
			templates removeLast.
			^ self token: #templateEnd value: closing from: start ].
	text := String streamContents: [ :stream |
			        [ self isAtEnd or: [ self peek == ${ or: [ self isNext: closing ] ] ] whileFalse: [
					        self peek == $} ifTrue: [
							        self skip: 1.
							        ^ (self error: 'S0108' from: position)
								          token: '}';
								          signal ].
					        self scanCharacterOn: stream alsoEscaped: self templateEscapes ] ].
	^ self token: #templateText value: (JSONataStrings joinSurrogates: text) from: start
]

{ #category : 'private - tokens' }
JSONataScanner >> scanTerm [

	| next |
	next := self peek.
	(next == $" or: [ next == $' ]) ifTrue: [ ^ self scanString ].
	(self isDigit: next) ifTrue: [ ^ self scanNumber ].
	next == $` ifTrue: [ ^ self scanQuotedName ].
	^ self scanName
]

{ #category : 'initialization' }
JSONataScanner >> setSource: aString [

	source := aString.
	position := 0.
	templates := OrderedCollection new
]

{ #category : 'private - reading' }
JSONataScanner >> skip: anInteger [

	position := position + anInteger
]

{ #category : 'private - blanks' }
JSONataScanner >> skipBlanks [
	"Skip the white space and the comments."

	[
		[ self isBlank: self peek ] whileTrue: [ self skip: 1 ].
		self isNext: '/*' ] whileTrue: [ self skipComment ]
]

{ #category : 'private - blanks' }
JSONataScanner >> skipComment [

	| start |
	start := position + 1.
	self skip: 2.
	[ self isNext: '*/' ] whileFalse: [
			self isAtEnd ifTrue: [
					position := start - 1.
					^ ((self error: 'S0106' from: start) from: start to: source size) signal ].
			self skip: 1 ].
	self skip: 2
]

{ #category : 'private - tokens' }
JSONataScanner >> skipDigits [

	[ self isDigit: self peek ] whileTrue: [ self skip: 1 ]
]

{ #category : 'private - tokens' }
JSONataScanner >> skipExponent [
	"An e that no digit follows is not part of the number."

	| signed |
	signed := self peekSecond == $+ or: [ self peekSecond == $- ].
	(self isDigit: (source
			  at: position + (signed
					   ifTrue: [ 3 ]
					   ifFalse: [ 2 ])
			  ifAbsent: [ nil ])) ifFalse: [ ^ self ].
	self skip: (signed
			 ifTrue: [ 2 ]
			 ifFalse: [ 1 ]).
	self skipDigits
]

{ #category : 'private - patterns' }
JSONataScanner >> skipPattern [
	"Go to the slash that ends the pattern, and answer whether there is one."

	| depth |
	depth := 0.
	[ self isAtEnd ] whileFalse: [
			(self peek == $/ and: [ depth = 0 and: [ self isEscaped not ] ]) ifTrue: [ ^ true ].
			(source at: position) == $\ ifFalse: [
					('([{' includes: self peek) ifTrue: [ depth := depth + 1 ].
					(')]}' includes: self peek) ifTrue: [ depth := depth - 1 ] ].
			self skip: 1 ].
	^ false
]

{ #category : 'private - templates' }
JSONataScanner >> templateEscapes [

	^ '{}<>' , (String with: (Character value: 16rAB) with: (Character value: 16rBB))
]

{ #category : 'private - tokens' }
JSONataScanner >> token: aSymbol value: anObject from: aStart [

	^ JSONataToken
		  type: aSymbol
		  value: anObject
		  from: aStart
		  to: position
]
