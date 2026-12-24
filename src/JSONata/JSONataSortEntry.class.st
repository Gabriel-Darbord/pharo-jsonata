"
I am one item to put in order. I evaluate each term of the order for my item once, and only when two items are equal for the terms before it.
"
Class {
	#name : 'JSONataSortEntry',
	#superclass : 'Object',
	#instVars : [
		'value',
		'context',
		'frame',
		'keys'
	],
	#pools : [
		'JSONataConstants'
	],
	#category : 'JSONata-Nodes',
	#package : 'JSONata',
	#tag : 'Nodes'
}

{ #category : 'instance creation' }
JSONataSortEntry class >> tuple: aTuple in: aFrame [

	^ self new setValue: aTuple context: aTuple context in: (JSONataFrame in: aFrame tuple: aTuple)
]

{ #category : 'instance creation' }
JSONataSortEntry class >> value: anObject in: aFrame [

	^ self new setValue: anObject context: anObject in: aFrame
]

{ #category : 'accessing' }
JSONataSortEntry >> keyAt: anIndex from: aNode [
	"The keys are asked for in order."

	keys size < anIndex ifTrue: [ keys := keys copyWith: (aNode evaluate: context in: frame) ].
	^ keys at: anIndex
]

{ #category : 'initialization' }
JSONataSortEntry >> setValue: anObject context: aContext in: aFrame [

	value := anObject.
	context := aContext.
	frame := aFrame.
	keys := #(  )
]

{ #category : 'evaluating' }
JSONataSortEntry >> value [

	^ value
]
