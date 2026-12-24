"
I am an operator between two operands. `operator` on my class side answers how my subclasses are written, and `nodeFor:` finds the one for an operator.

I evaluate both operands, from left to right, then `combine:with:in:` makes the value.
"
Class {
	#name : 'JSONataBinaryNode',
	#superclass : 'JSONataNode',
	#instVars : [
		'left',
		'right'
	],
	#category : 'JSONata-Nodes',
	#package : 'JSONata',
	#tag : 'Nodes'
}

{ #category : 'accessing' }
JSONataBinaryNode class >> nodeFor: aString [

	^ self allSubclasses detect: [ :class | class operator = aString ]
]

{ #category : 'accessing' }
JSONataBinaryNode class >> operator [
	"Answer how my instances are written, or nil when only my subclasses have instances."

	^ nil
]

{ #category : 'evaluating' }
JSONataBinaryNode >> combine: anObject with: anotherObject in: aFrame [

	^ self subclassResponsibility
]

{ #category : 'accessing' }
JSONataBinaryNode >> left [

	^ left
]

{ #category : 'initialization' }
JSONataBinaryNode >> left: aNode right: anotherNode [

	left := aNode.
	right := anotherNode
]

{ #category : 'errors' }
JSONataBinaryNode >> locate: anError [

	super locate: anError.
	anError token: self operator
]

{ #category : 'accessing' }
JSONataBinaryNode >> operator [

	^ self class operator
]

{ #category : 'accessing' }
JSONataBinaryNode >> right [

	^ right
]

{ #category : 'accessing' }
JSONataBinaryNode >> typeName [

	^ 'binary'
]

{ #category : 'evaluating' }
JSONataBinaryNode >> valueOn: anObject in: aFrame [

	| first |
	first := left evaluate: anObject in: aFrame.
	^ self combine: first with: (right evaluate: anObject in: aFrame) in: aFrame
]
