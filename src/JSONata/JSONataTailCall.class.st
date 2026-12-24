"
I am a call that a function left to be made after its own end, so that it does not nest.
"
Class {
	#name : 'JSONataTailCall',
	#superclass : 'Object',
	#instVars : [
		'node',
		'input',
		'frame',
		'hasArguments'
	],
	#pools : [
		'JSONataConstants'
	],
	#category : 'JSONata-Functions',
	#package : 'JSONata',
	#tag : 'Functions'
}

{ #category : 'instance creation' }
JSONataTailCall class >> node: aNode input: anObject frame: aFrame [

	^ self new setNode: aNode input: anObject frame: aFrame
]

{ #category : 'accessing' }
JSONataTailCall >> functionName [

	^ node functionName
]

{ #category : 'testing' }
JSONataTailCall >> givesPosition [
	"An error in my arguments has its own position."

	^ hasArguments
]

{ #category : 'initialization' }
JSONataTailCall >> initialize [

	super initialize.
	hasArguments := false
]

{ #category : 'errors' }
JSONataTailCall >> locate: anError [
	"The place is the whole call, but the position is that of the function, as in the reference."

	node locate: anError.
	anError position: self position
]

{ #category : 'evaluating' }
JSONataTailCall >> makeWithContext: anObject in: aFrame [
	"The function that left me has ended. Its variables are still there for my arguments."

	| function values |
	frame evaluation replaceCallBy: self.
	function := node functionFor: input in: frame.
	values := node argumentsFor: input in: frame.
	hasArguments := true.
	^ function invoke: values context: anObject in: aFrame
]

{ #category : 'accessing' }
JSONataTailCall >> position [

	^ node procedure position
]

{ #category : 'initialization' }
JSONataTailCall >> setNode: aNode input: anObject frame: aFrame [

	node := aNode.
	input := anObject.
	frame := aFrame
]
