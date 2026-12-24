"
I am a part of a regular expression that was read, before it becomes instructions. An instruction knows the one that comes after it, so the instructions are made from the end: `before:isBackward:` answers my first instruction, when the one that follows me is known. Inside a lookbehind, `(?<=...)`, a pattern runs backward.
`units` is a JSONataUnitSet if I accept exactly one unit, or else nil. The repetition of such a part is simple and quick.
"
Class {
	#name : 'JSONataPatternPart',
	#superclass : 'Object',
	#instVars : [
		'units',
		'block'
	],
	#category : 'JSONata-Patterns',
	#package : 'JSONata',
	#tag : 'Patterns'
}

{ #category : 'converting' }
JSONataPatternPart >> before: anInstruction isBackward: aBoolean [

	units ifNil: [ ^ block value: anInstruction value: aBoolean ].
	^ JSONataUnitInstruction new
		  units: units isBackward: aBoolean;
		  next: anInstruction;
		  yourself
]

{ #category : 'initialization' }
JSONataPatternPart >> block: aBlock [
	"The block gets the instruction that follows, and whether the pattern runs backward."

	block := aBlock
]

{ #category : 'accessing' }
JSONataPatternPart >> units [

	^ units
]

{ #category : 'initialization' }
JSONataPatternPart >> units: aUnitSet [

	units := aUnitSet
]
