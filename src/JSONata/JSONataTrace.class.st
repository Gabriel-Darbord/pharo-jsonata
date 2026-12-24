"
I am one evaluation of an expression that remembers what each stage of each path selected. A stage is a step, a predicate, a sort or a grouping. The values were noted while the evaluation ran, so looking at me evaluates nothing again and calls no function again.

```smalltalk
| trace |
trace := (JSONata compile: 'orders.lines[0].price') trace: (STONJSON fromString: '{""orders"": [
	{""lines"": [{""price"": 10}, {""price"": 5}]},
	{""lines"": [{""price"": 7}]}]}').
trace result.	""#(10 7)""
trace stages collect: [ :stage | stage label -> stage count ]	""an OrderedCollection('orders'->2 'lines'->3 'lines[0]'->2 'price'->2)""
```

When the evaluation fails, `error` holds the JSONataError, and I still have what was selected before it.

I keep the first items only: `room` is how many I can still take. A stage always knows how many items it had.
"
Class {
	#name : 'JSONataTrace',
	#superclass : 'Object',
	#instVars : [
		'source',
		'error',
		'paths',
		'running',
		'room',
		'result'
	],
	#category : 'JSONata-Trace',
	#package : 'JSONata',
	#tag : 'Trace'
}

{ #category : 'accessing' }
JSONataTrace >> error [

	^ error
]

{ #category : 'converting' }
JSONataTrace >> export: anObject [
	"Answer what a stage selected as plain Pharo objects."

	| evaluation |
	anObject == JSONata undefined ifTrue: [ ^ anObject ].
	evaluation := JSONataEvaluation new
		              bindings: IdentityDictionary new;
		              limits: JSONataLimits new;
		              yourself.
	^ evaluation export: anObject
]

{ #category : 'testing' }
JSONataTrace >> hasFailed [

	^ error isNotNil
]

{ #category : 'initialization' }
JSONataTrace >> initialize [

	super initialize.
	paths := OrderedCollection new.
	running := OrderedCollection new.
	room := 10000
]

{ #category : 'testing' }
JSONataTrace >> isComplete [
	"Answer false when I had no more room."

	^ room > 0
]

{ #category : 'recording' }
JSONataTrace >> path: aPathNode value: aBlock [
	"The block evaluates the path. Answer its value."

	| path |
	path := JSONataTracedPath node: aPathNode in: self.
	room > 0 ifTrue: [
			room := room - 1.
			(running ifEmpty: [ self ] ifNotEmpty: [ running last currentStage ]) paths add: path ].
	running addLast: path.
	^ [ path end: aBlock value ] ensure: [ running removeLast ]
]

{ #category : 'accessing' }
JSONataTrace >> paths [
	"Answer the paths that no other path contains, in the order of their evaluation."

	^ paths
]

{ #category : 'printing' }
JSONataTrace >> printOn: aStream [

	super printOn: aStream.
	source ifNotNil: [ aStream << '(' << source << ')' ]
]

{ #category : 'accessing' }
JSONataTrace >> result [
	"Answer the value of the expression, or `JSONata undefined` when it failed."

	^ result
]

{ #category : 'accessing' }
JSONataTrace >> room [

	^ room
]

{ #category : 'initialization' }
JSONataTrace >> room: anInteger [
	"How many items and paths to keep."

	room := anInteger
]

{ #category : 'evaluating' }
JSONataTrace >> run: anEvaluation node: aNode on: anObject [

	source := aNode source.
	result := JSONata undefined.
	anEvaluation trace: self.
	[ result := anEvaluation evaluate: aNode on: anObject ]
		on: JSONataError
		do: [ :signalled | error := signalled ].
	anEvaluation trace: nil
]

{ #category : 'accessing' }
JSONataTrace >> source [

	^ source
]

{ #category : 'recording' }
JSONataTrace >> stage: aPlace value: aBlock [
	"The block evaluates what stands at the place. Answer its value."

	| stage result |
	stage := running last stageAt: aPlace.
	result := aBlock value.
	stage add: result.
	^ result
]

{ #category : 'accessing' }
JSONataTrace >> stages [
	"Answer all the stages of all the paths. The stages of an inner path come after the stage that evaluated it."

	^ paths flatCollect: [ :path | path allStages ] as: OrderedCollection
]

{ #category : 'recording' }
JSONataTrace >> take: anInteger [
	"Answer how many of so many items I can still keep."

	| taken |
	taken := anInteger min: room.
	room := room - taken.
	^ taken
]

{ #category : 'converting' }
JSONataTrace >> variablesOf: aTuple [
	"The parent operator binds names too, which nobody wrote: they start with an exclamation mark."

	| variables |
	variables := OrderedDictionary new.
	aTuple names
		with: aTuple values
		do: [ :name :each | name first = $! ifFalse: [ variables at: name asString put: (self export: each) ] ].
	^ variables
]
