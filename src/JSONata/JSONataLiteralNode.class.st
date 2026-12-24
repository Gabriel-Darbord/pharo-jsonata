"
I am a string, a number, true, false or null written in the expression. As a step of a path, a string is a name.
"
Class {
	#name : 'JSONataLiteralNode',
	#superclass : 'JSONataNode',
	#instVars : [
		'value'
	],
	#category : 'JSONata-Nodes',
	#package : 'JSONata',
	#tag : 'Nodes'
}

{ #category : 'resolving' }
JSONataLiteralNode >> asStep [

	value isString ifFalse: [
			^ (self error: 'S0213')
				  value: value;
				  signal ].
	^ JSONataNameNode new
		  copySameFrom: self;
		  name: value;
		  yourself
]

{ #category : 'evaluating' }
JSONataLiteralNode >> indexIfAny [

	^ value isNumber ifTrue: [ value ]
]

{ #category : 'resolving' }
JSONataLiteralNode >> negated [

	value isNumber
		ifTrue: [ value := JSONataNumbers negate: value ]
		ifFalse: [ ^ nil ]
]

{ #category : 'accessing' }
JSONataLiteralNode >> typeName [

	value isString ifTrue: [ ^ 'string' ].
	^ value isNumber
		  ifTrue: [ 'number' ]
		  ifFalse: [ 'value' ]
]

{ #category : 'evaluating' }
JSONataLiteralNode >> value [

	^ value
]

{ #category : 'accessing' }
JSONataLiteralNode >> value: anObject [

	value := anObject
]

{ #category : 'evaluating' }
JSONataLiteralNode >> valueOn: anObject in: aFrame [

	^ value
]
