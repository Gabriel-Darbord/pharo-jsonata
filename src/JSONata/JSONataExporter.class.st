"
I turn a value that an evaluation made into an Array or an OrderedDictionary, which any JSON writer accepts. The arrays and the objects of the input stay the same objects: I look only inside what the evaluation made.

What appears twice in the value is converted once, so the result shares what the value shared. A function becomes a JSONataCallback.
"
Class {
	#name : 'JSONataExporter',
	#superclass : 'JSONataVisitor',
	#instVars : [
		'evaluation',
		'copies',
		'count',
		'sizes'
	],
	#category : 'JSONata-Values',
	#package : 'JSONata',
	#tag : 'Values'
}

{ #category : 'instance creation' }
JSONataExporter class >> in: anEvaluation [

	^ self new
		  setEvaluation: anEvaluation;
		  maximumLevel: anEvaluation maximumDepth;
		  yourself
]

{ #category : 'private' }
JSONataExporter >> copyOf: aContainer by: aBlock [
	"A container that is at several places is copied once, but it counts at each place: a program that writes the result as JSON writes it each time. The copy is remembered once it is complete, so an object that contains itself reaches the limit of the depth."

	| before copy |
	copies at: aContainer ifPresent: [ :known |
			self count: (sizes at: aContainer).
			^ known ].
	before := count.
	self count: aContainer size.
	copy := self nest: aBlock.
	sizes at: aContainer put: count - before.
	^ copies at: aContainer put: copy
]

{ #category : 'private' }
JSONataExporter >> count: anInteger [

	count := count + anInteger.
	count > evaluation maximumLength ifTrue: [ evaluation refuseOutput ]
]

{ #category : 'converting' }
JSONataExporter >> export: anObject [

	^ self visit: anObject
]

{ #category : 'initialization' }
JSONataExporter >> setEvaluation: anEvaluation [

	evaluation := anEvaluation.
	copies := IdentityDictionary new.
	sizes := IdentityDictionary new.
	count := 0
]

{ #category : 'visiting' }
JSONataExporter >> visitArray: aCollection [
	"The input is not an array of one array, it is that array."

	aCollection isJSONataValue ifFalse: [ ^ aCollection ].
	(aCollection isJSONataSequence and: [ aCollection isWrapper ]) ifTrue: [ ^ self visit: aCollection first ].
	^ self copyOf: aCollection by: [ aCollection collect: [ :item | self visitItem: item ] as: Array ]
]

{ #category : 'visiting' }
JSONataExporter >> visitFunction: aFunction [

	^ JSONataCallback function: aFunction in: evaluation frame
]

{ #category : 'visiting' }
JSONataExporter >> visitItem: anObject [
	"No value inside an array is a group that took no part in a match. JSON writes it as null."

	^ anObject == Undefined ifFalse: [ self visit: anObject ]
]

{ #category : 'visiting' }
JSONataExporter >> visitNumber: aNumber [
	"The text of minus zero is 0 in JavaScript."

	^ (JSONataNumbers isNegativeZero: aNumber)
		  ifTrue: [ 0 ]
		  ifFalse: [ aNumber ]
]

{ #category : 'visiting' }
JSONataExporter >> visitObject: aDictionary [

	aDictionary isJSONataValue ifFalse: [ ^ aDictionary ].
	^ self copyOf: aDictionary by: [
			  | copy |
			  copy := OrderedDictionary new: aDictionary size.
			  (JSONataObject keysOf: aDictionary) do: [ :key | copy at: key put: (self visit: (aDictionary at: key)) ].
			  copy ]
]

{ #category : 'visiting' }
JSONataExporter >> visitScalar: anObject [

	^ anObject
]
