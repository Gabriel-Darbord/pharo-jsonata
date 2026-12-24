"
I am one stage of a JSONataTracedPath: what a step, a predicate, a sort or a grouping selected, for all the items it was given.

- `items` are the values, as plain Pharo objects. They are what the next stage goes through, so they are an Array even when there is one or none. The value of the whole path tells what they become.
- `count` is how many there were. It is more than the size of `items` when the trace was full.
- `variables` are what `@` and `#` have bound for each item.
- `paths` are the paths that were evaluated inside me.
"
Class {
	#name : 'JSONataTracedStage',
	#superclass : 'Object',
	#instVars : [
		'place',
		'count',
		'paths',
		'trace',
		'tuples',
		'values'
	],
	#category : 'JSONata-Trace',
	#package : 'JSONata',
	#tag : 'Trace'
}

{ #category : 'instance creation' }
JSONataTracedStage class >> place: aPlace in: aTrace [

	^ self new setPlace: aPlace trace: aTrace
]

{ #category : 'recording' }
JSONataTracedStage >> add: anObject [
	"The next stage goes through the items of an array."

	| items kept |
	items := JSONataSequence new.
	anObject isJSONataTupleStream
		ifTrue: [ items addAll: anObject contexts ]
		ifFalse: [ anObject jsonataAddTo: items ].
	count := count + items size.
	kept := trace take: items size.
	values addAll: (items first: kept).
	anObject isJSONataTupleStream ifTrue: [ tuples addAll: (anObject first: kept) ]
]

{ #category : 'accessing' }
JSONataTracedStage >> count [

	^ count
]

{ #category : 'accessing' }
JSONataTracedStage >> items [

	^ values collect: [ :each | trace export: each ] as: Array
]

{ #category : 'accessing' }
JSONataTracedStage >> label [
	"Answer the source of the path up to me, or of my step alone."

	^ place excerpt
]

{ #category : 'accessing' }
JSONataTracedStage >> paths [

	^ paths
]

{ #category : 'accessing' }
JSONataTracedStage >> place [

	^ place
]

{ #category : 'printing' }
JSONataTracedStage >> printOn: aStream [

	super printOn: aStream.
	aStream << '(' << self label << ')'
]

{ #category : 'initialization' }
JSONataTracedStage >> setPlace: aPlace trace: aTrace [

	place := aPlace.
	trace := aTrace.
	values := OrderedCollection new.
	tuples := OrderedCollection new.
	paths := OrderedCollection new.
	count := 0
]

{ #category : 'accessing' }
JSONataTracedStage >> variables [
	"Answer a dictionary for each item: the variables that the path has bound for it, without the dollar. I answer nothing when the path carries none."

	^ tuples collect: [ :tuple | trace variablesOf: tuple ] as: Array
]

{ #category : 'accessing' }
JSONataTracedStage >> withInnerStages [

	^ { self } , (paths flatCollect: [ :path | path allStages ])
]
