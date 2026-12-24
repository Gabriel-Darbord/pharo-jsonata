"
I put values together as the function `$append` does: no value is left out, the items of an array are added one by one, and a value that is alone stays as it is.
"
Class {
	#name : 'JSONataAccumulator',
	#superclass : 'Object',
	#instVars : [
		'evaluation',
		'count',
		'content'
	],
	#pools : [
		'JSONataConstants'
	],
	#category : 'JSONata-Values',
	#package : 'JSONata',
	#tag : 'Values'
}

{ #category : 'instance creation' }
JSONataAccumulator class >> in: anEvaluation [

	^ self new
		  setEvaluation: anEvaluation;
		  yourself
]

{ #category : 'adding' }
JSONataAccumulator >> add: anObject [
	"The second value makes a new array: the first one may belong to the input."

	anObject == Undefined ifTrue: [ ^ self ].
	count := count + 1.
	count = 1 ifTrue: [ ^ content := anObject ].
	count = 2 ifTrue: [
			| first |
			first := content.
			content := JSONataList new.
			self append: first ].
	self append: anObject
]

{ #category : 'private' }
JSONataAccumulator >> append: anObject [

	anObject jsonataTypeSymbol == $a
		ifTrue: [ content addAll: anObject ]
		ifFalse: [ content add: anObject ].
	evaluation check: content
]

{ #category : 'initialization' }
JSONataAccumulator >> setEvaluation: anEvaluation [

	evaluation := anEvaluation.
	count := 0.
	content := Undefined
]

{ #category : 'evaluating' }
JSONataAccumulator >> value [
	"Answer what was added."

	^ content
]
