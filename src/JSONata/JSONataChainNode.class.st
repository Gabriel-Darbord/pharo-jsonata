"
I am `~>`: the value on my left is the first argument of the function on my right. Between two functions, I make a function that applies them in turn.
"
Class {
	#name : 'JSONataChainNode',
	#superclass : 'JSONataNode',
	#instVars : [
		'left',
		'right'
	],
	#category : 'JSONata-Nodes',
	#package : 'JSONata',
	#tag : 'Nodes'
}

{ #category : 'testing' }
JSONataChainNode >> givesPosition [
	"In the reference, a function that `~>` calls does not know where it is called."

	^ false
]

{ #category : 'initialization' }
JSONataChainNode >> left: aNode right: anotherNode [

	left := aNode.
	right := anotherNode
]

{ #category : 'accessing' }
JSONataChainNode >> typeName [

	^ 'apply'
]

{ #category : 'evaluating' }
JSONataChainNode >> valueOn: anObject in: aFrame [
	"A call on the right takes the value as its first argument. What follows the call, such as a predicate, is then ignored, as in the reference."

	| value function |
	value := left evaluate: anObject in: aFrame.
	right isCall ifTrue: [ ^ right valueOn: anObject in: aFrame after: { value } ].
	function := right evaluate: anObject in: aFrame.
	function jsonataTypeSymbol == $f ifFalse: [
			^ (self error: 'T2006')
				  value: function;
				  signal ].
	^ value jsonataTypeSymbol == $f
		  ifTrue: [ JSONataComposition of: value then: function ]
		  ifFalse: [
				  aFrame evaluation
					  call: function
					  with: { value }
					  context: nil
					  from: self
					  in: aFrame ]
]
