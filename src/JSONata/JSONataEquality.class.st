"
I tell whether two values are equal. Arrays are equal when their items are, in the same order, and objects when they have the same keys, in any order, with equal values. A number and a string are never equal.
"
Class {
	#name : 'JSONataEquality',
	#superclass : 'JSONataVisitor',
	#instVars : [
		'other',
		'evaluation'
	],
	#category : 'JSONata-Values',
	#package : 'JSONata',
	#tag : 'Values'
}

{ #category : 'evaluating' }
JSONataEquality class >> is: anObject equalTo: anotherObject in: anEvaluation [

	^ self new
		  setEvaluation: anEvaluation;
		  maximumLevel: anEvaluation maximumDepth;
		  is: anObject equalTo: anotherObject
]

{ #category : 'comparing' }
JSONataEquality >> is: anObject equalTo: anotherObject [

	anObject == anotherObject ifTrue: [ ^ (anObject isNumber and: [ JSONataNumbers isNaN: anObject ]) not ].
	anObject jsonataTypeSymbol == anotherObject jsonataTypeSymbol ifFalse: [ ^ false ].
	other := anotherObject.
	^ self visit: anObject
]

{ #category : 'initialization' }
JSONataEquality >> setEvaluation: anEvaluation [

	evaluation := anEvaluation
]

{ #category : 'visiting' }
JSONataEquality >> visitArray: aCollection [
	"The same array can be at many places, so the comparisons are counted."

	| others |
	others := other.
	aCollection size = others size ifFalse: [ ^ false ].
	evaluation spend: aCollection size.
	^ self nest: [ (1 to: aCollection size) allSatisfy: [ :index | self is: (aCollection at: index) equalTo: (others at: index) ] ]
]

{ #category : 'visiting' }
JSONataEquality >> visitNumber: aNumber [

	^ (JSONataNumbers comparable: aNumber) = (JSONataNumbers comparable: other)
]

{ #category : 'visiting' }
JSONataEquality >> visitObject: aDictionary [

	| others |
	others := other.
	aDictionary size = others size ifFalse: [ ^ false ].
	evaluation spend: aDictionary size.
	^ self nest: [
			  aDictionary associations allSatisfy: [ :each |
				  (others includesKey: each key) and: [ self is: each value equalTo: (others at: each key) ] ] ]
]

{ #category : 'visiting' }
JSONataEquality >> visitScalar: anObject [
	"True, false, null and a function are equal only to themselves."

	^ false
]

{ #category : 'visiting' }
JSONataEquality >> visitString: aString [

	^ aString = other
]
