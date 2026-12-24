"
I show a component as a number, such as `[D1o]` or `[Y0001]`.

`digitCount` is how many of the last digits of a year are kept, or nil. `width` is how many digits I read: it is set when another number follows at once, as in `[Y0001][M01]`.
"
Class {
	#name : 'JSONataDateNumberMarker',
	#superclass : 'JSONataDateMarker',
	#instVars : [
		'picture',
		'digitCount',
		'width'
	],
	#category : 'JSONata-Dates',
	#package : 'JSONata',
	#tag : 'Dates'
}

{ #category : 'initialization' }
JSONataDateNumberMarker >> beFollowedByNumber [

	width := picture mandatoryDigits
]

{ #category : 'reading' }
JSONataDateNumberMarker >> checkReadable [

	picture checkReadable
]

{ #category : 'reading' }
JSONataDateNumberMarker >> endsIn: aReader from: anInteger [

	^ picture endsIn: aReader from: anInteger width: width
]

{ #category : 'formatting' }
JSONataDateNumberMarker >> format: aMoment offset: anObject on: aStream [

	| value |
	value := aMoment component: component.
	(digitCount isNotNil and: [ aMoment isValid ]) ifTrue: [ value := value rem: (10 raisedTo: digitCount) ].
	aStream nextPutAll: (picture format: value)
]

{ #category : 'testing' }
JSONataDateNumberMarker >> isNumeric [

	^ picture isDecimal
]

{ #category : 'reading' }
JSONataDateNumberMarker >> read: aString into: components [

	components at: component put: (picture parse: aString)
]

{ #category : 'initialization' }
JSONataDateNumberMarker >> setDigitCount [
	"A picture of two digits or more keeps as many of the last digits of a year."

	maximum ifNotNil: [
			picture mandatoryDigits: maximum.
			^ digitCount := maximum ].
	picture digitCount >= 2 ifTrue: [ digitCount := picture digitCount ]
]

{ #category : 'initialization' }
JSONataDateNumberMarker >> setPicture [

	picture := JSONataIntegerPicture on:
		           (modifier ifNil: [ presentation ] ifNotNil: [ presentation , (String with: $; with: modifier) ]).
	(picture isDecimal and: [ minimum isNotNil ]) ifTrue: [ picture mandatoryDigits: (picture mandatoryDigits max: minimum) ].
	component == $Y ifTrue: [ self setDigitCount ]
]
