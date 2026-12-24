"
I am a Pharo block that the program registered as a function. It receives plain Pharo values, and its answer must be a value of the language.

An error in the block is not mine: it goes to the program as it is. No limit interrupts the block.
"
Class {
	#name : 'JSONataBlockFunction',
	#superclass : 'JSONataFunction',
	#instVars : [
		'block'
	],
	#category : 'JSONata-Functions',
	#package : 'JSONata',
	#tag : 'Functions'
}

{ #category : 'instance creation' }
JSONataBlockFunction class >> on: aBlock signature: aStringOrNil [

	^ self new
		  block: aBlock;
		  signature: (aStringOrNil ifNotNil: [ JSONataSignature parse: aStringOrNil ]);
		  yourself
]

{ #category : 'accessing' }
JSONataBlockFunction >> block: aBlock [

	block := aBlock
]

{ #category : 'accessing' }
JSONataBlockFunction >> parameterCount [

	^ block numArgs
]

{ #category : 'applying' }
JSONataBlockFunction >> prepare: anObject in: anEvaluation [
	"What is exported already is not copied again."

	^ anEvaluation export: anObject
]

{ #category : 'applying' }
JSONataBlockFunction >> run: aCollection context: anObject in: aFrame [
	"The block gets a copy of what the evaluation made, so nothing it does can change a value of the language."

	| evaluation arguments |
	evaluation := aFrame evaluation.
	arguments := (self fit: aCollection to: block numArgs) collect: [ :argument | evaluation export: argument ].
	^ evaluation guard: [
			  | result |
			  result := block valueWithArguments: arguments.
			  result jsonataTypeSymbol.
			  result ]
]
