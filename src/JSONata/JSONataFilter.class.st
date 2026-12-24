"
I am a predicate in square brackets. I keep the item at an index when my expression answers a number, the items at several indexes when it answers an array of numbers, and otherwise the items for which it is true. A negative index counts from the end.

In a path, I filter what one step answers for one item: `Order.Line[0]` is the first line of each order, and `(Order.Line)[0]` the first line of all.
"
Class {
	#name : 'JSONataFilter',
	#superclass : 'JSONataPlace',
	#instVars : [
		'expression'
	],
	#category : 'JSONata-Nodes',
	#package : 'JSONata',
	#tag : 'Nodes'
}

{ #category : 'evaluating' }
JSONataFilter >> apply: aTupleStream in: aFrame chained: aBoolean [

	^ self filter: aTupleStream in: aFrame chained: aBoolean
]

{ #category : 'private - evaluating' }
JSONataFilter >> areIndexes: anObject [

	^ anObject jsonataTypeSymbol == $a and: [ anObject allSatisfy: [ :each | self isNumeric: each ] ]
]

{ #category : 'accessing' }
JSONataFilter >> expression [

	^ expression
]

{ #category : 'accessing' }
JSONataFilter >> expression: aNode [

	expression := aNode
]

{ #category : 'evaluating' }
JSONataFilter >> filter: anObject in: aFrame chained: aBoolean [
	"Answer the items that I keep. `aBoolean` tells whether another predicate follows."

	| items result hasOneIndex |
	items := anObject jsonataTypeSymbol == $a
		         ifTrue: [ anObject ]
		         ifFalse: [ { anObject } ].
	result := anObject isJSONataTupleStream
		          ifTrue: [ JSONataTupleStream new ]
		          ifFalse: [ JSONataSequence new ].
	expression indexIfAny ifNotNil: [ :number | ^ self itemAt: number of: items into: result ].
	hasOneIndex := self select: items into: result in: aFrame.
	^ (aBoolean and: [ hasOneIndex ])
		  ifTrue: [ self onlyArrayOf: result ]
		  ifFalse: [ result ]
]

{ #category : 'testing' }
JSONataFilter >> isFilter [

	^ true
]

{ #category : 'private - evaluating' }
JSONataFilter >> isNumeric: anObject [

	anObject isNumber ifFalse: [ ^ false ].
	anObject isFloat ifFalse: [ ^ true ].
	^ self locating: [ JSONataNumbers isNumeric: anObject ]
]

{ #category : 'private - evaluating' }
JSONataFilter >> itemAt: aNumber of: aCollection into: aSequence [

	| item |
	item := aCollection at: (self positionOf: aNumber in: aCollection) ifAbsent: [ ^ aSequence ].
	item == Undefined ifTrue: [ ^ aSequence ].
	(aSequence isJSONataTupleStream not and: [ item jsonataTypeSymbol == $a ]) ifTrue: [ ^ item ].
	aSequence add: item.
	^ aSequence
]

{ #category : 'private - evaluating' }
JSONataFilter >> onlyArrayOf: aSequence [
	"An expression that gives one same index for every item selects as a literal index does: the next predicate applies to the array it found, not to a sequence that holds it."

	^ (aSequence isJSONataTupleStream not and: [ aSequence size = 1 and: [ aSequence first jsonataTypeSymbol == $a ] ])
		  ifTrue: [ aSequence first ]
		  ifFalse: [ aSequence ]
]

{ #category : 'private - evaluating' }
JSONataFilter >> positionOf: aNumber in: aCollection [
	"Answer where the item is, counted from 1. The indexes of the language count from 0, and a negative one counts from the end."

	| index |
	index := aNumber floor.
	^ index < 0
		  ifTrue: [ aCollection size + index + 1 ]
		  ifFalse: [ index + 1 ]
]

{ #category : 'private - evaluating' }
JSONataFilter >> select: anItem at: anIndex of: aCollection when: aValue into: aSequence [
	"The value is not a number. Each index of an array of numbers selects its item, as often as it is there."

	(self areIndexes: aValue) ifTrue: [
		^ aValue do: [ :index | (self positionOf: index in: aCollection) = anIndex ifTrue: [ aSequence add: anItem ] ] ].
	(self locating: [ JSONataTruth of: aValue ]) ifTrue: [ aSequence add: anItem ]
]

{ #category : 'private - evaluating' }
JSONataFilter >> select: aCollection into: aSequence in: aFrame [
	"Evaluate my expression for each item. Answer whether it gave the same index for all of them."

	| isStream index hasOneIndex |
	isStream := aSequence isJSONataTupleStream.
	hasOneIndex := true.
	aCollection doWithIndex: [ :item :number |
			| value |
			value := isStream
				         ifTrue: [ expression evaluate: item context in: (JSONataFrame in: aFrame tuple: item) ]
				         ifFalse: [ expression evaluate: item in: aFrame ].
			(self isNumeric: value)
				ifTrue: [
						| selected |
						selected := self positionOf: value in: aCollection.
						(number > 1 and: [ selected ~= index ]) ifTrue: [ hasOneIndex := false ].
						index := selected.
						selected = number ifTrue: [ aSequence add: item ] ]
				ifFalse: [
						hasOneIndex := false.
						self
							select: item
							at: number
							of: aCollection
							when: value
							into: aSequence ] ].
	aFrame evaluation check: aSequence.
	^ hasOneIndex
]
