"
I am `and`. When the left side is false, the right one is not evaluated.
"
Class {
	#name : 'JSONataConjunctionNode',
	#superclass : 'JSONataBinaryNode',
	#category : 'JSONata-Nodes',
	#package : 'JSONata',
	#tag : 'Nodes'
}

{ #category : 'accessing' }
JSONataConjunctionNode class >> operator [

	^ 'and'
]

{ #category : 'evaluating' }
JSONataConjunctionNode >> valueOn: anObject in: aFrame [

	^ (self truthOf: (left evaluate: anObject in: aFrame)) and: [ self truthOf: (right evaluate: anObject in: aFrame) ]
]
