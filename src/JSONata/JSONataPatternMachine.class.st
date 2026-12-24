"
I run the instructions of a regular expression on a string, as the engines with backtracking do: at a choice, I take the first way and I remember the other one. When an instruction fails, I go back to the last thing I remember.

`slots` holds the offsets where each group starts and ends, the whole match being group 0, then the counters of the loops. `stack` holds what I remember, three objects each time:
- an instruction, the offset where to continue, and the last offset where it may be tried next;
- or nil, a slot, and the value to put back in it.

I hold no context of the image for a choice, so a long string cannot overflow anything. My steps count as steps of the evaluation, and the size of my memory is bounded by the limit of the length (P1004).
"
Class {
	#name : 'JSONataPatternMachine',
	#superclass : 'Object',
	#instVars : [
		'units',
		'evaluation',
		'index',
		'slots',
		'stack',
		'top',
		'base',
		'hasFailed',
		'steps'
	],
	#category : 'JSONata-Patterns',
	#package : 'JSONata',
	#tag : 'Patterns'
}

{ #category : 'instance creation' }
JSONataPatternMachine class >> units: aString slotCount: anInteger evaluation: anEvaluation [

	^ self new setUnits: aString slotCount: anInteger evaluation: anEvaluation
]

{ #category : 'accepting' }
JSONataPatternMachine >> accept: aUnitSet isBackward: aBoolean [
	"Go past one unit if the set has it."

	| unit |
	unit := (aBoolean
		         ifTrue: [ self unitBefore ]
		         ifFalse: [ self unitAfter ]) ifNil: [ ^ false ].
	(aUnitSet includes: unit) ifFalse: [ ^ false ].
	index := index + (aBoolean
		          ifTrue: [ -1 ]
		          ifFalse: [ 1 ]).
	^ true
]

{ #category : 'accepting' }
JSONataPatternMachine >> acceptText: aStart to: aStop isBackward: aBoolean ignoringCase: ignoresCase [
	"Go past a text that is equal to the one between two offsets."

	| size start |
	size := aStop - aStart.
	start := aBoolean
		         ifTrue: [ index - size ]
		         ifFalse: [ index ].
	(start < 0 or: [ start + size > units size ]) ifTrue: [ ^ false ].
	self spend: size.
	1 to: size do: [ :offset |
			| left right |
			left := units at: aStart + offset.
			right := units at: start + offset.
			(left == right or: [ ignoresCase and: [ (JSONataCase foldedUnit: left) == (JSONataCase foldedUnit: right) ] ]) ifFalse: [
				^ false ] ].
	index := aBoolean
		         ifTrue: [ start ]
		         ifFalse: [ start + size ].
	^ true
]

{ #category : 'accepting' }
JSONataPatternMachine >> countOf: aUnitSet upTo: maximum isBackward: aBoolean [
	"Answer how many of the next units the set has."

	| place limit |
	place := index.
	aBoolean
		ifTrue: [
				limit := index - maximum max: 0.
				[ place > limit and: [ aUnitSet includes: (units at: place) ] ] whileTrue: [ place := place - 1 ] ]
		ifFalse: [
				limit := index + maximum min: units size.
				[ place < limit and: [ aUnitSet includes: (units at: place + 1) ] ] whileTrue: [ place := place + 1 ] ].
	self spend: (place - index) abs.
	^ (place - index) abs
]

{ #category : 'running' }
JSONataPatternMachine >> fail [
	"Go back to the last thing that can be tried another way. Answer its instruction, or nil if there is none left."

	[ top = base ] whileFalse: [
			| instruction place last |
			instruction := stack at: top - 2.
			place := stack at: top - 1.
			last := stack at: top.
			top := top - 3.
			instruction ifNil: [ slots at: place put: last ] ifNotNil: [
					index := place.
					place = last ifFalse: [ self remember: instruction from: place + (last - place) sign to: last ].
					^ instruction ] ].
	hasFailed := true.
	^ nil
]

{ #category : 'remembering' }
JSONataPatternMachine >> growStack [

	top > (3 * evaluation maximumLength) ifTrue: [
			^ (JSONataError code: 'P1004')
				  value: evaluation maximumLength;
				  signal ].
	stack := stack , (Array new: stack size)
]

{ #category : 'accessing' }
JSONataPatternMachine >> index [
	"Answer how many units are before this place."

	^ index
]

{ #category : 'accessing' }
JSONataPatternMachine >> index: anInteger [

	index := anInteger
]

{ #category : 'running' }
JSONataPatternMachine >> look: anInstruction isNegated: aBoolean [
	"Run a pattern on its own and come back here. Answer whether it does what is wanted. The groups that it matched are kept, but no other way to match it is tried later."

	| savedIndex savedBase before after hasMatched |
	savedIndex := index.
	savedBase := base.
	before := slots copy.
	base := top.
	hasMatched := self run: anInstruction.
	hasFailed := false.
	top := base.
	base := savedBase.
	index := savedIndex.
	after := slots.
	slots := before.
	hasMatched = aBoolean ifTrue: [ ^ false ].
	aBoolean ifFalse: [ after doWithIndex: [ :value :slot | value = (slots at: slot) ifFalse: [ self slot: slot put: value ] ] ].
	^ true
]

{ #category : 'remembering' }
JSONataPatternMachine >> remember: anInstruction [
	"Continue there, at this place, if what comes now fails."

	self remember: anInstruction from: index to: index
]

{ #category : 'remembering' }
JSONataPatternMachine >> remember: anInstruction from: aStart to: aStop [
	"Continue there if what comes now fails, first at one offset and at last at the other."

	top + 3 > stack size ifTrue: [ self growStack ].
	stack
		at: top + 1 put: anInstruction;
		at: top + 2 put: aStart;
		at: top + 3 put: aStop.
	top := top + 3
]

{ #category : 'limits' }
JSONataPatternMachine >> reportSteps [

	evaluation spend: steps.
	steps := 0
]

{ #category : 'running' }
JSONataPatternMachine >> run: anInstruction [
	"Answer whether the pattern that starts there matches."

	| instruction |
	hasFailed := false.
	instruction := anInstruction.
	[ instruction isNil ] whileFalse: [
			self spend: 1.
			instruction := instruction runIn: self ].
	^ hasFailed not
]

{ #category : 'running' }
JSONataPatternMachine >> search: anInstruction from: anInteger [
	"Try each place from the offset on. Answer the slots, or nil. When a place fails, all the slots have their first value again."

	anInteger to: units size do: [ :start |
			index := start.
			(self run: anInstruction) ifTrue: [
					self reportSteps.
					slots
						at: 1 put: start;
						at: 2 put: index.
					^ slots ] ].
	self reportSteps.
	^ nil
]

{ #category : 'initialization' }
JSONataPatternMachine >> setUnits: aString slotCount: anInteger evaluation: anEvaluation [

	units := aString.
	slots := Array new: anInteger.
	evaluation := anEvaluation.
	stack := Array new: 60.
	top := 0.
	base := 0.
	steps := 0
]

{ #category : 'remembering' }
JSONataPatternMachine >> slot: anInteger [

	^ slots at: anInteger
]

{ #category : 'remembering' }
JSONataPatternMachine >> slot: anInteger put: anObject [
	"If what comes now fails, the slot gets its value back."

	self remember: nil from: anInteger to: (slots at: anInteger).
	slots at: anInteger put: anObject
]

{ #category : 'limits' }
JSONataPatternMachine >> spend: anInteger [

	steps := steps + anInteger.
	steps > 1000 ifTrue: [ self reportSteps ]
]

{ #category : 'accessing' }
JSONataPatternMachine >> unitAfter [
	"Answer the unit that follows this place, or nil at the end."

	^ index < units size ifTrue: [ units at: index + 1 ]
]

{ #category : 'accessing' }
JSONataPatternMachine >> unitBefore [

	^ index > 0 ifTrue: [ units at: index ]
]
