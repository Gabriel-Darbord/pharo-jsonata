"
I am a path: steps separated by dots. Each step is evaluated for each item that the step before me selected, and what it answers is flattened into one sequence.

A name alone is a path of one step.

My `group` is the grouping in braces that ends the path: it needs the variables that my steps bound. `keepsSingletonArray` is true when a step is followed by `[]`.

```smalltalk
JSONata evaluate: 'Order.Product' on: (STONJSON fromString: '{""Order"":[{""Product"":1},{""Product"":[2,3]}]}')	""#(1 2 3)""
```
"
Class {
	#name : 'JSONataPathNode',
	#superclass : 'JSONataNode',
	#instVars : [
		'steps',
		'keepsSingletonArray'
	],
	#category : 'JSONata-Nodes',
	#package : 'JSONata',
	#tag : 'Nodes'
}

{ #category : 'resolving' }
JSONataPathNode >> addStep: aNode [

	steps add: aNode
]

{ #category : 'initialization' }
JSONataPathNode >> beJoined [
	"A dot has just put steps together: look at them as steps of one path."

	steps := steps collect: [ :step | step asStep ].
	(steps anySatisfy: [ :step | step keepsArray ]) ifTrue: [ self beKeepingSingletonArray ].
	steps first isArrayConstructor ifTrue: [ steps first beConstructed ].
	steps last isArrayConstructor ifTrue: [ steps last beConstructed ].
	self resolveParents
]

{ #category : 'initialization' }
JSONataPathNode >> beKeepingSingletonArray [

	keepsSingletonArray := true
]

{ #category : 'private - evaluating' }
JSONataPathNode >> finish: anObject tuples: aTupleStream in: aFrame [

	| result |
	result := aTupleStream ifNil: [ anObject ] ifNotNil: [
			          isTuple
				          ifTrue: [ aTupleStream ]
				          ifFalse: [ aTupleStream contexts ] ].
	keepsSingletonArray ifTrue: [ result := result jsonataSingletonArray ].
	^ group ifNil: [ result ] ifNotNil: [
			  aFrame evaluation trace
				  ifNil: [ group group: (aTupleStream ifNil: [ result ]) in: aFrame ]
				  ifNotNil: [ :trace | trace stage: group value: [ group group: (aTupleStream ifNil: [ result ]) in: aFrame ] ] ]
]

{ #category : 'accessing' }
JSONataPathNode >> functionName [
	"Someone who writes `sum(a)` means `$sum(a)`."

	^ steps first name
]

{ #category : 'private - evaluating' }
JSONataPathNode >> group: anObject in: aFrame [
	"I did it already, with the variables of my steps."

	^ anObject
]

{ #category : 'initialization' }
JSONataPathNode >> initialize [

	super initialize.
	steps := OrderedCollection new.
	keepsSingletonArray := false
]

{ #category : 'private - evaluating' }
JSONataPathNode >> inputsFrom: anObject [
	"An array constructor with a predicate can answer one value as the first step. The reference then goes through the characters of a string, and finds nothing in anything else."

	| symbol |
	symbol := anObject jsonataTypeSymbol.
	symbol == $a ifTrue: [ ^ anObject ].
	symbol == $s ifFalse: [ ^ JSONataSequence new ].
	anObject ifEmpty: [ ^ anObject ].
	^ (JSONataStrings unitsOf: anObject) asArray collect: [ :character | character asString ]
]

{ #category : 'testing' }
JSONataPathNode >> isPath [

	^ true
]

{ #category : 'accessing' }
JSONataPathNode >> lastStep [

	^ steps last
]

{ #category : 'resolving' }
JSONataPathNode >> resolveParent: aSlot [
	"Steps in a row that bind their focus all have the same input: they count as one."

	| number step |
	number := steps size - 1.
	[ aSlot isWaiting ] whileTrue: [
			number < 1 ifTrue: [ ^ self wantParent: aSlot ].
			step := steps at: number.
			number := number - 1.
			[ number >= 1 and: [ step focus isNotNil and: [ (steps at: number) focus isNotNil ] ] ] whileTrue: [
					step := steps at: number.
					number := number - 1 ].
			step seekParent: aSlot ]
]

{ #category : 'resolving' }
JSONataPathNode >> resolveParents [
	"Find, among the steps before the last one, those that its parent operators stand for. What is left is looked for around me."

	steps last parentsToPass ifNotNil: [ :slots | slots do: [ :slot | self resolveParent: slot ] ]
]

{ #category : 'resolving' }
JSONataPathNode >> seekParent: aSlot [

	| number |
	isTuple := true.
	number := steps size.
	steps last seekParent: aSlot.
	[ aSlot isWaiting and: [ number > 1 ] ] whileTrue: [
			number := number - 1.
			(steps at: number) seekParent: aSlot ]
]

{ #category : 'testing' }
JSONataPathNode >> startsWithArray [

	^ isConstructed or: [ steps first isConstructed ]
]

{ #category : 'accessing' }
JSONataPathNode >> steps [

	^ steps
]

{ #category : 'accessing' }
JSONataPathNode >> typeName [

	^ 'path'
]

{ #category : 'evaluating' }
JSONataPathNode >> valueOn: anObject in: aFrame [

	^ aFrame evaluation trace
		  ifNil: [ self walk: anObject in: aFrame ]
		  ifNotNil: [ :trace | trace path: self value: [ self walk: anObject in: aFrame ] ]
]

{ #category : 'private - evaluating' }
JSONataPathNode >> walk: anObject in: aFrame [
	"From the first step that binds a variable on, the values travel in tuples with their variables."

	| values tuples |
	values := (anObject jsonataTypeSymbol == $a and: [ steps first isVariable not ])
		          ifTrue: [ anObject ]
		          ifFalse: [ JSONataSequence with: anObject ].
	steps doWithIndex: [ :step :number |
			| carriesVariables |
			carriesVariables := tuples isNotNil or: [ step isTuple ].
			(number = 1 and: [ step isConstructed ])
				ifTrue: [ values := step tracedValueOn: values in: aFrame ]
				ifFalse: [
						carriesVariables
							ifTrue: [ tuples := step tuplesFor: tuples orValues: values in: aFrame ]
							ifFalse: [ values := step valuesFor: values in: aFrame isLast: number = steps size ] ].
			carriesVariables ifFalse: [
					number = steps size ifFalse: [ values := self inputsFrom: values ].
					values isEmpty ifTrue: [ ^ self finish: values tuples: nil in: aFrame ] ] ].
	^ self finish: values tuples: tuples in: aFrame
]
