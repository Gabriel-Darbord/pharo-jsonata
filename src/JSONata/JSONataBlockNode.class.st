"
I am expressions in parentheses, separated by semicolons. I answer the value of the last one. The variables that are bound inside me end with me.
"
Class {
	#name : 'JSONataBlockNode',
	#superclass : 'JSONataNode',
	#instVars : [
		'expressions'
	],
	#category : 'JSONata-Nodes',
	#package : 'JSONata',
	#tag : 'Nodes'
}

{ #category : 'resolving' }
JSONataBlockNode >> addExpression: aNode [

	expressions := expressions copyWith: aNode.
	self takeParentsOf: aNode.
	aNode startsWithArray ifTrue: [ isConstructed := true ]
]

{ #category : 'initialization' }
JSONataBlockNode >> initialize [

	super initialize.
	expressions := #(  )
]

{ #category : 'resolving' }
JSONataBlockNode >> seekParent: aSlot [
	"The last expression gives my value."

	expressions ifEmpty: [ ^ self ].
	isTuple := true.
	expressions last seekParent: aSlot
]

{ #category : 'accessing' }
JSONataBlockNode >> typeName [

	^ 'block'
]

{ #category : 'evaluating' }
JSONataBlockNode >> valueOn: anObject in: aFrame [

	| result frame |
	result := Undefined.
	frame := JSONataFrame in: aFrame.
	expressions do: [ :expression | result := expression evaluate: anObject in: frame ].
	^ result
]

{ #category : 'resolving' }
JSONataBlockNode >> withTailCalls [

	expressions ifNotEmpty: [ expressions at: expressions size put: expressions last inTailPosition ]
]
