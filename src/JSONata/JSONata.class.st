"
I am an expression of JSONata, ready to be evaluated. I query a JSON value, and I build another one from it.

```smalltalk
| orders expression |
orders := STONJSON fromString: '[
	{""customer"": ""Ada"", ""lines"": [{""price"": 10, ""quantity"": 2}, {""price"": 5, ""quantity"": 1}]},
	{""customer"": ""Bob"", ""lines"": [{""price"": 7, ""quantity"": 3}]},
	{""customer"": ""Ada"", ""lines"": [{""price"": 1, ""quantity"": 4}]}]'.
expression := JSONata compile: '${customer: $sum(lines.(price * quantity))}'.
expression evaluate: orders	""an OrderedDictionary('Ada'->29 'Bob'->21)""
```

I am read once and I can be evaluated many times. An evaluation changes neither me nor the value it is given.

The JSON values are those of STONJSON and NeoJSON: a dictionary for an object, an array for an array, a string, a number, true, false, and nil for null. When an expression selects nothing, I answer `JSONata undefined`, which is not null.

A program gives me variables and functions:

```smalltalk
(JSONata compile: '$shout(name) & $mark')
	define: 'shout' as: [ :name | name asUppercase ];
	evaluate: { 'name' -> 'ada' } asDictionary with: { 'mark' -> '!' } asDictionary	""'ADA!'""
```

An error is a JSONataError. JSONataLimits says how much an evaluation may use.
"
Class {
	#name : 'JSONata',
	#superclass : 'Object',
	#instVars : [
		'source',
		'node',
		'bindings',
		'limits',
		'timestamp',
		'random'
	],
	#category : 'JSONata-Core',
	#package : 'JSONata',
	#tag : 'Core'
}

{ #category : 'instance creation' }
JSONata class >> compile: aString [
	"Answer the expression, or signal a JSONataError that tells where it is wrong."

	^ self new setSource: aString
]

{ #category : 'evaluating' }
JSONata class >> evaluate: aString on: anObject [

	^ (self compile: aString) evaluate: anObject
]

{ #category : 'evaluating' }
JSONata class >> evaluate: aString on: anObject with: aDictionary [
	"The dictionary gives the variables, without the dollar."

	^ (self compile: aString) evaluate: anObject with: aDictionary
]

{ #category : 'accessing' }
JSONata class >> undefined [
	"Answer what an expression gives when it selects nothing."

	^ JSONataUndefined soleInstance
]

{ #category : 'defining' }
JSONata >> bind: aName to: anObject [
	"Give a variable to all my evaluations. The name has no dollar."

	bindings at: aName asSymbol put: anObject
]

{ #category : 'defining' }
JSONata >> define: aName as: aBlock [
	"Let the expression call the block as a function. It gets plain values, and `JSONata undefined` for what is missing."

	self define: aName as: aBlock signature: nil
]

{ #category : 'defining' }
JSONata >> define: aName as: aBlock signature: aString [
	"The signature, such as `<s-n?:s>`, makes the evaluation check the arguments. JSONataSignature explains it."

	self bind: aName to: (JSONataBlockFunction on: aBlock signature: aString)
]

{ #category : 'evaluating' }
JSONata >> evaluate: anObject [
	"Answer the value of the expression for this input, or `JSONata undefined`."

	^ self newEvaluation evaluate: node on: anObject
]

{ #category : 'evaluating' }
JSONata >> evaluate: anObject with: aDictionary [
	"These variables are for this evaluation only."

	^ (self newEvaluationWith: aDictionary) evaluate: node on: anObject
]

{ #category : 'initialization' }
JSONata >> initialize [

	super initialize.
	bindings := Dictionary new.
	limits := JSONataLimits new
]

{ #category : 'accessing' }
JSONata >> limits [

	^ limits
]

{ #category : 'accessing' }
JSONata >> limits: someLimits [

	limits := someLimits
]

{ #category : 'private' }
JSONata >> newEvaluation [

	^ self newEvaluationWith: #(  )
]

{ #category : 'private' }
JSONata >> newEvaluationWith: aDictionary [

	| all |
	all := IdentityDictionary new.
	bindings keysAndValuesDo: [ :name :value | all at: name put: value ].
	aDictionary ifNotEmpty: [ aDictionary keysAndValuesDo: [ :name :value | all at: name asSymbol put: value ] ].
	^ JSONataEvaluation new
		  bindings: all;
		  limits: limits;
		  timestamp: timestamp;
		  random: random;
		  yourself
]

{ #category : 'printing' }
JSONata >> printOn: aStream [

	super printOn: aStream.
	aStream << '(' << source << ')'
]

{ #category : 'accessing' }
JSONata >> random: aRandom [
	"Fix where `$random()` and `$shuffle()` take their numbers."

	random := aRandom
]

{ #category : 'initialization' }
JSONata >> setSource: aString [

	source := aString.
	node := JSONataResolver nodeOf: aString
]

{ #category : 'accessing' }
JSONata >> source [

	^ source
]

{ #category : 'accessing' }
JSONata >> timestamp: aDateAndTime [
	"Fix the time that `$now()` and `$millis()` see. Without it, each evaluation takes the time of its first use."

	timestamp := (aDateAndTime - DateAndTime unixEpoch) asMilliSeconds
]

{ #category : 'tracing' }
JSONata >> trace: anObject [
	"Evaluate the expression once, and answer a JSONataTrace: the value, and what each stage of each path selected on the way."

	^ self trace: anObject with: #(  )
]

{ #category : 'tracing' }
JSONata >> trace: anObject with: aDictionary [

	^ JSONataTrace new
		  run: (self newEvaluationWith: aDictionary) node: node on: anObject;
		  yourself
]
