"
I tell whether a value counts as true. No value, null, zero, a function, and an empty string, array or object do not. An array counts as true when one of its items does.
"
Class {
	#name : 'JSONataTruth',
	#superclass : 'JSONataVisitor',
	#instVars : [
		'seen'
	],
	#category : 'JSONata-Values',
	#package : 'JSONata',
	#tag : 'Values'
}

{ #category : 'testing' }
JSONataTruth class >> of: anObject [

	anObject == true ifTrue: [ ^ true ].
	anObject == false ifTrue: [ ^ false ].
	^ self new visit: anObject
]

{ #category : 'converting' }
JSONataTruth class >> ofNative: anObject [
	"Answer whether JavaScript takes the value for true. A few places of the reference let JavaScript decide, and an empty array is then true."

	anObject isNumber ifTrue: [ ^ anObject isZero not and: [ (JSONataNumbers isNaN: anObject) not ] ].
	anObject isString ifTrue: [ ^ anObject isNotEmpty ].
	^ (anObject == false or: [ anObject isNil or: [ anObject jsonataTypeSymbol == $m ] ]) not
]

{ #category : 'visiting' }
JSONataTruth >> visitArray: aCollection [
	"Every item is looked at, so that a number out of range among them is always reported. But an array that is at several places is looked at once."

	| result |
	level > 0 ifTrue: [
			seen ifNil: [ seen := IdentitySet new ].
			(seen includes: aCollection) ifTrue: [ ^ false ].
			seen add: aCollection ].
	result := false.
	self nest: [ aCollection do: [ :item | (self visit: item) ifTrue: [ result := true ] ] ].
	^ result
]

{ #category : 'visiting' }
JSONataTruth >> visitBoolean: aBoolean [

	^ aBoolean
]

{ #category : 'visiting' }
JSONataTruth >> visitNumber: aNumber [

	^ (JSONataNumbers isNumeric: aNumber) and: [ aNumber isZero not ]
]

{ #category : 'visiting' }
JSONataTruth >> visitObject: aDictionary [

	^ aDictionary isNotEmpty
]

{ #category : 'visiting' }
JSONataTruth >> visitScalar: anObject [

	^ false
]

{ #category : 'visiting' }
JSONataTruth >> visitString: aString [

	^ aString isNotEmpty
]
