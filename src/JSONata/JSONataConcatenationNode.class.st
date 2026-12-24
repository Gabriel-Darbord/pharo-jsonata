"
I am `&`: both sides as strings, one after the other. No value counts as an empty string.
"
Class {
	#name : 'JSONataConcatenationNode',
	#superclass : 'JSONataBinaryNode',
	#category : 'JSONata-Nodes',
	#package : 'JSONata',
	#tag : 'Nodes'
}

{ #category : 'accessing' }
JSONataConcatenationNode class >> operator [

	^ '&'
]

{ #category : 'evaluating' }
JSONataConcatenationNode >> combine: anObject with: anotherObject in: aFrame [

	^ self locating: [
			  | first |
			  first := self textOf: anObject in: aFrame.
			  aFrame evaluation checkString: (JSONataStrings join: first with: (self textOf: anotherObject in: aFrame)) ]
]
