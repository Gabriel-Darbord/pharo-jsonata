"
I am a function of the language as a Pharo program sees it: a registered block receives me as an argument, and an expression can answer me. I understand the messages of a block, `value:` and `valueWithArguments:`.

```smalltalk
| twice |
twice := JSONata evaluate: 'function($x) { $x * 2 }' on: nil.
twice value: 21	""42""
```
"
Class {
	#name : 'JSONataCallback',
	#superclass : 'JSONataFunction',
	#instVars : [
		'function',
		'frame'
	],
	#category : 'JSONata-Functions',
	#package : 'JSONata',
	#tag : 'Functions'
}

{ #category : 'instance creation' }
JSONataCallback class >> function: aFunction in: aFrame [

	^ self new setFunction: aFunction frame: aFrame
]

{ #category : 'accessing' }
JSONataCallback >> arity [

	^ function arity
]

{ #category : 'testing' }
JSONataCallback >> belongsTo: aFrame [
	"Answer whether the evaluation that made me is the one that calls me."

	^ aFrame evaluation == frame evaluation
]

{ #category : 'applying' }
JSONataCallback >> invoke: aCollection context: anObject in: aFrame [
	"An expression got me back from the program."

	(self belongsTo: aFrame) ifTrue: [ ^ function invoke: aCollection context: anObject in: aFrame ].
	^ self visit: aCollection context: anObject from: aFrame evaluation
]

{ #category : 'accessing' }
JSONataCallback >> numArgs [

	^ function parameterCount
]

{ #category : 'accessing' }
JSONataCallback >> parameterCount [

	^ function parameterCount
]

{ #category : 'applying' }
JSONataCallback >> run: aCollection context: anObject in: aFrame [

	(self belongsTo: aFrame) ifTrue: [ ^ function run: aCollection context: anObject in: aFrame ].
	^ self visit: aCollection context: anObject from: aFrame evaluation
]

{ #category : 'initialization' }
JSONataCallback >> setFunction: aFunction frame: aFrame [

	function := aFunction.
	frame := aFrame
]

{ #category : 'evaluating' }
JSONataCallback >> value [

	^ self valueWithArguments: #(  )
]

{ #category : 'evaluating' }
JSONataCallback >> value: anObject [

	^ self valueWithArguments: { anObject }
]

{ #category : 'evaluating' }
JSONataCallback >> value: anObject value: anotherObject [

	^ self valueWithArguments: {
			  anObject.
			  anotherObject }
]

{ #category : 'evaluating' }
JSONataCallback >> value: anObject value: anotherObject value: aThirdObject [

	^ self valueWithArguments: {
			  anObject.
			  anotherObject.
			  aThirdObject }
]

{ #category : 'evaluating' }
JSONataCallback >> valueWithArguments: aCollection [
	"While the evaluation that made me runs, its counts go on. After it, each call has the whole of its limits."

	^ self valueWithArguments: aCollection context: nil
]

{ #category : 'private' }
JSONataCallback >> valueWithArguments: aCollection context: anObject [

	| evaluation |
	evaluation := frame evaluation.
	^ evaluation run: [ evaluation guard: [ evaluation export: (function applyTo: aCollection context: anObject in: frame) ] ]
]

{ #category : 'private' }
JSONataCallback >> visit: aCollection context: anObject from: anEvaluation [
	"Another expression calls me. Each evaluation keeps its own calls and counts, so only plain values and callbacks go from one to the other."

	^ self
		  valueWithArguments: (aCollection collect: [ :argument | anEvaluation export: argument ])
		  context: (anEvaluation export: anObject)
]
