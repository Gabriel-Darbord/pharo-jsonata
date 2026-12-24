"
I show the fraction of a second, as `[f001]` does. The digits stand after a decimal point, so zeros are added on the right.
"
Class {
	#name : 'JSONataDateFractionMarker',
	#superclass : 'JSONataDateMarker',
	#instVars : [
		'picture',
		'hasNeighbour',
		'minimumDigits',
		'maximumDigits'
	],
	#category : 'JSONata-Dates',
	#package : 'JSONata',
	#tag : 'Dates'
}

{ #category : 'initialization' }
JSONataDateFractionMarker >> beFollowedByNumber [

	hasNeighbour := true
]

{ #category : 'reading' }
JSONataDateFractionMarker >> endsIn: aReader from: anInteger [

	(hasNeighbour and: [ minimumDigits isNotNil and: [ minimumDigits = maximumDigits ] ]) ifFalse: [
		^ aReader endsOf: JSONataDateReader digits from: anInteger ].
	^ (aReader endOf: JSONataDateReader digits from: anInteger width: minimumDigits) ifNil: [ #(  ) ] ifNotNil: [ :end | { end } ]
]

{ #category : 'formatting' }
JSONataDateFractionMarker >> format: aMoment offset: anObject on: aStream [

	| value digits |
	self isName ifTrue: [ ^ self refuseName ].
	value := aMoment component: component.
	(picture isDecimal and: [ aMoment isValid ]) ifFalse: [ ^ aStream nextPutAll: (picture format: value) ].
	digits := (value printPaddedWith: $0 to: 3) trimRight: [ :digit | digit == $0 ].
	digits := digits padRightTo: minimumDigits with: $0.
	self write: (digits first: (maximumDigits min: digits size)) on: aStream
]

{ #category : 'testing' }
JSONataDateFractionMarker >> isName [

	^ 'Nn' includes: presentation first
]

{ #category : 'testing' }
JSONataDateFractionMarker >> isNumeric [

	^ self isName not
]

{ #category : 'reading' }
JSONataDateFractionMarker >> read: aString into: components [

	components at: component put: (JSONataNumbers parse: '0.' , (aString first: (3 min: aString size))) * 1000.0
]

{ #category : 'initialization' }
JSONataDateFractionMarker >> setPicture [
	"A single digit in the picture, without a width, stands for all the digits there are."

	hasNeighbour := false.
	self isName ifTrue: [ ^ self ].
	picture := JSONataIntegerPicture on: presentation isOrdinal: modifier == $o.
	picture isDecimal ifFalse: [ ^ self ].
	minimumDigits := picture mandatoryDigits max: (minimum ifNil: [ 0 ]).
	maximumDigits := (picture digitCount max: minimumDigits) max: (maximum ifNil: [ 0 ]).
	(hasWidth not and: [ presentation size = 1 ]) ifTrue: [ maximumDigits := 3 ].
	picture mandatoryDigits: minimumDigits
]

{ #category : 'formatting' }
JSONataDateFractionMarker >> write: digits on: aStream [
	"A separator is written only if a digit follows it."

	| before position |
	before := Dictionary new.
	position := 1.
	presentation do: [ :character |
			(character == $# or: [ picture isDigit: character ])
				ifTrue: [ position := position + 1 ]
				ifFalse: [ before at: position update: [ :text | character asString , text ] initial: [ character asString ] ] ].
	digits withIndexDo: [ :digit :index |
			aStream
				nextPutAll: (before at: index ifAbsent: [ '' ]);
				nextPut: (picture digitFor: digit) ]
]
