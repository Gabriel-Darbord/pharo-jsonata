"
I am a choice, `a|b`: first `next`, and `other` if it fails.
"
Class {
	#name : 'JSONataChoiceInstruction',
	#superclass : 'JSONataPatternInstruction',
	#instVars : [
		'other'
	],
	#category : 'JSONata-Patterns',
	#package : 'JSONata',
	#tag : 'Patterns'
}

{ #category : 'initialization' }
JSONataChoiceInstruction >> other: anInstruction [

	other := anInstruction
]

{ #category : 'running' }
JSONataChoiceInstruction >> runIn: aMachine [

	aMachine remember: other.
	^ next
]
