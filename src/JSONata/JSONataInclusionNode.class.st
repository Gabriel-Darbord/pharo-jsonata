"
I am `in`: whether the value on my left is an item of the array on my right.
"
Class {
	#name : 'JSONataInclusionNode',
	#superclass : 'JSONataBinaryNode',
	#category : 'JSONata-Nodes',
	#package : 'JSONata',
	#tag : 'Nodes'
}

{ #category : 'accessing' }
JSONataInclusionNode class >> operator [

	^ 'in'
]

{ #category : 'evaluating' }
JSONataInclusionNode >> combine: anObject with: anotherObject in: aFrame [
	"An array or an object is an item only if it is the same object, as in the reference. So only scalars are compared."

	| items |
	(anObject == Undefined or: [ anotherObject == Undefined ]) ifTrue: [ ^ false ].
	items := anotherObject jsonataTypeSymbol == $a
		         ifTrue: [ anotherObject ]
		         ifFalse: [ { anotherObject } ].
	aFrame evaluation spend: items size.
	^ ('ao' includes: anObject jsonataTypeSymbol)
		  ifTrue: [ items identityIncludes: anObject ]
		  ifFalse: [ items anySatisfy: [ :item | JSONataEquality is: anObject equalTo: item in: aFrame evaluation ] ]
]
