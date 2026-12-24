"
I read the source of an expression and answer its tree of JSONataSyntaxNode.

I am a top down operator precedence parser, as the reference implementation is: each operator has a binding power, and a method that reads what stands on its right. I follow the reference closely, so that a wrong expression gets the same error code at the same position.

```smalltalk
JSONataParser parse: 'Account.Order[0].Product'
```
"
Class {
	#name : 'JSONataParser',
	#superclass : 'Object',
	#instVars : [
		'source',
		'scanner',
		'token',
		'previousStop',
		'depth'
	],
	#classVars : [
		'Infixes',
		'Powers',
		'Prefixes'
	],
	#category : 'JSONata-Parsing',
	#package : 'JSONata',
	#tag : 'Parsing'
}

{ #category : 'class initialization' }
JSONataParser class >> initialize [
	"A larger power binds tighter. A token that is in no table has the power 0 and ends the expression on its left."

	Powers := Dictionary new.
	#( 80 #( '(' '[' '@' '#' ) 75 #( '.' ) 70 #( '{' ) 60 #( '*' '/' '%' ) 50 #( '+' '-' '&' ) 40 #( '=' '<' '>' '^' '!=' '<=' '>='
	      '~>' '?:' '??' 'in' ) 30 #( 'and' ) 25 #( 'or' ) 20 #( '?' ) 10 #( ':=' ) ) pairsDo: [ :power :operators |
		operators do: [ :operator | Powers at: operator asSymbol put: power ] ].
	Prefixes := self tableOf:
		            #( 'name' 'parseName:' 'and' 'parseName:' 'or' 'parseName:' 'in' 'parseName:' 'variable' 'parseVariable:'
		               'string' 'parseLiteral:' 'number' 'parseLiteral:' 'value' 'parseLiteral:' 'regex' 'parseRegex:' 'template'
		               'parseTemplate:' 'end' 'parseEnd:' '-' 'parseNegation:' '*' 'parseWildcard:' '**' 'parseDescendants:'
		               '%' 'parseParent:' '(' 'parseBlock:' '[' 'parseArray:' '{' 'parseObject:' '|' 'parseTransform:' ).
	Infixes := self tableOf:
		           #( '.' 'parsePath:left:' '(' 'parseCall:left:' '[' 'parseFilter:left:' '{' 'parseGroup:left:' '^' 'parseSort:left:'
		              ':=' 'parseBinding:left:' '@' 'parseFocus:left:' '#' 'parseIndex:left:' '?' 'parseCondition:left:'
		              '?:' 'parseDefault:left:' '??' 'parseCoalescing:left:' '~>' 'parseChain:left:' )
]

