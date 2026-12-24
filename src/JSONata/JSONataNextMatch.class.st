"
I am the function `next` of a match: I look for the match after it, in the same string.

	(JSONata evaluate: '/a/(""banana"").next().start' on: nil) >>> 3
"
Class {
	#name : 'JSONataNextMatch',
	#superclass : 'JSONataFunction',
	#instVars : [
		'matcher',
		'subject',
		'index'
	],
	#category : 'JSONata-Functions',
	#package : 'JSONata',
	#tag : 'Functions'
}

{ #category : 'instance creation' }
JSONataNextMatch class >> matcher: aMatcher subject: aString index: anInteger [

	^ self new setMatcher: aMatcher subject: aString index: anInteger
]

{ #category : 'accessing' }
JSONataNextMatch >> parameterCount [

	^ 0
]

{ #category : 'applying' }
JSONataNextMatch >> run: aCollection context: anObject in: aFrame [

	^ matcher nextMatchIn: subject from: index in: aFrame evaluation
]

{ #category : 'initialization' }
JSONataNextMatch >> setMatcher: aMatcher subject: aString index: anInteger [

	matcher := aMatcher.
	subject := aString.
	index := anInteger
]
