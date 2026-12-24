"
I am a function of the language as a Pharo program sees it: a registered block receives me as an argument, and an expression can answer me. I understand the messages of a block, `value:` and `valueWithArguments:`.

```smalltalk
| twice |
twice := JSONata evaluate: 'function($x) { $x * 2 }' on: nil.
twice value: 21	""42""
```

`evaluation` is the one that made me. When the program calls me and no evaluation runs in its process, I work in a new evaluation with the same limits and the same time, so several processes can call me at the same time. When an expression calls me, I am the function itself, and I work for its evaluation.
"
Class {
	#name : 'JSONataCallback',
	#superclass : 'JSONataFunction',
	#instVars : [
		'function',
		'evaluation'
	],
	#category : 'JSONata-Functions',
	#package : 'JSONata',
	#tag : 'Functions'
}

{ #category : 'instance creation' }
JSONataCallback class >> function: aFunction in: anEvaluation [

	^ self new setFunction: aFunction evaluation: anEvaluation
]

{ #category : 'accessing' }
JSONataCallback >> arity [

	^ function arity
]

{ #category : 'converting' }
JSONataCallback >> asCallbackIn: anEvaluation [
	"The program gets back what it gave."

	^ self
]

{ #category : 'applying' }
JSONataCallback >> checkCompleted: aCollection [

	^ function checkCompleted: aCollection
]

{ #category : 'applying' }
JSONataCallback >> invoke: aCollection context: anObject in: aFrame [
	"An expression got me from the program, and it may be another one than the one that made me."

	^ function invoke: aCollection context: anObject in: aFrame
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
JSONataCallback >> prepare: anObject in: anEvaluation [

	^ function prepare: anObject in: anEvaluation
]

{ #category : 'applying' }
JSONataCallback >> run: aCollection context: anObject in: aFrame [

	^ function run: aCollection context: anObject in: aFrame
]

{ #category : 'initialization' }
JSONataCallback >> setFunction: aFunction evaluation: anEvaluation [
	"The time of the evaluation is read now at the latest, so that all the later calls see the same."

	function := aFunction.
	evaluation := anEvaluation.
	evaluation timestamp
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
	"While an evaluation runs in this process, its counts go on. Otherwise the call is an evaluation of its own, with the whole of the limits."

	| own |
	JSONataCurrentEvaluation value ifNotNil: [ :running | ^ running goOn: [ self valueWithArguments: aCollection in: running ] ].
	own := evaluation renewed.
	^ own run: [ self valueWithArguments: aCollection in: own ]
]

{ #category : 'private' }
JSONataCallback >> valueWithArguments: aCollection in: anEvaluation [

	^ anEvaluation export:
		  (function applyInsideTo: aCollection context: nil in: (JSONataFrame in: evaluation frame evaluation: anEvaluation))
]
