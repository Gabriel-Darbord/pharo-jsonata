"
I accept one unit of a set, and I go past it.
"
Class {
	#name : 'JSONataUnitInstruction',
	#superclass : 'JSONataPatternInstruction',
	#instVars : [
		'units',
		'isBackward'
	],
	#category : 'JSONata-Patterns',
	#package : 'JSONata',
	#tag : 'Patterns'
}

{ #category : 'running' }
JSONataUnitInstruction >> runIn: aMachine [

	^ (aMachine accept: units isBackward: isBackward)
		  ifTrue: [ next ]
		  ifFalse: [ aMachine fail ]
]

{ #category : 'initialization' }
JSONataUnitInstruction >> units: aUnitSet isBackward: aBoolean [

	units := aUnitSet.
	isBackward := aBoolean
]
