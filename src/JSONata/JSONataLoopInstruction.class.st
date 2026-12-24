"
I decide, before each round of a repetition such as `(ab)*`, whether to make it or to go on with what follows. The register counts the rounds, and the slot after it says where the last one started. A round that is not needed and that matches nothing fails, otherwise the repetition would not end.
"
Class {
	#name : 'JSONataLoopInstruction',
	#superclass : 'JSONataPatternInstruction',
	#instVars : [
		'round',
		'register',
		'minimum',
		'maximum',
		'isLazy'
	],
	#category : 'JSONata-Patterns',
	#package : 'JSONata',
	#tag : 'Patterns'
}

{ #category : 'initialization' }
JSONataLoopInstruction >> register: anInteger from: aMinimum to: aMaximum isLazy: aBoolean [

	register := anInteger.
	minimum := aMinimum.
	maximum := aMaximum.
	isLazy := aBoolean
]

{ #category : 'initialization' }
JSONataLoopInstruction >> round: anInstruction [

	round := anInstruction
]

{ #category : 'running' }
JSONataLoopInstruction >> runIn: aMachine [

	| count |
	count := aMachine slot: register.
	(count > minimum and: [ (aMachine slot: register + 1) = aMachine index ]) ifTrue: [ ^ aMachine fail ].
	count < minimum ifTrue: [ ^ round ].
	count >= maximum ifTrue: [ ^ next ].
	isLazy ifTrue: [
			aMachine remember: round.
			^ next ].
	aMachine remember: next.
	^ round
]
