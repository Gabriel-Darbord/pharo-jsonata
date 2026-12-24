"
I am a call with holes, `$substring(?, 0, 3)`: I answer a function that takes the arguments which the question marks stand for.
"
Class {
	#name : 'JSONataPartialNode',
	#superclass : 'JSONataCallNode',
	#instVars : [
		'holes'
	],
	#category : 'JSONata-Nodes',
	#package : 'JSONata',
	#tag : 'Nodes'
}

{ #category : 'testing' }
JSONataPartialNode >> isCall [

	^ false
]

{ #category : 'accessing' }
JSONataPartialNode >> missingDollarCode [

	^ 'T1007'
]

{ #category : 'accessing' }
JSONataPartialNode >> notFunctionCode [

	^ 'T1008'
]

{ #category : 'initialization' }
JSONataPartialNode >> procedure: aNode arguments: anArray [

	super procedure: aNode arguments: anArray.
	holes := anArray collect: [ :argument | argument isPlaceholder ]
]

{ #category : 'accessing' }
JSONataPartialNode >> typeName [

	^ 'partial'
]

{ #category : 'evaluating' }
JSONataPartialNode >> valueOn: anObject in: aFrame [
	"The arguments come first here, as in the reference."

	| values |
	values := self argumentsFor: anObject in: aFrame.
	^ JSONataPartialFunction of: (self functionFor: anObject in: aFrame) arguments: values holes: holes
]

{ #category : 'resolving' }
JSONataPartialNode >> withTailCalls [

	^ self
]
