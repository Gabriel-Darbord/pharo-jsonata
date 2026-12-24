"
I am the question mark in a partial application.
"
Class {
	#name : 'JSONataPlaceholderNode',
	#superclass : 'JSONataNode',
	#category : 'JSONata-Nodes',
	#package : 'JSONata',
	#tag : 'Nodes'
}

{ #category : 'testing' }
JSONataPlaceholderNode >> isPlaceholder [

	^ true
]

{ #category : 'accessing' }
JSONataPlaceholderNode >> typeName [

	^ 'operator'
]

{ #category : 'evaluating' }
JSONataPlaceholderNode >> valueOn: anObject in: aFrame [
	"The argument is still to come."

	^ Undefined
]
