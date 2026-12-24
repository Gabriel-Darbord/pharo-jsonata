"
I look whether a pattern matches here, without going past what it matches: `(?=...)`, `(?!...)`, `(?<=...)` or `(?<!...)`.
"
Class {
	#name : 'JSONataLookInstruction',
	#superclass : 'JSONataPatternInstruction',
	#instVars : [
		'body',
		'isNegated'
	],
	#category : 'JSONata-Patterns',
	#package : 'JSONata',
	#tag : 'Patterns'
}

{ #category : 'initialization' }
JSONataLookInstruction >> body: anInstruction isNegated: aBoolean [

	body := anInstruction.
	isNegated := aBoolean
]

{ #category : 'running' }
JSONataLookInstruction >> runIn: aMachine [

	^ (aMachine look: body isNegated: isNegated)
		  ifTrue: [ next ]
		  ifFalse: [ aMachine fail ]
]
