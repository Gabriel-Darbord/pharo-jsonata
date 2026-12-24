"
I am the call of a function. I evaluate the function, then the arguments from left to right, and then I apply the one to the others.
"
Class {
	#name : 'JSONataCallNode',
	#superclass : 'JSONataNode',
	#instVars : [
		'procedure',
		'arguments'
	],
	#category : 'JSONata-Nodes',
	#package : 'JSONata',
	#tag : 'Nodes'
}

{ #category : 'evaluating' }
JSONataCallNode >> argumentsFor: anObject in: aFrame [

	^ arguments collect: [ :argument | argument evaluate: anObject in: aFrame ]
]

{ #category : 'private - evaluating' }
JSONataCallNode >> checkFunction: anObject [

	^ anObject jsonataTypeSymbol == $f
		  ifTrue: [ anObject ]
		  ifFalse: [ self refuse: self notFunctionCode ]
]

{ #category : 'evaluating' }
JSONataCallNode >> functionFor: anObject in: aFrame [

	^ self checkFunction: (self functionOrValueFor: anObject in: aFrame)
]

{ #category : 'accessing' }
JSONataCallNode >> functionName [

	^ procedure functionName
]

{ #category : 'private - evaluating' }
JSONataCallNode >> functionOrValueFor: anObject in: aFrame [
	"Someone who writes `sum(a)` instead of `$sum(a)` is told so at once."

	| function |
	function := procedure evaluate: anObject in: aFrame.
	(function == Undefined and: [ self isDollarMissingIn: aFrame ]) ifTrue: [ ^ self refuse: self missingDollarCode ].
	^ function
]

{ #category : 'testing' }
JSONataCallNode >> givesPosition [
	"Answer whether an error in the function that I call is reported at my position."

	^ true
]

{ #category : 'testing' }
JSONataCallNode >> isCall [

	^ true
]

{ #category : 'private - evaluating' }
JSONataCallNode >> isDollarMissingIn: aFrame [

	procedure isPath ifFalse: [ ^ false ].
	^ procedure functionName isNotNil and: [ JSONataTruth ofNative: (aFrame lookup: procedure functionName asSymbol) ]
]

{ #category : 'accessing' }
JSONataCallNode >> missingDollarCode [

	^ 'T1005'
]

{ #category : 'accessing' }
JSONataCallNode >> notFunctionCode [

	^ 'T1006'
]

{ #category : 'accessing' }
JSONataCallNode >> procedure [
	"Answer the node whose value is the function."

	^ procedure
]

{ #category : 'initialization' }
JSONataCallNode >> procedure: aNode arguments: anArray [

	procedure := aNode.
	arguments := anArray
]

{ #category : 'private - evaluating' }
JSONataCallNode >> refuse: aCode [

	^ (self error: aCode)
		  token: self functionName;
		  signal
]

{ #category : 'accessing' }
JSONataCallNode >> typeName [

	^ 'function'
]

{ #category : 'evaluating' }
JSONataCallNode >> valueOn: anObject in: aFrame [

	^ self valueOn: anObject in: aFrame after: #(  )
]

{ #category : 'evaluating' }
JSONataCallNode >> valueOn: anObject in: aFrame after: anArray [
	"Answer the value of the function for the arguments of the array, then for mine."

	| function values |
	function := self functionOrValueFor: anObject in: aFrame.
	values := anArray , (self argumentsFor: anObject in: aFrame).
	^ aFrame evaluation
		  call: (self checkFunction: function)
		  with: values
		  context: anObject
		  from: self
		  in: aFrame
]

{ #category : 'resolving' }
JSONataCallNode >> withTailCalls [

	^ (JSONataTailCallNode new
		   source: source
		   position: position
		   from: start
		   to: stop)
		  call: self;
		  yourself
]
