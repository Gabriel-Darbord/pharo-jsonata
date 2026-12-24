"
I am the signature of a function: which arguments it takes. I check the arguments of a call and give them their final form.

`<s-nn?:s>` reads: a string, taken from the context when it is not given; a number; a number that may be missing; and the function answers a string. The letters are s, n, b, l for null, a, o, f, j for any JSON value and x for anything. `(sn)` allows several types, `a<n>` asks for an array of numbers, `+` allows several arguments, `?` allows none, and `-` takes the context.

A single value given for an array becomes an array of one item.

```smalltalk
(JSONataSignature parse: '<s-nn?:s>') parameters size	""3""
```
"
Class {
	#name : 'JSONataSignature',
	#superclass : 'Object',
	#instVars : [
		'definition',
		'parameters'
	],
	#pools : [
		'JSONataConstants'
	],
	#category : 'JSONata-Functions',
	#package : 'JSONata',
	#tag : 'Functions'
}

{ #category : 'instance creation' }
JSONataSignature class >> parse: aString [
	"Answer the signature. The position of an error counts from the opening bracket."

	^ self new parse: aString
]

{ #category : 'checking' }
JSONataSignature >> check: aCollection context: anObject [
	"Answer the arguments as the function takes them: the context stands for a missing one that allows it, and a value that is not an array is put in one where an array is wanted."

	| types counts |
	types := String new: aCollection size.
	aCollection doWithIndex: [ :argument :index | types at: index put: argument jsonataTypeSymbol ].
	counts := self countsFor: types first: parameters size toEnd: true.
	counts ifNil: [ ^ self refuse: aCollection typed: types ].
	^ self take: aCollection counts: counts context: anObject
]

{ #category : 'parsing' }
JSONataSignature >> closingOf: opening with: closing from: anIndex [

	| level |
	level := 0.
	anIndex to: definition size do: [ :index |
			(definition at: index) == opening ifTrue: [ level := level + 1 ].
			(definition at: index) == closing ifTrue: [
					level := level - 1.
					level = 0 ifTrue: [ ^ index ] ] ].
	^ definition size + 1
]

{ #category : 'private - checking' }
JSONataSignature >> countsFor: types first: anInteger toEnd: aBoolean [
	"Answer how many arguments each of my first parameters takes, or nil if they do not fit. Each takes as many as it can."

	^ (self
		   countsFor: types
		   first: anInteger
		   toEnd: aBoolean
		   fits: nil) ifNil: [
			  | fits |
			  fits := self fitsFor: types first: anInteger toEnd: aBoolean.
			  (fits first at: 1) ifTrue: [
					  self
						  countsFor: types
						  first: anInteger
						  toEnd: aBoolean
						  fits: fits ] ]
]

{ #category : 'private - checking' }
JSONataSignature >> countsFor: types first: anInteger toEnd: aBoolean fits: fits [
	"With the table of `fitsFor:first:toEnd:`, a parameter leaves enough for those after it."

	| counts start |
	counts := Array new: anInteger.
	start := 1.
	1 to: anInteger do: [ :index |
			| parameter run count |
			parameter := parameters at: index.
			run := parameter runIn: types from: start.
			run < parameter minimum ifTrue: [ ^ nil ].
			count := parameter isLazy
				         ifTrue: [ parameter minimum ]
				         ifFalse: [ run ].
			fits ifNotNil: [
					[ (fits at: index + 1) at: start + count ] whileFalse: [
							count := parameter isLazy
								         ifTrue: [ count + 1 ]
								         ifFalse: [ count - 1 ] ] ].
			counts at: index put: count.
			start := start + count ].
	^ (aBoolean not or: [ start > types size ]) ifTrue: [ counts ]
]

{ #category : 'accessing' }
JSONataSignature >> definition [

	^ definition
]

{ #category : 'private - checking' }
JSONataSignature >> fitsFor: types first: anInteger toEnd: aBoolean [
	"Answer, for each parameter and one more, at which arguments it can start so that it and those after it fit."

	| fits |
	fits := (1 to: anInteger + 1) collect: [ :each | Array new: types size + 1 withAll: aBoolean not ] as: Array.
	fits last at: types size + 1 put: true.
	anInteger to: 1 by: -1 do: [ :index |
			| parameter |
			parameter := parameters at: index.
			1 to: types size + 1 do: [ :start |
					(fits at: index)
						at: start
						put:
						((parameter minimum to: (parameter runIn: types from: start)) anySatisfy: [ :count | (fits at: index + 1) at: start + count ]) ] ].
	^ fits
]

{ #category : 'accessing' }
JSONataSignature >> parameters [

	^ parameters
]

{ #category : 'parsing' }
JSONataSignature >> parse: aString [
	"Read up to the colon: the type of the answer is not checked. A letter that has no meaning is ignored."

	| index |
	definition := aString.
	parameters := OrderedCollection new.
	index := 2.
	[ index > aString size or: [ (aString at: index) == $: ] ] whileFalse: [ index := (self parseAt: index) + 1 ].
	(parameters allSatisfy: [ :parameter | parameter isWellFormed ]) ifFalse: [
			^ (JSONataError code: 'P3002')
				  position: 0;
				  value: aString;
				  signal ].
	parameters := parameters asArray
]

{ #category : 'parsing' }
JSONataSignature >> parseAt: anIndex [
	"Answer the index of the last character that was used."

	| symbol |
	symbol := definition at: anIndex.
	self typeSymbolsOf: symbol ifPresent: [ :symbols |
			parameters add: (JSONataParameter type: symbol asString symbols: symbols).
			^ anIndex ].
	symbol == $( ifTrue: [ ^ self parseChoiceAt: anIndex ].
	symbol == $< ifTrue: [ ^ self parseSubtypeAt: anIndex ].
	parameters ifEmpty: [ ^ anIndex ].
	symbol == $- ifTrue: [ parameters last takeFromContext ].
	(symbol == $? or: [ symbol == $+ ]) ifTrue: [ parameters last addQuantifier: symbol asString ].
	^ anIndex
]

{ #category : 'parsing' }
JSONataSignature >> parseChoiceAt: anIndex [

	| closing choice |
	closing := self closingOf: $( with: $) from: anIndex.
	choice := definition copyFrom: anIndex + 1 to: closing - 1.
	(choice includes: $<) ifTrue: [
			^ (JSONataError code: 'S0402')
				  position: anIndex - 1;
				  value: choice;
				  signal ].
	parameters add:
		(JSONataParameter type: (String streamContents: [ :stream | stream << '(' << choice << ')' ]) symbols: choice , 'm').
	^ closing
]

{ #category : 'parsing' }
JSONataSignature >> parseSubtypeAt: anIndex [

	| closing |
	(parameters isEmpty or: [ parameters last takesSubtype not ]) ifTrue: [
			^ (JSONataError code: 'S0401')
				  position: anIndex - 1;
				  value: (parameters ifEmpty: [ JSONataUndefined soleInstance ] ifNotEmpty: [ parameters last type ]);
				  signal ].
	closing := self closingOf: $< with: $> from: anIndex.
	parameters last subtype: (definition copyFrom: anIndex + 1 to: closing - 1).
	^ closing
]

{ #category : 'printing' }
JSONataSignature >> printOn: aStream [

	super printOn: aStream.
	aStream << '(' << definition << ')'
]

{ #category : 'private - checking' }
JSONataSignature >> refuse: aCollection typed: types [
	"The wrong argument is the first that the parameters before it cannot take."

	| counts index |
	counts := (parameters size to: 0 by: -1)
		          detect: [ :count | (self countsFor: types first: count toEnd: false) isNotNil ]
		          ifFound: [ :count | self countsFor: types first: count toEnd: false ]
		          ifNone: [ #(  ) ].
	index := counts inject: 1 into: [ :sum :count | sum + count ].
	^ (JSONataError code: 'T0410')
		  value: (aCollection at: index ifAbsent: [ Undefined ]);
		  index: index;
		  signal
]

{ #category : 'private - checking' }
JSONataSignature >> take: aCollection counts: counts context: anObject [
	"A parameter that took nothing still uses up an argument, as in the reference: those after it can then miss some."

	| result next |
	result := OrderedCollection new: aCollection size + 2.
	next := 1.
	parameters with: counts do: [ :parameter :count |
			next to: next + count - 1 do: [ :index |
			result add: (parameter check: (aCollection at: index ifAbsent: [ Undefined ]) index: index count: count) ].
			next := next + count.
			count = 0 ifTrue: [
					parameter isFromContext
						ifTrue: [ result add: (parameter checkContext: anObject index: next) ]
						ifFalse: [
								result add: (aCollection at: next ifAbsent: [ Undefined ]).
								next := next + 1 ] ] ].
	^ result
]

{ #category : 'parsing' }
JSONataSignature >> typeSymbolsOf: aCharacter ifPresent: aBlock [
	"An argument may be missing, unless it is a function."

	('snblo' includes: aCharacter) ifTrue: [ ^ aBlock value: (String with: aCharacter with: $m) ].
	aCharacter == $f ifTrue: [ ^ aBlock value: 'f' ].
	aCharacter == $j ifTrue: [ ^ aBlock value: 'asnblom' ].
	(aCharacter == $a or: [ aCharacter == $x ]) ifTrue: [ ^ aBlock value: 'asnblfom' ]
]
