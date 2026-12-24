"
I am one evaluation of an expression. I count what the limits bound, I remember the calls that are running, so that an error can tell where it comes from, and I hold what must stay the same from the beginning to the end: the time.

`frame` holds the variables that any part of the expression can see. `pendingCall` is a call in tail position that is still to be made.

I belong to the process that runs me. A function never keeps me to work with: it works for the evaluation that calls it, which it gets with the frame of the caller. JSONataCurrentEvaluation tells the functions that the program calls whether I run.
"
Class {
	#name : 'JSONataEvaluation',
	#superclass : 'Object',
	#instVars : [
		'frame',
		'limits',
		'depth',
		'steps',
		'checkpoint',
		'deadline',
		'maximumDepth',
		'maximumLength',
		'calls',
		'pendingCall',
		'timestamp',
		'random',
		'trace'
	],
	#pools : [
		'JSONataConstants'
	],
	#category : 'JSONata-Evaluation',
	#package : 'JSONata',
	#tag : 'Evaluation'
}

{ #category : 'initialization' }
JSONataEvaluation >> bindings: aDictionary [

	frame := JSONataBaseFrame evaluation: self bindings: aDictionary
]

{ #category : 'calling' }
JSONataEvaluation >> call: aFunction with: aCollection context: anObject from: aNode in: aFrame [

	| result |
	calls addLast: aNode.
	result := aFunction applyTo: aCollection context: anObject in: aFrame.
	calls removeLast.
	^ result
]

{ #category : 'limits' }
JSONataEvaluation >> check: aCollection [
	"Answer the array, unless it is too long."

	aCollection size > maximumLength ifTrue: [ ^ self refuseLength: maximumLength ].
	^ aCollection
]

{ #category : 'limits' }
JSONataEvaluation >> checkLength: anInteger [
	"An array of this size is about to be made."

	anInteger > maximumLength ifTrue: [ ^ self refuseLength: anInteger ].
	self spend: anInteger
]

{ #category : 'limits' }
JSONataEvaluation >> checkString: aString [
	"Answer the string, unless it is too long."

	self checkStringSize: aString size.
	^ aString
]

{ #category : 'limits' }
JSONataEvaluation >> checkStringSize: anInteger [

	anInteger > maximumLength ifTrue: [ ^ self refuseOutput ]
]

{ #category : 'limits' }
JSONataEvaluation >> checkpoint [

	limits steps ifNotNil: [ :maximum |
			steps > maximum ifTrue: [
					^ (JSONataError code: 'P1001')
						  value: maximum;
						  signal ] ].
	(deadline isNotNil and: [ Time millisecondClockValue > deadline ]) ifTrue: [
			^ (JSONataError code: 'D1012')
				  value: limits milliseconds;
				  signal ].
	self planCheckpoint
]

{ #category : 'limits' }
JSONataEvaluation >> deepen [
	"A function starts inside another one, which goes on after it."

	depth := depth + 1.
	depth > maximumDepth ifTrue: [ ^ self refuseDepth ]
]

{ #category : 'limits' }
JSONataEvaluation >> enter [
	"An expression starts to be evaluated."

	depth := depth + 1.
	depth > maximumDepth ifTrue: [ ^ self refuseDepth ].
	steps := steps + 1.
	steps >= checkpoint ifTrue: [ self checkpoint ]
]

{ #category : 'evaluating' }
JSONataEvaluation >> evaluate: aNode on: anObject [
	"Answer the value of the whole expression, as plain Pharo objects. An array as input is one value, not several."

	^ self run: [
			  | input |
			  frame bind: #'$' to: anObject.
			  input := anObject jsonataTypeSymbol == $a
				           ifTrue: [ JSONataSequence wrapping: anObject ]
				           ifFalse: [ anObject ].
			  self export: (aNode evaluate: input in: frame) ]
]

{ #category : 'evaluating' }
JSONataEvaluation >> export: anObject [
	"Answer the value with standard classes only."

	^ (JSONataExporter in: self) export: anObject
]

{ #category : 'accessing' }
JSONataEvaluation >> frame [

	^ frame
]

{ #category : 'initialization' }
JSONataEvaluation >> frame: aFrame [
	"The outermost frame of another evaluation. I only read it."

	frame := aFrame
]

{ #category : 'evaluating' }
JSONataEvaluation >> goOn: aBlock [
	"The program calls a function while I run: evaluate the block with my counts. The handler of an exception that leaves the function is outside it, at the depth of the call."

	| before |
	before := depth.
	^ [ self runCounting: [ self guard: aBlock ] ]
		  on: Exception
		  do: [ :exception |
				  | inside |
				  inside := depth.
				  depth := before.
				  [ exception pass ] ensure: [ depth := inside ] ]
]

{ #category : 'calling' }
JSONataEvaluation >> guard: aBlock [
	"Evaluate the block. If the program leaves it with an error that it handles, what I count stays right."

	| savedDepth savedCalls isDone |
	savedDepth := depth.
	savedCalls := calls size.
	isDone := false.
	^ [
		  | result |
		  result := aBlock value.
		  isDone := true.
		  result ] ensure: [
			  isDone ifFalse: [
					  depth := savedDepth.
					  calls removeLast: calls size - savedCalls.
					  pendingCall := nil ] ]
]

{ #category : 'initialization' }
JSONataEvaluation >> initialize [

	super initialize.
	calls := OrderedCollection new
]

{ #category : 'limits' }
JSONataEvaluation >> leave [

	depth := depth - 1
]

{ #category : 'calling' }
JSONataEvaluation >> leaveCall: aTailCall [
	"The function that is running will end, and this call is what is left to do."

	pendingCall := aTailCall
]

{ #category : 'initialization' }
JSONataEvaluation >> limits: someLimits [

	limits := someLimits.
	maximumDepth := limits depth ifNil: [ SmallInteger maxVal ].
	maximumLength := limits length ifNil: [ SmallInteger maxVal ].
	self startCounting
]

{ #category : 'errors' }
JSONataEvaluation >> locate: anError [

	anError calls ifEmpty: [ anError calls: (calls collect: [ :node | node position ] as: Array) ].
	anError source ifNotNil: [ ^ self ].
	calls ifNotEmpty: [
			| node |
			node := calls last.
			node locate: anError.
			anError token ifNil: [ node functionName ifNotNil: [ :name | anError token: name ] ] ]
]

{ #category : 'accessing' }
JSONataEvaluation >> maximumDepth [

	^ maximumDepth
]

{ #category : 'accessing' }
JSONataEvaluation >> maximumLength [

	^ maximumLength
]

{ #category : 'limits' }
JSONataEvaluation >> planCheckpoint [
	"The limits are looked at only now and then."

	checkpoint := steps + 1000 min: (limits steps ifNil: [ SmallInteger maxVal ] ifNotNil: [ :maximum | maximum + 1 ])
]

{ #category : 'accessing' }
JSONataEvaluation >> random [

	^ random ifNil: [ random := Random new ]
]

{ #category : 'accessing' }
JSONataEvaluation >> random: aRandom [

	random := aRandom
]

{ #category : 'private' }
JSONataEvaluation >> refuseDepth [

	^ (JSONataError code: 'D1011')
		  value: maximumDepth;
		  signal
]

{ #category : 'private' }
JSONataEvaluation >> refuseLength: anInteger [

	^ (JSONataError code: 'D2015')
		  value: anInteger;
		  signal
]

{ #category : 'private' }
JSONataEvaluation >> refuseOutput [

	^ (JSONataError code: 'P1002')
		  value: maximumLength;
		  signal
]

{ #category : 'evaluating' }
JSONataEvaluation >> renewed [
	"Answer an evaluation with my variables, my limits and my time, which has counted nothing. So several processes can call my functions at the same time."

	^ self class new
		  frame: frame;
		  limits: limits;
		  timestamp: self timestamp;
		  random: random;
		  yourself
]

{ #category : 'calling' }
JSONataEvaluation >> replaceCallBy: aTailCall [
	"A call in tail position takes the place of the one that led to it."

	calls isEmpty
		ifTrue: [ calls addLast: aTailCall ]
		ifFalse: [ calls at: calls size put: aTailCall ]
]

{ #category : 'evaluating' }
JSONataEvaluation >> run: aBlock [
	"Evaluate the block with the whole of the limits. What the program calls meanwhile in this process goes on with my counts.
	Pharo runs the handler of an exception before it leaves me. That handler is outside me, so what it calls does not go on with my counts. If it resumes the exception, I run again."

	| around |
	self startCounting.
	around := JSONataCurrentEvaluation value.
	^ JSONataCurrentEvaluation value: self during: [
			  [ self runCounting: aBlock ]
				  on: Exception
				  do: [ :exception | JSONataCurrentEvaluation value: around during: [ exception pass ] ] ]
]

{ #category : 'private' }
JSONataEvaluation >> runCounting: aBlock [
	"The errors that my functions signal do not know their place: I tell it to them. The place is that of the innermost expression, but the reference reports the position of the outermost call."

	^ [ aBlock value ]
		  on: JSONataError
		  do: [ :error |
				  self locate: error.
				  calls detect: [ :call | call givesPosition ] ifFound: [ :call | error position: call position ].
				  error pass ]
]

{ #category : 'limits' }
JSONataEvaluation >> spend: anInteger [
	"Count work that is not the evaluation of an expression."

	steps := steps + anInteger.
	steps >= checkpoint ifTrue: [ self checkpoint ]
]

{ #category : 'limits' }
JSONataEvaluation >> startCounting [
	"Nothing is used of the limits, and the time starts now."

	depth := 0.
	steps := 0.
	deadline := limits milliseconds ifNotNil: [ :milliseconds | Time millisecondClockValue + milliseconds ].
	self planCheckpoint
]

{ #category : 'accessing' }
JSONataEvaluation >> steps [
	"Answer how many steps were made up to now."

	^ steps
]

{ #category : 'calling' }
JSONataEvaluation >> takeCall [

	| call |
	call := pendingCall.
	pendingCall := nil.
	^ call
]

{ #category : 'accessing' }
JSONataEvaluation >> timestamp [
	"Answer the milliseconds since 1970 that this whole evaluation takes for the present."

	^ timestamp ifNil: [ timestamp := (DateAndTime now - DateAndTime unixEpoch) asMilliSeconds ]
]

{ #category : 'accessing' }
JSONataEvaluation >> timestamp: anInteger [

	timestamp := anInteger
]

{ #category : 'accessing' }
JSONataEvaluation >> trace [
	"Answer what remembers the stages of the paths, or nil."

	^ trace
]

{ #category : 'accessing' }
JSONataEvaluation >> trace: aTrace [

	trace := aTrace
]
