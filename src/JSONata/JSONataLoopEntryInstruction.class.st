"
I start a repetition: I set its counter to zero.
"
Class {
	#name : 'JSONataLoopEntryInstruction',
	#superclass : 'JSONataPatternInstruction',
	#instVars : [
		'register'
	],
	#category : 'JSONata-Patterns',
	#package : 'JSONata',
	#tag : 'Patterns'
}

{ #category : 'initialization' }
JSONataLoopEntryInstruction >> register: anInteger [

	register := anInteger
]

{ #category : 'running' }
JSONataLoopEntryInstruction >> runIn: aMachine [

	aMachine
		slot: register put: 0;
		slot: register + 1 put: nil.
	^ next
]
