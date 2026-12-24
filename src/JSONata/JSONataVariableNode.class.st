"
I am a variable, such as `$total`. With an empty name I am `$`, the current value.
"
Class {
	#name : 'JSONataVariableNode',
	#superclass : 'JSONataNode',
	#instVars : [
		'name'
	],
	#category : 'JSONata-Nodes',
	#package : 'JSONata',
	#tag : 'Nodes'
}

{ #category : 'accessing' }
JSONataVariableNode >> functionName [

	^ name asString
]

{ #category : 'testing' }
JSONataVariableNode >> isVariable [

	^ true
]

{ #category : 'accessing' }
JSONataVariableNode >> name [

	^ name
]

{ #category : 'accessing' }
JSONataVariableNode >> name: aString [

	name := aString
]

{ #category : 'accessing' }
JSONataVariableNode >> typeName [

	^ 'variable'
]

{ #category : 'evaluating' }
JSONataVariableNode >> valueOn: anObject in: aFrame [

	name isEmpty ifFalse: [ ^ aFrame lookup: name ].
	^ (anObject isJSONataSequence and: [ anObject isWrapper ])
		  ifTrue: [ anObject first ]
		  ifFalse: [ anObject ]
]
