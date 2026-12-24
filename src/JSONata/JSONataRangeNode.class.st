"
I am `..` in an array constructor: the integers from one bound to the other.
"
Class {
	#name : 'JSONataRangeNode',
	#superclass : 'JSONataBinaryNode',
	#category : 'JSONata-Nodes',
	#package : 'JSONata',
	#tag : 'Nodes'
}

{ #category : 'accessing' }
JSONataRangeNode class >> operator [

	^ '..'
]

{ #category : 'private - evaluating' }
JSONataRangeNode >> bound: anObject refusal: aCode [

	anObject == Undefined ifTrue: [ ^ anObject ].
	(anObject isNumber and: [ JSONataNumbers isWhole: anObject ]) ifTrue: [ ^ anObject truncated ].
	^ (self error: aCode)
		  value: anObject;
		  signal
]

{ #category : 'evaluating' }
JSONataRangeNode >> combine: anObject with: anotherObject in: aFrame [

	| first last size |
	first := self bound: anObject refusal: 'T2003'.
	last := self bound: anotherObject refusal: 'T2004'.
	(first == Undefined or: [ last == Undefined or: [ first > last ] ]) ifTrue: [ ^ Undefined ].
	size := last - first + 1.
	size > self maximumSize ifTrue: [
			^ (self error: 'D2014')
				  value: size;
				  signal ].
	self locating: [ aFrame evaluation checkLength: size ].
	^ (JSONataSequence new: size)
		  addAll: (first to: last);
		  yourself
]

{ #category : 'accessing' }
JSONataRangeNode >> maximumSize [
	"The reference has this limit too."

	^ 10000000
]
