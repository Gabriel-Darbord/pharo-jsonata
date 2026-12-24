"
I am a part of an expression that can be evaluated, as JSONataResolver makes it. Nothing changes me afterwards, so many evaluations can share me.

My subclasses say in `valueOn:in:` what they answer for an input and a frame of variables. I add what any expression can carry:

- `predicates`, the filters in square brackets of an expression outside a path, and `group`, the grouping in braces;
- `keepsArray`, true when `[]` follows: one selected value then stays an array.

When I am a step of a path, I also know:

- `stages`, my filters and my position bindings, in their order;
- `focus` and `index`, the variables that `@` and `#` bind, and `ancestor`, the slot that a `%` further on reads;
- `isTuple`, true when the path must carry variables from me on;
- `isConstructed`, true for an array constructor whose arrays the path must not open.

`position` is what the errors report as the reference does, `start` and `stop` are the characters of the source I cover. `wantedParents` serves the resolver only: the slots of the parent operators inside me that no step has answered yet.
"
Class {
	#name : 'JSONataNode',
	#superclass : 'JSONataPlace',
	#instVars : [
		'predicates',
		'stages',
		'group',
		'keepsArray',
		'focus',
		'index',
		'ancestor',
		'isTuple',
		'isConstructed',
		'wantedParents'
	],
	#category : 'JSONata-Nodes',
	#package : 'JSONata',
	#tag : 'Nodes'
}

