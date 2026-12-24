"
I am a call that is the last thing a function does. I do not make the call: I answer a JSONataTailCall, and the function that is being left makes it. So a function that calls itself this way does not nest.
"
Class {
	#name : 'JSONataTailCallNode',
	#superclass : 'JSONataNode',
	#instVars : [
		'call'
	],
	#category : 'JSONata-Nodes',
	#package : 'JSONata',
	#tag : 'Nodes'
}

{ #category : 'accessing' }
JSONataTailCallNode >> call: aNode [

	call := aNode
]

{ #category : 'accessing' }
JSONataTailCallNode >> typeName [

	^ 'lambda'
]

{ #category : 'evaluating' }
JSONataTailCallNode >> valueOn: anObject in: aFrame [

	aFrame evaluation leaveCall: (JSONataTailCall node: call input: anObject frame: aFrame).
	^ Undefined
]
