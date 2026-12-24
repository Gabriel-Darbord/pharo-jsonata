"
I collect a value and everything inside it, for `**`. An array itself is not collected, only its items.
"
Class {
	#name : 'JSONataDescendantsVisitor',
	#superclass : 'JSONataVisitor',
	#instVars : [
		'result',
		'evaluation'
	],
	#category : 'JSONata-Values',
	#package : 'JSONata',
	#tag : 'Values'
}

{ #category : 'instance creation' }
JSONataDescendantsVisitor class >> in: anEvaluation [

	^ self new
		  setEvaluation: anEvaluation;
		  maximumLevel: anEvaluation maximumDepth;
		  yourself
]

{ #category : 'accessing' }
JSONataDescendantsVisitor >> result [

	^ result
]

{ #category : 'initialization' }
JSONataDescendantsVisitor >> setEvaluation: anEvaluation [

	evaluation := anEvaluation.
	result := JSONataSequence new
]

{ #category : 'visiting' }
JSONataDescendantsVisitor >> visitArray: aCollection [

	evaluation spend: aCollection size.
	self nest: [ aCollection do: [ :item | self visit: item ] ]
]

{ #category : 'visiting' }
JSONataDescendantsVisitor >> visitFunction: aFunction [
	"A function is not a descendant."

	
]

{ #category : 'visiting' }
JSONataDescendantsVisitor >> visitObject: aDictionary [

	self visitScalar: aDictionary.
	self nest: [ (JSONataObject keysOf: aDictionary) do: [ :key | self visit: (aDictionary at: key) ] ]
]

{ #category : 'visiting' }
JSONataDescendantsVisitor >> visitScalar: anObject [

	result add: anObject.
	evaluation check: result
]

{ #category : 'visiting' }
JSONataDescendantsVisitor >> visitUndefined [
	"There is nothing to collect."

	
]
