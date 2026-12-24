"
I start one round of a repetition. The groups inside it forget what they matched in the round before.
"
Class {
	#name : 'JSONataLoopRoundInstruction',
	#superclass : 'JSONataPatternInstruction',
	#instVars : [
		'register',
		'firstGroup',
		'lastGroup'
	],
	#category : 'JSONata-Patterns',
	#package : 'JSONata',
	#tag : 'Patterns'
}

{ #category : 'initialization' }
JSONataLoopRoundInstruction >> register: anInteger groupsFrom: aStart to: aStop [

	register := anInteger.
	firstGroup := aStart.
	lastGroup := aStop
]

{ #category : 'running' }
JSONataLoopRoundInstruction >> runIn: aMachine [

	aMachine
		slot: register put: (aMachine slot: register) + 1;
		slot: register + 1 put: aMachine index.
	2 * firstGroup + 1 to: 2 * lastGroup + 2 do: [ :slot | aMachine slot: slot put: nil ].
	^ next
]
