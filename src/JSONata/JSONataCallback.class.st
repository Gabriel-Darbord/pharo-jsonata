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

{ #category : 'applying' }
JSONataCallback >> invoke: aCollection context: anObject in: aFrame [
	"An expression got me back from the program."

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
JSONataCallback >> run: aCollection context: anObject in: aFrame [

	^ function run: aCollection context: anObject in: aFrame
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
	"The limits of the evaluation that made me go on counting."

	| evaluation |
	evaluation := frame evaluation.
	^ evaluation run: [ evaluation guard: [ evaluation export: (function applyTo: aCollection context: nil in: frame) ] ]
]
