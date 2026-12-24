"
I copy a value as `$clone` does, that is, as if it was written as JSON and read again: a number keeps 15 digits, a function becomes an empty string, and an object that is found twice gives two copies.

	(JSONata evaluate: '$clone({""a"": [1, 2]})' on: nil) >>> an OrderedDictionary('a'->#(1 2) )
"
Class {
	#name : 'JSONataCopier',
	#superclass : 'JSONataVisitor',
	#instVars : [
		'evaluation'
	],
	#category : 'JSONata-Values',
	#package : 'JSONata',
	#tag : 'Values'
}

{ #category : 'instance creation' }
JSONataCopier class >> in: anEvaluation [

	^ self new
		  setEvaluation: anEvaluation;
		  maximumLevel: anEvaluation maximumDepth;
		  yourself
]

{ #category : 'initialization' }
JSONataCopier >> setEvaluation: anEvaluation [

	evaluation := anEvaluation
]

{ #category : 'visiting' }
JSONataCopier >> visitArray: aCollection [

	^ self nest: [
			  evaluation spend: aCollection size.
			  aCollection collect: [ :item | self visit: item ] as: JSONataList ]
]

{ #category : 'visiting' }
JSONataCopier >> visitFunction: aFunction [

	^ ''
]

{ #category : 'visiting' }
JSONataCopier >> visitNumber: aNumber [

	^ (JSONataNumbers isNumeric: aNumber) ifTrue: [ JSONataNumbers roundToFifteenDigits: aNumber ]
]

{ #category : 'visiting' }
JSONataCopier >> visitObject: aDictionary [

	^ self nest: [
			  | copy |
			  evaluation spend: aDictionary size.
			  copy := JSONataObject new.
			  (JSONataObject keysOf: aDictionary) do: [ :key | copy at: key put: (self visit: (aDictionary at: key)) ].
			  copy ]
]

{ #category : 'visiting' }
JSONataCopier >> visitScalar: anObject [

	^ anObject
]

{ #category : 'visiting' }
JSONataCopier >> visitUndefined [

	^ nil
]
