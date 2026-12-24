"
I am a function as a value of the language: it can be bound to a variable, passed to another function and applied.

`applyTo:context:in:` is the full call: it checks the arguments with the signature, if I have one, and makes the calls that my body leaves in tail position. `run:context:in:` does the work with arguments that need no check. `arity` tells a higher-order function how many arguments to give me.
"
Class {
	#name : 'JSONataFunction',
	#superclass : 'Object',
	#instVars : [
		'signature'
	],
	#pools : [
		'JSONataConstants'
	],
	#category : 'JSONata-Functions',
	#package : 'JSONata',
	#tag : 'Functions'
}

{ #category : 'applying' }
JSONataFunction >> applyTo: aCollection context: anObject in: aFrame [
	"Answer my value for the arguments. `anObject` is the current value, which can stand for the first argument."

	| result evaluation call |
	evaluation := aFrame evaluation.
	result := self invoke: aCollection context: anObject in: aFrame.
	[ (call := evaluation takeCall) isNil ] whileFalse: [ result := call makeWithContext: anObject in: aFrame ].
	^ result
]

{ #category : 'accessing' }
JSONataFunction >> arity [
	"Answer how many arguments a higher-order function gives me at most."

	^ self parameterCount
]

{ #category : 'applying' }
JSONataFunction >> checkCompleted: aCollection [
	"Answer the arguments that a partial application has put together, as I take them."

	^ signature ifNil: [ aCollection ] ifNotNil: [ signature check: aCollection context: Undefined ]
]

{ #category : 'private' }
JSONataFunction >> fit: aCollection to: anInteger [

	aCollection size = anInteger ifTrue: [ ^ aCollection asArray ].
	^ (1 to: anInteger) collect: [ :index | aCollection at: index ifAbsent: [ Undefined ] ] as: Array
]

{ #category : 'applying' }
JSONataFunction >> invoke: aCollection context: anObject in: aFrame [
	"Check the arguments and do the work. A call in tail position is left to be made."

	| arguments |
	arguments := signature ifNil: [ aCollection ] ifNotNil: [ signature check: aCollection context: anObject ].
	^ self run: arguments context: anObject in: aFrame
]

{ #category : 'testing' }
JSONataFunction >> isBuiltin [
	"Answer whether the language defines me."

	^ false
]

{ #category : 'converting' }
JSONataFunction >> jsonataAccept: aVisitor [

	^ aVisitor visitFunction: self
]

{ #category : 'converting' }
JSONataFunction >> jsonataTypeSymbol [

	^ $f
]

{ #category : 'accessing' }
JSONataFunction >> parameterCount [
	"Answer how many arguments I have."

	^ self subclassResponsibility
]

{ #category : 'applying' }
JSONataFunction >> run: aCollection context: anObject in: aFrame [
	"Do the work. What is missing among the arguments is no value, and what is too much is ignored."

	^ self subclassResponsibility
]

{ #category : 'accessing' }
JSONataFunction >> signature [

	^ signature
]

{ #category : 'accessing' }
JSONataFunction >> signature: aSignature [

	signature := aSignature
]
