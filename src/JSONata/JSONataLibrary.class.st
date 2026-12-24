"
I am the standard library of JSONata. Each function is a method of one of my subclasses, with a pragma that gives its name in an expression and its signature:

	reverse: anArray

		<jsonata: 'reverse' signature: '<a:a>'>

Only the methods that carry the pragma can be reached from an expression. One instance of a subclass serves one call: it knows the current value and the variables that the caller sees.

	(JSONataLibrary at: #reverse) name >>> 'reverse'

A subclass that a program adds is part of the language after `JSONataLibrary reset`. To give a function to one expression only, use `define:as:` instead.
"
Class {
	#name : 'JSONataLibrary',
	#superclass : 'Object',
	#instVars : [
		'frame',
		'input'
	],
	#pools : [
		'JSONataConstants'
	],
	#classInstVars : [
		'functions'
	],
	#category : 'JSONata-Libraries',
	#package : 'JSONata',
	#tag : 'Libraries'
}

{ #category : 'accessing' }
JSONataLibrary class >> at: aSymbol [
	"Answer the function of that name, or Undefined."

	^ JSONataLibrary functions at: aSymbol ifAbsent: [ Undefined ]
]

{ #category : 'private' }
JSONataLibrary class >> forgetFunctions [

	functions := nil
]

{ #category : 'accessing' }
JSONataLibrary class >> functions [

	^ functions ifNil: [ functions := self readFunctions ]
]

{ #category : 'instance creation' }
JSONataLibrary class >> in: aFrame input: anObject [

	^ self new setFrame: aFrame input: anObject
]

{ #category : 'private' }
JSONataLibrary class >> readFunctions [

	| found |
	found := IdentityDictionary new.
	self withAllSubclassesDo: [ :library |
			library methods do: [ :method |
					method pragmas do: [ :pragma |
							(pragma selector beginsWith: 'jsonata:') ifTrue: [
									| builtin |
									builtin := JSONataBuiltin from: pragma.
									found at: builtin name asSymbol put: builtin ] ] ] ].
	^ found
]

{ #category : 'class initialization' }
JSONataLibrary class >> reset [
	"Read the functions again, because a method has changed."

	<script>
	JSONataLibrary forgetFunctions
]

{ #category : 'applying' }
JSONataLibrary >> apply: aFunction to: aCollection [

	^ aFunction applyInsideTo: aCollection context: nil in: frame
]

{ #category : 'applying' }
JSONataLibrary >> apply: aFunction to: anObject with: anotherObject with: aThirdObject [
	"The function gets the second and the third value only if it can take them."

	| arity |
	arity := aFunction arity.
	arity < 2 ifTrue: [ ^ self apply: aFunction to: { anObject } ].
	arity = 2 ifTrue: [
			^ self apply: aFunction to: {
					  anObject.
					  anotherObject } ].
	^ self apply: aFunction to: {
			  anObject.
			  anotherObject.
			  aThirdObject }
]

{ #category : 'applying' }
JSONataLibrary >> argument: anInteger of: aFunction for: anObject [
	"Answer the array or the object that each call gives to the function as this argument. A function that does not take it needs no preparation."

	^ aFunction arity < anInteger
		  ifTrue: [ anObject ]
		  ifFalse: [ aFunction prepare: anObject in: self evaluation ]
]

{ #category : 'errors' }
JSONataLibrary >> error: aCode value: anObject index: anInteger [
	"Refuse one of the arguments, counted from 1."

	^ (JSONataError code: aCode)
		  value: anObject;
		  index: anInteger;
		  signal
]

{ #category : 'accessing' }
JSONataLibrary >> evaluation [

	^ frame evaluation
]

{ #category : 'initialization' }
JSONataLibrary >> setFrame: aFrame input: anObject [

	frame := aFrame.
	input := anObject
]
