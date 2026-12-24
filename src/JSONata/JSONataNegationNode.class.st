"
I am the sign that changes a number to its opposite. The resolver applies it at once to a number written in the expression.
"
Class {
	#name : 'JSONataNegationNode',
	#superclass : 'JSONataNode',
	#instVars : [
		'expression'
	],
	#category : 'JSONata-Nodes',
	#package : 'JSONata',
	#tag : 'Nodes'
}

{ #category : 'accessing' }
JSONataNegationNode >> expression: aNode [

	expression := aNode
]

{ #category : 'accessing' }
JSONataNegationNode >> typeName [

	^ 'unary'
]

{ #category : 'evaluating' }
JSONataNegationNode >> valueOn: anObject in: aFrame [

	| value |
	value := expression evaluate: anObject in: aFrame.
	value == Undefined ifTrue: [ ^ value ].
	(self locating: [ JSONataNumbers isNumeric: value ]) ifTrue: [ ^ JSONataNumbers negate: (JSONataNumbers normalize: value) ].
	^ (self error: 'D1002')
		  value: value;
		  token: '-';
		  signal
]
