"
I remember where a group starts or ends.
"
Class {
	#name : 'JSONataMarkInstruction',
	#superclass : 'JSONataPatternInstruction',
	#instVars : [
		'slot'
	],
	#category : 'JSONata-Patterns',
	#package : 'JSONata',
	#tag : 'Patterns'
}

{ #category : 'running' }
JSONataMarkInstruction >> runIn: aMachine [

	aMachine slot: slot put: aMachine index.
	^ next
]

{ #category : 'initialization' }
JSONataMarkInstruction >> slot: anInteger [

	slot := anInteger
]
