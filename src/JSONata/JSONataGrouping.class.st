"
I build an object from pairs of expressions, for an object constructor and for the grouping at the end of a path, `Order{customer: $sum(price)}`.

First I evaluate the keys for each item, and I gather the items that have the same key. Then I evaluate, for each key, its value on all the items gathered.
"
Class {
	#name : 'JSONataGrouping',
	#superclass : 'JSONataPlace',
	#instVars : [
		'pairs'
	],
	#category : 'JSONata-Nodes',
	#package : 'JSONata',
	#tag : 'Nodes'
}

{ #category : 'private - evaluating' }
JSONataGrouping >> checkKey: anObject [
	"The reference marks functions with two keys, so it reserves them."

	anObject isString ifFalse: [
			^ (self error: 'T1003')
				  value: anObject;
				  signal ].
	(anObject = '_jsonata_lambda' or: [ anObject = '_jsonata_function' ]) ifTrue: [
			^ (self error: 'D1013')
				  value: anObject;
				  signal ]
]

{ #category : 'evaluating' }
JSONataGrouping >> group: anObject in: aFrame [

	^ anObject isJSONataTupleStream
		  ifTrue: [ self groupTuples: anObject in: aFrame ]
		  ifFalse: [ self groupValues: anObject in: aFrame ]
]

{ #category : 'private - evaluating' }
JSONataGrouping >> groupAt: aKey for: aPair in: aDictionary ifNone: aBlock [
	"Two pairs must not give the same key."

	| entry |
	entry := aDictionary at: aKey ifAbsentPut: [ aPair -> aBlock value ].
	entry key == aPair ifFalse: [
			^ (self error: 'D1009')
				  value: aKey;
				  signal ].
	^ entry value
]

{ #category : 'private - evaluating' }
JSONataGrouping >> groupTuples: aTupleStream in: aFrame [

	| groups |
	groups := JSONataObject new.
	aTupleStream do: [ :tuple |
			self keysOf: tuple context in: (JSONataFrame in: aFrame tuple: tuple) do: [ :key :pair |
					(self
						 groupAt: key
						 for: pair
						 in: groups
						 ifNone: [ OrderedCollection new ]) add: tuple ] ].
	^ self valuesOf: groups with: [ :pair :tuples |
			  | tuple |
			  tuple := JSONataTuple merging: tuples in: aFrame evaluation.
			  pair value evaluate: tuple context in: (JSONataFrame in: aFrame tuple: tuple) ]
]

{ #category : 'private - evaluating' }
JSONataGrouping >> groupValues: anObject in: aFrame [
	"With no item at all, the pairs are still evaluated once: that is how an object is written."

	| items groups |
	items := anObject jsonataTypeSymbol == $a
		         ifTrue: [ anObject ifEmpty: [ { Undefined } ] ]
		         ifFalse: [ { anObject } ].
	groups := JSONataObject new.
	items do: [ :item |
			self keysOf: item in: aFrame do: [ :key :pair |
					(self
						 groupAt: key
						 for: pair
						 in: groups
						 ifNone: [ JSONataAccumulator in: aFrame evaluation ]) add: item ] ].
	^ self valuesOf: groups with: [ :pair :accumulator | pair value evaluate: accumulator value in: aFrame ]
]

{ #category : 'private - evaluating' }
JSONataGrouping >> keysOf: anObject in: aFrame do: aBlock [

	pairs do: [ :pair |
			| key |
			key := pair key evaluate: anObject in: aFrame.
			key == Undefined ifFalse: [
					self checkKey: key.
					aBlock value: key value: pair ] ]
]

{ #category : 'accessing' }
JSONataGrouping >> pairs: anArray [

	pairs := anArray
]

{ #category : 'private - evaluating' }
JSONataGrouping >> valuesOf: aDictionary with: aBlock [
	"A key whose value is no value is left out."

	| result |
	result := JSONataObject new.
	(JSONataObject keysOf: aDictionary) do: [ :key |
			| entry value |
			entry := aDictionary at: key.
			value := aBlock value: entry key value: entry value.
			value == Undefined ifFalse: [ result at: key put: value ] ].
	^ result
]
