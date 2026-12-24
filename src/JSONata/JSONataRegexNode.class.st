"
I am a regular expression. My value is a function that looks for the first match in a string: a JSONataMatcher.
"
Class {
	#name : 'JSONataRegexNode',
	#superclass : 'JSONataNode',
	#instVars : [
		'regex'
	],
	#category : 'JSONata-Nodes',
	#package : 'JSONata',
	#tag : 'Nodes'
}

{ #category : 'accessing' }
JSONataRegexNode >> regex: aRegex [

	regex := aRegex
]

{ #category : 'accessing' }
JSONataRegexNode >> typeName [

	^ 'regex'
]

{ #category : 'evaluating' }
JSONataRegexNode >> valueOn: anObject in: aFrame [

	^ JSONataMatcher regex: regex
]