{ #category : 'resolving' }
JSONataNode >> addFilter: aFilter [
	"I am filtered as a whole."

	predicates ifNil: [ predicates := OrderedCollection new ].
	predicates add: aFilter
]

{ #category : 'resolving' }
JSONataNode >> addStage: aStage [

	stages ifNil: [ stages := OrderedCollection new ].
	stages add: aStage
]

{ #category : 'accessing' }
JSONataNode >> ancestor [

	^ ancestor
]

{ #category : 'resolving' }
JSONataNode >> answerParent: aSlot [
	"I am a step that goes one level down, so my input can be the parent."

	aSlot goUp.
	aSlot isWaiting ifTrue: [ ^ self ].
	ancestor ifNotNil: [ aSlot label: ancestor label ].
	ancestor := aSlot.
	isTuple := true
]

{ #category : 'resolving' }
JSONataNode >> asStep [
	"Answer me as a step of a path. A string becomes a name."

	^ self
]

{ #category : 'resolving' }
JSONataNode >> asStepAfterAnother [
	"My predicates then apply to what I answer for each item."

	predicates ifNotNil: [
			stages := predicates.
			predicates := nil ]
]

{ #category : 'evaluating as a step' }
JSONataNode >> bareTuplesFor: aTupleStream orValues: aCollection in: aFrame [
	"Answer the tuples without my stages."

	| result evaluation |
	evaluation := aFrame evaluation.
	result := JSONataTupleStream new.
	(aTupleStream ifNil: [ aCollection collect: [ :each | JSONataTuple context: each ] ]) do: [ :tuple |
			| value |
			value := self evaluate: tuple context in: (JSONataFrame in: aFrame tuple: tuple).
			value == Undefined ifFalse: [
					self bind: value to: tuple in: result.
					evaluation check: result ] ].
	^ result
]

{ #category : 'initialization' }
JSONataNode >> beConstructed [

	isConstructed := true
]

{ #category : 'initialization' }
JSONataNode >> beKeepingArray [

	keepsArray := true
]

{ #category : 'initialization' }
JSONataNode >> beTuple [

	isTuple := true
]

{ #category : 'evaluating as a step' }
JSONataNode >> bind: anObject to: aTuple in: aTupleStream [

	| values |
	anObject isJSONataTupleStream ifTrue: [ ^ anObject do: [ :inner | aTupleStream add: (aTuple mergedWith: inner) ] ].
	values := (self opens: anObject)
		          ifTrue: [ anObject ]
		          ifFalse: [ { anObject } ].
	values doWithIndex: [ :value :number |
			| tuple |
			tuple := focus ifNil: [ aTuple withContext: value ] ifNotNil: [ aTuple with: focus bound: value ].
			index ifNotNil: [ tuple := tuple with: index bound: number - 1 ].
			ancestor ifNotNil: [ tuple := tuple with: ancestor label bound: aTuple context ].
			aTupleStream add: tuple ]
]

{ #category : 'evaluating' }
JSONataNode >> evaluate: anObject in: aFrame [
	"Answer my value for an input, or Undefined."

	| evaluation result |
	evaluation := aFrame evaluation.
	evaluation enter.
	result := self valueOn: anObject in: aFrame.
	predicates ifNotNil: [ result := self filter: result in: aFrame ].
	group ifNotNil: [ result := self group: result in: aFrame ].
	evaluation leave.
	^ keepsArray
		  ifTrue: [ result jsonataCollapsedKeepingArray ]
		  ifFalse: [ result jsonataCollapsed ]
]

{ #category : 'evaluating' }
JSONataNode >> evaluateStages: anObject in: aFrame [
	"I am a step of a path that carries no variables: my stages are filters. Apply them to what I answered for one item."

	^ self
		  throughStages: anObject
		  in: aFrame
		  with: [ :stage :result :number | stage filter: result in: aFrame chained: number < stages size ]
]

{ #category : 'evaluating' }
JSONataNode >> evaluateStagesOfTuples: aSequence in: aFrame [

	^ self throughStages: aSequence in: aFrame with: [ :stage :result :number |
		  stage apply: result in: aFrame chained: (number < stages size and: [ (stages at: number + 1) isFilter ]) ]
]

{ #category : 'private - evaluating' }
JSONataNode >> filter: anObject in: aFrame [

	| result last |
	result := anObject.
	last := predicates size.
	predicates doWithIndex: [ :filter :i | result := filter filter: result in: aFrame chained: i < last ].
	^ result
]

{ #category : 'accessing' }
JSONataNode >> focus [

	^ focus
]

{ #category : 'accessing' }
JSONataNode >> focus: aSymbol [

	focus := aSymbol
]

{ #category : 'accessing' }
JSONataNode >> functionName [
	"Answer what an error names when I am called as a function, or nil."

	^ nil
]

{ #category : 'accessing' }
JSONataNode >> group [

	^ group
]

{ #category : 'accessing' }
JSONataNode >> group: aGrouping [

	group := aGrouping
]

{ #category : 'private - evaluating' }
JSONataNode >> group: anObject in: aFrame [

	^ group group: anObject in: aFrame
]

{ #category : 'resolving' }
JSONataNode >> inTailPosition [
	"I am the last thing that a function does. Answer me, or what puts off the call that I make."

	^ (predicates isNil and: [ group isNil and: [ keepsArray not ] ])
		  ifTrue: [ self withTailCalls ]
		  ifFalse: [ self ]
]

{ #category : 'accessing' }
JSONataNode >> index [

	^ index
]

{ #category : 'accessing' }
JSONataNode >> index: aSymbol [

	index := aSymbol
]

{ #category : 'accessing' }
JSONataNode >> indexIfAny [
	"Answer the number that I am, whatever the input, or nil. A predicate then selects directly."

	^ nil
]

{ #category : 'initialization' }
JSONataNode >> initialize [

	super initialize.
	keepsArray := false.
	isTuple := false.
	isConstructed := false
]

{ #category : 'testing' }
JSONataNode >> isArrayConstructor [

	^ false
]

{ #category : 'testing' }
JSONataNode >> isCall [
	"Answer whether `~>` gives me its left side as the first argument."

	^ false
]

{ #category : 'accessing' }
JSONataNode >> isConstructed [

	^ isConstructed
]

{ #category : 'testing' }
JSONataNode >> isParent [

	^ false
]

{ #category : 'testing' }
JSONataNode >> isPath [

	^ false
]

{ #category : 'testing' }
JSONataNode >> isPlaceholder [

	^ false
]

{ #category : 'evaluating as a step' }
JSONataNode >> isPlainArray: anObject [

	^ anObject jsonataTypeSymbol == $a and: [ anObject isJSONataSequence not ]
]

{ #category : 'testing' }
JSONataNode >> isSort [

	^ false
]

{ #category : 'accessing' }
JSONataNode >> isTuple [

	^ isTuple
]

{ #category : 'testing' }
JSONataNode >> isVariable [

	^ false
]

{ #category : 'accessing' }
JSONataNode >> keepsArray [

	^ keepsArray
]

{ #category : 'resolving' }
JSONataNode >> lastStep [
	"Answer the part of me that brackets, `@` and `#` apply to."

	^ self
]

{ #category : 'accessing' }
JSONataNode >> name [
	"Answer my name if I have one, or nil."

	^ nil
]

{ #category : 'resolving' }
JSONataNode >> negated [
	"Only a number written in the expression can be negated before it is evaluated."

	^ nil
]

{ #category : 'evaluating as a step' }
JSONataNode >> opens: anObject [
	"Answer whether each item of the value gets its own tuple."

	^ anObject jsonataTypeSymbol == $a and: [ (anObject isJSONataValue and: [ anObject isConstructed and: [ stages isNil ] ]) not ]
]

{ #category : 'accessing' }
JSONataNode >> parentsToPass [
	"Answer the slots that the expression around me has to look for."

	^ wantedParents
]

{ #category : 'accessing' }
JSONataNode >> predicates [

	^ predicates
]

{ #category : 'accessing' }
JSONataNode >> predicates: aCollection [

	predicates := aCollection
]

{ #category : 'resolving' }
JSONataNode >> seekParent: aSlot [
	"Answer the slot if I can say what a value came from. Most expressions cannot."

	^ (self error: 'S0217')
		  token: self typeName;
		  signal
]

{ #category : 'accessing' }
JSONataNode >> stages [

	^ stages
]

{ #category : 'accessing' }
JSONataNode >> stages: aCollection [

	stages := aCollection
]

{ #category : 'testing' }
JSONataNode >> startsWithArray [
	"Answer whether an array constructor gives my value or its first step."

	^ isConstructed
]

{ #category : 'resolving' }
JSONataNode >> takeParentsOf: aNode [
	"What the expression inside me looks for, I look for."

	aNode parentsToPass ifNotNil: [ :slots | slots do: [ :slot | self wantParent: slot ] ]
]

{ #category : 'private - evaluating' }
JSONataNode >> textOf: anObject in: aFrame [
	"No value gives an empty string."

	anObject isString ifTrue: [ ^ anObject ].
	anObject == Undefined ifTrue: [ ^ '' ].
	^ JSONataStringWriter textOf: anObject indent: 0 in: aFrame evaluation
]

{ #category : 'private - evaluating' }
JSONataNode >> throughStages: anObject in: aFrame with: aBlock [

	| result trace |
	result := anObject.
	trace := aFrame evaluation trace.
	stages doWithIndex: [ :stage :number |
			result := trace
				          ifNil: [ aBlock value: stage value: result value: number ]
				          ifNotNil: [ trace stage: stage value: [ aBlock value: stage value: result value: number ] ] ].
	^ result
]

{ #category : 'evaluating as a step' }
JSONataNode >> tracedValueOn: anObject in: aFrame [
	"I am a step. A trace, when there is one, remembers what I answer."

	^ aFrame evaluation trace
		  ifNil: [ self evaluate: anObject in: aFrame ]
		  ifNotNil: [ :trace | trace stage: self value: [ self evaluate: anObject in: aFrame ] ]
]

{ #category : 'private - evaluating' }
JSONataNode >> truthOf: anObject [

	anObject == true ifTrue: [ ^ true ].
	anObject == false ifTrue: [ ^ false ].
	^ self locating: [ JSONataTruth of: anObject ]
]

{ #category : 'evaluating as a step' }
JSONataNode >> tuplesFor: aTupleStream orValues: aCollection in: aFrame [
	"Answer a tuple for each thing I give for each tuple. The first step that carries variables gets values."

	| result |
	result := aFrame evaluation trace
		          ifNil: [ self bareTuplesFor: aTupleStream orValues: aCollection in: aFrame ]
		          ifNotNil: [ :trace | trace stage: self value: [ self bareTuplesFor: aTupleStream orValues: aCollection in: aFrame ] ].
	^ stages ifNil: [ result ] ifNotNil: [ self evaluateStagesOfTuples: result in: aFrame ]
]

{ #category : 'accessing' }
JSONataNode >> typeName [
	"Answer the name of my kind of expression, for an error."

	^ self subclassResponsibility
]

{ #category : 'evaluating' }
JSONataNode >> valueOn: anObject in: aFrame [

	^ self subclassResponsibility
]

{ #category : 'evaluating as a step' }
JSONataNode >> valuesFor: aCollection in: aFrame isLast: aBoolean [
	"Answer what I give for each value, in one sequence: the arrays among it are opened. A single array that the last step finds stays the same object."

	| evaluation trace result only count |
	evaluation := aFrame evaluation.
	trace := evaluation trace.
	result := JSONataSequence new.
	count := 0.
	aCollection do: [ :each |
			| value |
			value := trace ifNil: [ self evaluate: each in: aFrame ] ifNotNil: [ self tracedValueOn: each in: aFrame ].
			stages ifNotNil: [ value := self evaluateStages: value in: aFrame ].
			value == Undefined ifFalse: [
					count := count + 1.
					only := value.
					(aBoolean and: [ aCollection size = 1 and: [ self isPlainArray: value ] ]) ifTrue: [ ^ value ].
					value jsonataAddTo: result.
					evaluation check: result ] ].
	^ (aBoolean and: [ count = 1 and: [ self isPlainArray: only ] ])
		  ifTrue: [ only ]
		  ifFalse: [ result ]
]

{ #category : 'resolving' }
JSONataNode >> wantParent: aSlot [

	wantedParents ifNil: [ wantedParents := OrderedCollection new ].
	wantedParents add: aSlot
]

{ #category : 'accessing' }
JSONataNode >> wantedParents [
	"Answer the slots of the parent operators inside me that no step has answered yet, or nil."

	^ wantedParents
]

{ #category : 'resolving' }
JSONataNode >> withTailCalls [

	^ self
]
