"
I accept as many units of a set as there are, as `\d+` does. If what follows fails, one less is tried, and so on.
"
Class {
	#name : 'JSONataUnitRunInstruction',
	#superclass : 'JSONataPatternInstruction',
	#instVars : [
		'units',
		'minimum',
		'maximum',
		'isBackward'
	],
	#category : 'JSONata-Patterns',
	#package : 'JSONata',
	#tag : 'Patterns'
}

{ #category : 'running' }
JSONataUnitRunInstruction >> runIn: aMachine [
	"The machine tries the shorter runs later, from the longest one to the shortest."

	| start count step |
	start := aMachine index.
	count := aMachine countOf: units upTo: maximum isBackward: isBackward.
	count < minimum ifTrue: [ ^ aMachine fail ].
	step := isBackward
		        ifTrue: [ -1 ]
		        ifFalse: [ 1 ].
	aMachine index: count * step + start.
	count > minimum ifTrue: [ aMachine remember: next from: count - 1 * step + start to: minimum * step + start ].
	^ next
]

{ #category : 'initialization' }
JSONataUnitRunInstruction >> units: aUnitSet from: anInteger to: anotherInteger isBackward: aBoolean [

	units := aUnitSet.
	minimum := anInteger.
	maximum := anotherInteger.
	isBackward := aBoolean
]
