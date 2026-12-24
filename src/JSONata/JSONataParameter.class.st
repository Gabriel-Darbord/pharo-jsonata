"
I am one parameter of a JSONataSignature. `symbols` holds the letters of the types I accept, with m for a value that is missing. `quantifier` is empty, or `?` for zero or one argument, or `+` for one or more; a second `?` asks for as few as possible. `contextSymbols` are the types that the context may have when it replaces my argument, or nil when it does not.
"
Class {
	#name : 'JSONataParameter',
	#superclass : 'Object',
	#instVars : [
		'type',
		'symbols',
		'subtype',
		'quantifier',
		'contextSymbols'
	],
	#pools : [
		'JSONataConstants'
	],
	#category : 'JSONata-Functions',
	#package : 'JSONata',
	#tag : 'Functions'
}

{ #category : 'instance creation' }
JSONataParameter class >> type: aString symbols: anotherString [

	^ self new setType: aString symbols: anotherString
]

{ #category : 'testing' }
JSONataParameter >> accepts: aCharacter [

	^ symbols includes: aCharacter
]

{ #category : 'testing' }
JSONataParameter >> acceptsContext: aCharacter [

	^ contextSymbols includes: aCharacter
]

{ #category : 'accessing' }
JSONataParameter >> addQuantifier: aString [

	quantifier := quantifier , aString
]

{ #category : 'private - checking' }
JSONataParameter >> allowsItemsOf: aCollection [
	"Only the first letter of the subtype counts."

	aCollection ifEmpty: [ ^ true ].
	subtype ifEmpty: [ ^ false ].
	^ aCollection allSatisfy: [ :item | item jsonataTypeSymbol == subtype first ]
]

{ #category : 'checking' }
JSONataParameter >> check: anObject index: anIndex count: anInteger [
	"Answer the argument as the function takes it. The count tells how many arguments I take in all."

	| symbol |
	self isArray ifFalse: [ ^ anObject ].
	symbol := anObject jsonataTypeSymbol.
	symbol == $m ifTrue: [ ^ anObject ].
	symbol == $a ifTrue: [
			(subtype isNil or: [ self allowsItemsOf: anObject ]) ifFalse: [ ^ self refuse: anObject index: anIndex ].
			^ anObject ].
	(subtype isNil or: [ anInteger = 1 and: [ subtype size = 1 and: [ subtype first == symbol ] ] ]) ifFalse: [
		^ self refuse: anObject index: anIndex ].
	^ JSONataList with: anObject
]

{ #category : 'checking' }
JSONataParameter >> checkContext: anObject index: anIndex [

	(self acceptsContext: anObject jsonataTypeSymbol) ifTrue: [ ^ anObject ].
	^ (JSONataError code: 'T0411')
		  value: anObject;
		  index: anIndex;
		  signal
]

{ #category : 'testing' }
JSONataParameter >> isArray [

	^ type = 'a'
]

{ #category : 'testing' }
JSONataParameter >> isFromContext [

	^ contextSymbols isNotNil
]

{ #category : 'testing' }
JSONataParameter >> isLazy [

	^ quantifier size = 2
]

{ #category : 'testing' }
JSONataParameter >> isRepeated [

	^ quantifier beginsWith: '+'
]

{ #category : 'testing' }
JSONataParameter >> isWellFormed [

	^ #( '' '?' '+' '??' '+?' ) includes: quantifier
]

{ #category : 'accessing' }
JSONataParameter >> minimum [

	^ (quantifier beginsWith: '?')
		  ifTrue: [ 0 ]
		  ifFalse: [ 1 ]
]

{ #category : 'private - checking' }
JSONataParameter >> refuse: anObject index: anIndex [

	^ (JSONataError code: 'T0412')
		  value: anObject;
		  index: anIndex;
		  insertAt: 'type' put: self subtypeName;
		  signal
]

{ #category : 'accessing' }
JSONataParameter >> runIn: aString from: anIndex [
	"Answer how many of the arguments I can take, from the one at the index."

	| last |
	last := self isRepeated
		        ifTrue: [ aString size ]
		        ifFalse: [ anIndex min: aString size ].
	anIndex to: last do: [ :index | (self accepts: (aString at: index)) ifFalse: [ ^ index - anIndex ] ].
	^ last - anIndex + 1 max: 0
]

{ #category : 'initialization' }
JSONataParameter >> setType: aString symbols: anotherString [

	type := aString.
	symbols := anotherString.
	quantifier := ''
]

{ #category : 'accessing' }
JSONataParameter >> subtype [

	^ subtype
]

{ #category : 'accessing' }
JSONataParameter >> subtype: aString [

	subtype := aString
]

{ #category : 'accessing' }
JSONataParameter >> subtypeName [
	"Answer the plural that the messages use, or Undefined."

	#( 'a' 'arrays' 'b' 'booleans' 'f' 'functions' 'n' 'numbers' 'o' 'objects' 's' 'strings' ) pairsDo: [ :symbol :name |
		symbol = subtype ifTrue: [ ^ name ] ].
	^ Undefined
]

{ #category : 'initialization' }
JSONataParameter >> takeFromContext [
	"A quantifier that stands before the dash lets any context in."

	contextSymbols := (quantifier beginsWith: '?')
		                  ifTrue: [ 'asnblfom' ]
		                  ifFalse: [ symbols ].
	self addQuantifier: '?'
]

{ #category : 'testing' }
JSONataParameter >> takesSubtype [

	^ type = 'a' or: [ type = 'f' ]
]

{ #category : 'accessing' }
JSONataParameter >> type [

	^ type
]
