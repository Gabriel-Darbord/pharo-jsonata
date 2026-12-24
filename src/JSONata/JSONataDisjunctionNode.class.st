"
I am `or`. When the left side is true, the right one is not evaluated.
"
Class {
	#name : 'JSONataDisjunctionNode',
	#superclass : 'JSONataBinaryNode',
	#category : 'JSONata-Nodes',
	#package : 'JSONata',
	#tag : 'Nodes'
}

{ #category : 'accessing' }
JSONataDisjunctionNode class >> operator [

	^ 'or'
]

{ #category : 'evaluating' }
JSONataDisjunctionNode >> valueOn: anObject in: aFrame [

	^ (self truthOf: (left evaluate: anObject in: aFrame)) or: [ self truthOf: (right evaluate: anObject in: aFrame) ]
]
