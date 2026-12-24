"
I am an object constructor, `{""name"": value}`. `members` is a JSONataGrouping: an array as input is grouped too.
"
Class {
	#name : 'JSONataObjectNode',
	#superclass : 'JSONataNode',
	#instVars : [
		'members'
	],
	#category : 'JSONata-Nodes',
	#package : 'JSONata',
	#tag : 'Nodes'
}

{ #category : 'accessing' }
JSONataObjectNode >> members: aGrouping [

	members := aGrouping
]

{ #category : 'accessing' }
JSONataObjectNode >> typeName [

	^ 'unary'
]

{ #category : 'evaluating' }
JSONataObjectNode >> valueOn: anObject in: aFrame [

	^ members group: anObject in: aFrame
]
