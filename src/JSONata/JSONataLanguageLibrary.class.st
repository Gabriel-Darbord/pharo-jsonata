"
I implement the functions on any value, `$error`, `$assert`, and `$eval`, which evaluates a string as an expression that sees the variables of its caller.

	(JSONata evaluate: '( $x := 2; $eval(""$x + 1"") )' on: nil) >>> 3

The limits of the evaluation go on counting inside `$eval`.
"
Class {
	#name : 'JSONataLanguageLibrary',
	#superclass : 'JSONataLibrary',
	#category : 'JSONata-Libraries',
	#package : 'JSONata',
	#tag : 'Libraries'
}

{ #category : 'functions' }
JSONataLanguageLibrary >> assert: aBoolean message: aString [

	<jsonata: 'assert' signature: '<bs?:x>'>
	aBoolean == true ifTrue: [ ^ Undefined ].
	^ self signal: 'D3141' message: aString default: '$assert() statement failed'
]

{ #category : 'functions' }
JSONataLanguageLibrary >> booleanOf: anObject [

	<jsonata: 'boolean' signature: '<x-:b>'>
	anObject == Undefined ifTrue: [ ^ Undefined ].
	^ JSONataTruth of: anObject
]

{ #category : 'functions' }
JSONataLanguageLibrary >> clone: anObject [

	<jsonata: 'clone' signature: '<(oa)-:o>'>
	anObject == Undefined ifTrue: [ ^ Undefined ].
	^ (JSONataCopier in: self evaluation) visit: ((anObject isJSONataSequence and: [ anObject isWrapper ])
			   ifTrue: [ anObject first ]
			   ifFalse: [ anObject ])
]

{ #category : 'functions' }
JSONataLanguageLibrary >> error: aString [

	<jsonata: 'error' signature: '<s?:x>'>
	^ self signal: 'D3137' message: aString default: '$error() function evaluated'
]

{ #category : 'functions' }
JSONataLanguageLibrary >> evaluate: aString on: anObject [
	"The expression sees the variables of the caller. An error in it becomes the cause of mine, unless a limit is reached."

	<jsonata: 'eval' signature: '<sx?:x>'>
	| node |
	aString == Undefined ifTrue: [ ^ Undefined ].
	self evaluation spend: aString size.
	node := self wrap: 'D3120' in: [ JSONataResolver nodeOf: aString ].
	^ self wrap: 'D3121' in: [ node evaluate: (self inputFrom: anObject) in: frame ]
]

{ #category : 'functions' }
JSONataLanguageLibrary >> exists: anObject [

	<jsonata: 'exists' signature: '<x:b>'>
	^ anObject ~~ Undefined
]

{ #category : 'private' }
JSONataLanguageLibrary >> inputFrom: anObject [

	anObject == Undefined ifTrue: [ ^ input ].
	^ (anObject jsonataTypeSymbol == $a and: [ (anObject isJSONataValue and: [ anObject isJSONataSequence ]) not ])
		  ifTrue: [ JSONataSequence wrapping: anObject ]
		  ifFalse: [ anObject ]
]

{ #category : 'functions' }
JSONataLanguageLibrary >> negate: anObject [

	<jsonata: 'not' signature: '<x-:b>'>
	anObject == Undefined ifTrue: [ ^ Undefined ].
	^ (JSONataTruth of: anObject) not
]

{ #category : 'private' }
JSONataLanguageLibrary >> signal: aCode message: aString default: anotherString [

	^ (JSONataError code: aCode)
		  insertAt: 'message' put: ((aString == Undefined or: [ aString isEmpty ])
				   ifTrue: [ anotherString ]
				   ifFalse: [ aString ]);
		  signal
]

{ #category : 'functions' }
JSONataLanguageLibrary >> typeOf: anObject [
	"What is not a number, such as 0/0, is an object, as in the reference."

	<jsonata: 'type' signature: '<x:s>'>
	| symbol |
	symbol := anObject jsonataTypeSymbol.
	symbol == $m ifTrue: [ ^ Undefined ].
	(symbol == $n and: [ (JSONataNumbers isNumeric: anObject) not ]) ifTrue: [ ^ 'object' ].
	^ #( 'null' 'number' 'string' 'boolean' 'array' 'function' 'object' ) at: ('lnsbafo' indexOf: symbol)
]

{ #category : 'private' }
JSONataLanguageLibrary >> wrap: aCode in: aBlock [

	| evaluation failure result |
	evaluation := self evaluation.
	result := [ evaluation guard: aBlock ]
		          on: JSONataError
		          do: [ :error |
				          evaluation locate: error.
				          error isLimit ifTrue: [ error pass ].
				          failure := error ].
	failure ifNil: [ ^ result ].
	^ (JSONataError code: aCode)
		  value: failure messageText;
		  insertAt: 'cause' put: failure;
		  signal
]
