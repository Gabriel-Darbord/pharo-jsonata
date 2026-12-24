"
I am one time that a path was evaluated: its stages in their order, and the result that the path gave at the end. A path inside a predicate or a function is evaluated many times, and each time has its own instance of me.
"
Class {
	#name : 'JSONataTracedPath',
	#superclass : 'Object',
	#instVars : [
		'node',
		'stages',
		'trace',
		'currentStage',
		'result'
	],
	#category : 'JSONata-Trace',
	#package : 'JSONata',
	#tag : 'Trace'
}

{ #category : 'instance creation' }
JSONataTracedPath class >> node: aPathNode in: aTrace [

	^ self new setNode: aPathNode trace: aTrace
]

{ #category : 'accessing' }
JSONataTracedPath >> allStages [

	^ stages flatCollect: [ :stage | stage withInnerStages ]
]

{ #category : 'accessing' }
JSONataTracedPath >> currentStage [
	"Answer the stage that works now. What it evaluates belongs to it."

	^ currentStage
]

{ #category : 'recording' }
JSONataTracedPath >> end: anObject [
	"The variables that tuples hold are in my stages."

	result := (anObject isJSONataTupleStream
		           ifTrue: [ anObject contexts ]
		           ifFalse: [ anObject ]) jsonataCollapsed.
	^ anObject
]

{ #category : 'accessing' }
JSONataTracedPath >> label [
	"Answer the source of the path."

	^ node excerpt
]

{ #category : 'printing' }
JSONataTracedPath >> printOn: aStream [

	super printOn: aStream.
	aStream << '(' << self label << ')'
]

{ #category : 'accessing' }
JSONataTracedPath >> result [
	"Answer the value of the path as plain Pharo objects, or `JSONata undefined` when it selected nothing or did not end."

	^ trace export: result
]

{ #category : 'initialization' }
JSONataTracedPath >> setNode: aPathNode trace: aTrace [

	node := aPathNode.
	trace := aTrace.
	stages := OrderedCollection new.
	result := JSONata undefined
]

{ #category : 'recording' }
JSONataTracedPath >> stageAt: aPlace [
	"Answer the stage of this place, which starts to work. A step and its predicates work by turns, once for each item."

	^ currentStage := stages
		                  detect: [ :stage | stage place == aPlace ]
		                  ifNone: [ stages add: (JSONataTracedStage place: aPlace in: trace) ]
]

{ #category : 'accessing' }
JSONataTracedPath >> stages [

	^ stages
]
