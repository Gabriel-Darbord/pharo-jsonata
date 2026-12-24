"
I am what `function($x) { ... }` answers: the definition, with the variables and the current value of the place where it was evaluated.
"
Class {
	#name : 'JSONataClosure',
	#superclass : 'JSONataFunction',
	#instVars : [
		'node',
		'input',
		'frame'
	],
	#category : 'JSONata-Functions',
	#package : 'JSONata',
	#tag : 'Functions'
}

{ #category : 'instance creation' }
JSONataClosure class >> node: aNode input: anObject frame: aFrame [

	^ self new setNode: aNode input: anObject frame: aFrame
]

{ #category : 'applying' }
JSONataClosure >> checkCompleted: aCollection [
	"The reference does not check the arguments of a function that was partially applied."

	^ aCollection
]

{ #category : 'accessing' }
JSONataClosure >> node [

	^ node
]

{ #category : 'accessing' }
JSONataClosure >> parameterCount [

	^ node parameters size
]

{ #category : 'printing' }
JSONataClosure >> printOn: aStream [

	super printOn: aStream.
	aStream << '(' << node excerpt << ')'
]

{ #category : 'applying' }
JSONataClosure >> run: aCollection context: anObject in: aFrame [
	"I see the variables of the place where I was made, and I work for the evaluation that calls me."

	^ node body evaluate: input in: (JSONataFrame
			   in: frame
			   evaluation: aFrame evaluation
			   names: node parameters
			   values: (self fit: aCollection to: node parameters size))
]

{ #category : 'initialization' }
JSONataClosure >> setNode: aNode input: anObject frame: aFrame [

	node := aNode.
	input := anObject.
	frame := aFrame.
	signature := node signature
]
