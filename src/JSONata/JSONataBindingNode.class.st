"
I am `$name := value`. I bind the variable in the block that I am in, and I answer its value.
"
Class {
	#name : 'JSONataBindingNode',
	#superclass : 'JSONataNode',
	#instVars : [
		'name',
		'expression'
	],
	#category : 'JSONata-Nodes',
	#package : 'JSONata',
	#tag : 'Nodes'
}

{ #category : 'accessing' }
JSONataBindingNode >> expression: aNode [

	expression := aNode
]

{ #category : 'accessing' }
JSONataBindingNode >> name [

	^ name
]

{ #category : 'accessing' }
JSONataBindingNode >> name: aString [

	name := aString
]

{ #category : 'accessing' }
JSONataBindingNode >> typeName [

	^ 'bind'
]

{ #category : 'evaluating' }
JSONataBindingNode >> valueOn: anObject in: aFrame [

	| value |
	value := expression evaluate: anObject in: aFrame.
	aFrame bind: name to: value.
	^ value
]