{ #category : 'instance creation' }
JSONataParser class >> on: aString [

	^ self new setSource: aString
]

{ #category : 'parsing' }
JSONataParser class >> parse: aString [

	^ (self on: aString) parse
]

{ #category : 'private' }
JSONataParser class >> tableOf: anArray [

	| table |
	table := Dictionary new.
	anArray pairsDo: [ :operator :selector | table at: operator asSymbol put: selector asSymbol ].
	^ table
]

{ #category : 'private - tokens' }
JSONataParser >> advance [
	"Go to the next token, where an operand is expected."

	self advanceInfix: false
]

{ #category : 'private - tokens' }
JSONataParser >> advanceInfix: aBoolean [

	token ifNotNil: [ previousStop := token position ].
	token := scanner nextInfix: aBoolean.
	(token isOperator and: [ token value == #! or: [ token value == #~ ] ]) ifTrue: [ ^ (self error: 'S0204' at: token) signal ]
]

{ #category : 'private - infix' }
JSONataParser >> checkVariableOf: aNode [

	aNode right isVariable ifFalse: [
			^ (self error: 'S0214' at: aNode right)
				  token: aNode value asString;
				  signal ].
	^ aNode
]

{ #category : 'private - errors' }
JSONataParser >> error: aCode at: aTokenOrNode [

	| value |
	value := aTokenOrNode value.
	^ (JSONataError code: aCode)
		  source: source;
		  position: aTokenOrNode position;
		  from: aTokenOrNode start to: (aTokenOrNode position max: aTokenOrNode start);
		  token: (value isSymbol
				   ifTrue: [ value asString ]
				   ifFalse: [ value ]);
		  yourself
]

{ #category : 'private - tokens' }
JSONataParser >> expect: aSymbol [

	self expect: aSymbol infix: false
]

{ #category : 'private - tokens' }
JSONataParser >> expect: aSymbol infix: aBoolean [
	"Go past the operator that must be here."

	(token isOperator: aSymbol) ifFalse: [
			^ (self
				   error: (token isEnd
						    ifTrue: [ 'S0203' ]
						    ifFalse: [ 'S0202' ])
				   at: token)
				  value: aSymbol asString;
				  signal ].
	self advanceInfix: aBoolean
]

{ #category : 'private - expressions' }
JSONataParser >> expression: aPower [
	"Read an operand, then every operator that binds tighter than the power, with its own right side."

	| left operator |
	depth := depth + 1.
	depth > self maximumDepth ifTrue: [
			^ (self error: 'P1003' at: token)
				  value: self maximumDepth;
				  signal ].
	operator := token.
	self advanceInfix: (self isBeforeOperand: operator) not.
	left := self perform: (Prefixes at: operator id ifAbsent: [ ^ (self error: 'S0211' at: operator) signal ]) with: operator.
	[ aPower < (Powers at: token id ifAbsent: [ 0 ]) ] whileTrue: [
			operator := token.
			self advance.
			left := self perform: (Infixes at: operator id ifAbsent: [ #parseBinary:left: ]) with: operator with: left ].
	depth := depth - 1.
	^ left
]

{ #category : 'private - nodes' }
JSONataParser >> finish: aNode from: aStart [
	"The node ends with the last token that was read."

	^ aNode
		  from: aStart to: (previousStop max: aStart);
		  yourself
]

{ #category : 'private - infix' }
JSONataParser >> finish: aSelector token: aToken left: aNode power: aPower [

	| node |
	node := self leaf: aSelector token: aToken.
	node
		left: aNode;
		right: (self expression: aPower).
	^ self finish: node from: aNode start
]

{ #category : 'private - prefix' }
JSONataParser >> finishBlock: aToken parts: aCollection [

	self expect: #')' infix: true.
	^ self
		  finish: ((self leaf: #resolveBlock: token: aToken)
				   parts: aCollection;
				   yourself)
		  from: aToken start
]

{ #category : 'private - expressions' }
JSONataParser >> isBeforeOperand: aToken [

	^ aToken isOperator and: [ #( #- #'(' #'[' #'{' #| ) includes: aToken value ]
]

{ #category : 'private - nodes' }
JSONataParser >> leaf: aSelector token: aToken [

	^ JSONataSyntaxNode resolver: aSelector token: aToken
]

{ #category : 'private - prefix' }
JSONataParser >> listOf: aBlock [
	"Evaluate the block for each element of a list with commas."

	| items |
	items := OrderedCollection with: aBlock value.
	[ token isOperator: #, ] whileTrue: [
			self advance.
			items add: aBlock value ].
	^ items
]

{ #category : 'accessing' }
JSONataParser >> maximumDepth [
	"A deeper expression is refused, so that a hostile source cannot fill the memory with the stack of the parser."

	^ 2000
]

{ #category : 'parsing' }
JSONataParser >> parse [
	"Answer the tree of the whole source."

	| tree |
	self advance.
	tree := self expression: 0.
	token isEnd ifFalse: [ ^ (self error: 'S0201' at: token) signal ].
	^ tree
]

{ #category : 'private - functions' }
JSONataParser >> parseArgument [

	| mark |
	(token isOperator: #?) ifFalse: [ ^ self expression: 0 ].
	mark := token.
	self advance.
	^ self leaf: #resolvePlaceholder: token: mark
]

{ #category : 'private - prefix' }
JSONataParser >> parseArray: aToken [

	| items |
	items := (token isOperator: #']')
		         ifTrue: [ #(  ) ]
		         ifFalse: [ self listOf: [ self parseItem ] ].
	self expect: #']' infix: true.
	^ self
		  finish: ((self leaf: #resolveArray: token: aToken)
				   parts: items;
				   yourself)
		  from: aToken start
]

{ #category : 'private - infix' }
JSONataParser >> parseBinary: aToken left: aNode [

	^ self
		  finish: #resolveBinary:
		  token: aToken
		  left: aNode
		  power: (Powers at: aToken id)
]

{ #category : 'private - infix' }
JSONataParser >> parseBinding: aToken left: aNode [
	"The right side takes other bindings: `$a := $b := 1` binds both."

	aNode isVariable ifFalse: [ ^ (self error: 'S0212' at: aNode) signal ].
	^ self
		  finish: #resolveBinding:
		  token: aToken
		  left: aNode
		  power: (Powers at: #':=') - 1
]

{ #category : 'private - prefix' }
JSONataParser >> parseBlock: aToken [

	| parts |
	parts := OrderedCollection new.
	[ token isOperator: #')' ] whileFalse: [
			parts add: (self expression: 0).
			(token isOperator: #';')
				ifTrue: [ self advance ]
				ifFalse: [ ^ self finishBlock: aToken parts: parts ] ].
	^ self finishBlock: aToken parts: parts
]

{ #category : 'private - functions' }
JSONataParser >> parseCall: aToken left: aNode [

	| arguments node |
	arguments := (token isOperator: #')')
		             ifTrue: [ #(  ) ]
		             ifFalse: [ self listOf: [ self parseArgument ] ].
	self expect: #')' infix: true.
	aNode isLambdaKeyword ifTrue: [ ^ self parseLambda: aToken keyword: aNode parameters: arguments ].
	node := self
		        leaf: ((arguments anySatisfy: [ :argument | argument isPlaceholder ])
				         ifTrue: [ #resolvePartial: ]
				         ifFalse: [ #resolveCall: ])
		        token: aToken.
	node
		left: aNode;
		parts: arguments.
	^ self finish: node from: aNode start
]

{ #category : 'private - infix' }
JSONataParser >> parseChain: aToken left: aNode [

	^ self
		  finish: #resolveChain:
		  token: aToken
		  left: aNode
		  power: (Powers at: #'~>')
]

{ #category : 'private - infix' }
JSONataParser >> parseCoalescing: aToken left: aNode [

	^ self
		  finish: #resolveCoalescing:
		  token: aToken
		  left: aNode
		  power: 0
]

{ #category : 'private - infix' }
JSONataParser >> parseCondition: aToken left: aNode [
	"My parts are the condition, what it gives, and, when it is there, what its contrary gives."

	| parts |
	parts := OrderedCollection with: aNode with: (self expression: 0).
	(token isOperator: #':') ifTrue: [
			self advance.
			parts add: (self expression: 0) ].
	^ self
		  finish: ((self leaf: #resolveCondition: token: aToken)
				   parts: parts;
				   yourself)
		  from: aNode start
]

{ #category : 'private - infix' }
JSONataParser >> parseDefault: aToken left: aNode [

	^ self
		  finish: #resolveDefault:
		  token: aToken
		  left: aNode
		  power: 0
]

{ #category : 'private - prefix' }
JSONataParser >> parseDescendants: aToken [

	^ self leaf: #resolveDescendants: token: aToken
]

{ #category : 'private - prefix' }
JSONataParser >> parseEmbeddedOn: aCollection [
	"Empty braces give nothing."

	| brace |
	brace := token.
	self advance.
	(token isOperator: #'}') ifFalse: [ aCollection add: brace -> (self expression: 0) ].
	self expect: #'}'
]

{ #category : 'private - prefix' }
JSONataParser >> parseEnd: aToken [
	"The end is where an operand should be. The resolver reports it, after any other error of syntax."

	^ self leaf: #resolveEnd: token: aToken
]

{ #category : 'private - infix' }
JSONataParser >> parseFilter: aToken left: aNode [

	| node |
	(token isOperator: #']') ifTrue: [
			aNode keepArray.
			self advance.
			^ self finish: aNode from: aNode start ].
	node := (self leaf: #resolveFilter: token: aToken)
		        left: aNode;
		        right: (self expression: 0);
		        yourself.
	self expect: #']' infix: true.
	^ self finish: node from: aNode start
]

{ #category : 'private - infix' }
JSONataParser >> parseFocus: aToken left: aNode [

	^ self checkVariableOf: (self
			   finish: #resolveFocus:
			   token: aToken
			   left: aNode
			   power: (Powers at: #@))
]

{ #category : 'private - infix' }
JSONataParser >> parseGroup: aToken left: aNode [

	| pairs |
	pairs := self parsePairs.
	^ self
		  finish: ((self leaf: #resolveGroup: token: aToken)
				   left: aNode;
				   parts: pairs;
				   yourself)
		  from: aNode start
]

{ #category : 'private - infix' }
JSONataParser >> parseIndex: aToken left: aNode [

	^ self checkVariableOf: (self
			   finish: #resolveIndex:
			   token: aToken
			   left: aNode
			   power: (Powers at: #'#'))
]

{ #category : 'private - prefix' }
JSONataParser >> parseItem [
	"An item of an array can be a range."

	| item range |
	item := self expression: 0.
	(token isOperator: #'..') ifFalse: [ ^ item ].
	range := (self leaf: #resolveBinary: token: token)
		         left: item;
		         yourself.
	self advance.
	range right: (self expression: 0).
	^ self finish: range from: item start
]

{ #category : 'private - functions' }
JSONataParser >> parseLambda: aToken keyword: aNode parameters: aCollection [
	"My parts are the parameters, my left side is the signature, and my right side is the body."

	| node |
	aCollection doWithIndex: [ :parameter :index |
			parameter isVariable ifFalse: [
					^ (self error: 'S0208' at: parameter)
						  value: index;
						  signal ] ].
	node := (self leaf: #resolveLambda: token: aToken)
		        parts: aCollection;
		        yourself.
	(token isOperator: #<) ifTrue: [ node left: self parseSignature ].
	self expect: #'{'.
	node right: (self expression: 0).
	self expect: #'}'.
	^ self finish: node from: aNode start
]

{ #category : 'private - prefix' }
JSONataParser >> parseLiteral: aToken [

	^ self leaf: #resolveLiteral: token: aToken
]

{ #category : 'private - prefix' }
JSONataParser >> parseName: aToken [

	^ self leaf: #resolveName: token: aToken
]

{ #category : 'private - prefix' }
JSONataParser >> parseNegation: aToken [

	| node |
	node := self leaf: #resolveNegation: token: aToken.
	node right: (self expression: 70).
	^ self finish: node from: aToken start
]

{ #category : 'private - prefix' }
JSONataParser >> parseObject: aToken [

	| pairs |
	pairs := self parsePairs.
	^ self
		  finish: ((self leaf: #resolveObject: token: aToken)
				   parts: pairs;
				   yourself)
		  from: aToken start
]

{ #category : 'private - prefix' }
JSONataParser >> parsePairs [
	"Read the keys and the values of an object up to its closing brace. Answer associations."

	| pairs |
	pairs := (token isOperator: #'}')
		         ifTrue: [ #(  ) ]
		         ifFalse: [
				         self listOf: [
						         | key |
						         key := self expression: 0.
						         self expect: #':'.
						         key -> (self expression: 0) ] ].
	self expect: #'}' infix: true.
	^ pairs
]

{ #category : 'private - prefix' }
JSONataParser >> parseParent: aToken [

	^ self leaf: #resolveParent: token: aToken
]

{ #category : 'private - infix' }
JSONataParser >> parsePath: aToken left: aNode [

	^ self
		  finish: #resolvePath:
		  token: aToken
		  left: aNode
		  power: (Powers at: #'.')
]

{ #category : 'private - prefix' }
JSONataParser >> parseRegex: aToken [

	^ self leaf: #resolveRegex: token: aToken
]

{ #category : 'private - functions' }
JSONataParser >> parseSignature [
	"Put the tokens together again up to the closing bracket."

	| opening text level |
	opening := token.
	level := 1.
	text := String streamContents: [ :stream |
			        stream << '<'.
			        [ level > 0 and: [ token isEnd not and: [ (token isOperator: #'{') not ] ] ] whileTrue: [
					        self advance.
					        (token isOperator: #>) ifTrue: [ level := level - 1 ].
					        (token isOperator: #<) ifTrue: [ level := level + 1 ].
					        stream << token value asString ] ].
	self expect: #>.
	^ [ JSONataSignature parse: text ]
		  on: JSONataError
		  do: [ :error |
				  error
					  source: source;
					  position: opening position + error position;
					  from: opening start to: previousStop;
					  pass ]
]

{ #category : 'private - infix' }
JSONataParser >> parseSort: aToken left: aNode [
	"My parts are associations from whether the order is descending to the expression to compare."

	| terms |
	self expect: #'('.
	terms := self listOf: [
			         | descending |
			         descending := token isOperator: #>.
			         (descending or: [ token isOperator: #< ]) ifTrue: [ self advance ].
			         descending -> (self expression: 0) ].
	self expect: #')'.
	^ self
		  finish: ((self leaf: #resolveSort: token: aToken)
				   left: aNode;
				   parts: terms;
				   yourself)
		  from: aNode start
]

{ #category : 'private - prefix' }
JSONataParser >> parseTemplate: aToken [
	"My parts are the pieces of text, as strings, and the expressions, each with the brace that opens it."

	| parts |
	parts := OrderedCollection new.
	[ token type == #templateEnd ] whileFalse: [
			token isEnd ifTrue: [
					^ (self error: 'S0107' at: token)
						  value: (aToken value = '<<'
								   ifTrue: [ '>>' ]
								   ifFalse: [ (Character value: 16rBB) asString ]);
						  signal ].
			token type == #templateText
				ifTrue: [
						parts add: token value.
						self advance ]
				ifFalse: [ self parseEmbeddedOn: parts ] ].
	self advanceInfix: true.
	^ self
		  finish: ((self leaf: #resolveTemplate: token: aToken)
				   parts: parts;
				   yourself)
		  from: aToken start
]

{ #category : 'private - prefix' }
JSONataParser >> parseTransform: aToken [
	"My parts are the pattern, the update and, when it is there, what to delete."

	| parts |
	parts := OrderedCollection with: (self expression: 0).
	self expect: #|.
	parts add: (self expression: 0).
	(token isOperator: #,) ifTrue: [
			self advance.
			parts add: (self expression: 0) ].
	self expect: #|.
	^ self
		  finish: ((self leaf: #resolveTransform: token: aToken)
				   parts: parts;
				   yourself)
		  from: aToken start
]

{ #category : 'private - prefix' }
JSONataParser >> parseVariable: aToken [

	^ self leaf: #resolveVariable: token: aToken
]

{ #category : 'private - prefix' }
JSONataParser >> parseWildcard: aToken [

	^ self leaf: #resolveWildcard: token: aToken
]

{ #category : 'initialization' }
JSONataParser >> setSource: aString [

	source := aString.
	scanner := JSONataScanner on: aString.
	previousStop := 0.
	depth := 0
]
