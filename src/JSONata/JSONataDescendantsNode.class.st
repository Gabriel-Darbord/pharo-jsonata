"
I am `**`: the input and everything inside it, without the arrays themselves.
"
Class {
	#name : 'JSONataDescendantsNode',
	#superclass : 'JSONataNode',
	#category : 'JSONata-Nodes',
	#package : 'JSONata',
	#tag : 'Nodes'
}

{ #category : 'accessing' }
JSONataDescendantsNode >> typeName [

	^ 'descendant'
]

{ #category : 'evaluating' }
JSONataDescendantsNode >> valueOn: anObject in: aFrame [

	^ self locating: [
			  (JSONataDescendantsVisitor in: aFrame evaluation)
				  visit: anObject;
				  result ]
]
