"
I show the distance to UTC: `[Z01:01]` gives +02:00 and `[z]` gives GMT+02:00. With `t` at the end, UTC itself is shown as Z.
"
Class {
	#name : 'JSONataDateZoneMarker',
	#superclass : 'JSONataDateMarker',
	#instVars : [
		'picture',
		'hasNeighbour'
	],
	#category : 'JSONata-Dates',
	#package : 'JSONata',
	#tag : 'Dates'
}

{ #category : 'initialization' }
JSONataDateZoneMarker >> beFollowedByNumber [

	hasNeighbour := true
]

{ #category : 'reading' }
JSONataDateZoneMarker >> endsIn: aReader from: anInteger [

	| start |
	start := anInteger.
	self isLong ifTrue: [
			(aReader has: 'GMT' at: start) ifFalse: [ ^ #(  ) ].
			start := start + 3 ].
	('+-' includes: (aReader characterAt: start)) ifFalse: [ ^ #(  ) ].
	start := start + 1.
	self separator ifNil: [ ^ self shortEndsIn: aReader from: start ].
	start := aReader endOf: JSONataDateReader digits from: start width: nil.
	(start isNotNil and: [ aReader has: (JSONataDateReader fold: self separator asString) at: start ]) ifFalse: [ ^ #(  ) ].
	start := start + 1.
	hasNeighbour ifFalse: [ ^ aReader endsOf: JSONataDateReader digits from: start ].
	^ (aReader endOf: JSONataDateReader digits from: start width: picture period) ifNil: [ #(  ) ] ifNotNil: [ :end | { end } ]
]

{ #category : 'formatting' }
JSONataDateZoneMarker >> format: aMoment offset: aNumber on: aStream [
	"The offset is a number such as -0530: its last two digits are the minutes."

	(aNumber = 0 and: [ modifier == $t ]) ifTrue: [
			self textFor: aNumber.
			^ aStream nextPut: $Z ].
	self isLong ifTrue: [ aStream nextPutAll: 'GMT' ].
	aStream
		nextPut: (aNumber < 0
				 ifTrue: [ $- ]
				 ifFalse: [ $+ ]);
		nextPutAll: (self textFor: aNumber abs)
]

{ #category : 'testing' }
JSONataDateZoneMarker >> isLong [

	^ component == $z
]

{ #category : 'reading' }
JSONataDateZoneMarker >> read: aString into: components [
	"The component is a number of minutes."

	| text sign parts |
	text := self isLong
		        ifTrue: [ aString allButFirst: 3 ]
		        ifFalse: [ aString ].
	sign := text first == $-
		        ifTrue: [ -1 ]
		        ifFalse: [ 1 ].
	parts := (self split: text allButFirst) collect: [ :part | JSONataNumbers leadingIntegerOf: part ].
	components at: component put: parts first * 60 + parts last * sign
]

{ #category : 'accessing' }
JSONataDateZoneMarker >> separator [
	"Answer what stands between the hours and the minutes, or nil."

	^ (picture isDecimal and: [ picture period isNotNil ]) ifTrue: [ picture separator ]
]

{ #category : 'initialization' }
JSONataDateZoneMarker >> setPicture [

	hasNeighbour := false.
	picture := JSONataIntegerPicture on: presentation
]

{ #category : 'reading' }
JSONataDateZoneMarker >> shortEndsIn: aReader from: anInteger [
	"Hours alone may be followed by a colon and the minutes, even if the picture does not show them."

	| digits width end ends |
	digits := JSONataDateReader digits.
	width := (hasNeighbour and: [ #( 2 4 ) includes: picture mandatoryDigits ]) ifTrue: [ picture mandatoryDigits ].
	end := aReader endOf: digits from: anInteger width: width.
	end ifNil: [ ^ #(  ) ].
	ends := width ifNil: [ aReader endsOf: digits from: anInteger ] ifNotNil: [ { end } ].
	^ (picture isDecimal and: [
		   picture mandatoryDigits <= 2 and: [
			   (aReader has: ':' at: end) and: [ (aReader endOf: digits from: end + 1 width: 2) isNotNil ] ] ])
		  ifTrue: [ { (end + 3) } , ends ]
		  ifFalse: [ ends ]
]

{ #category : 'reading' }
JSONataDateZoneMarker >> split: aString [
	"Answer the hours and the minutes."

	| separator index |
	separator := (JSONataDateReader fold: (self separator ifNil: [ $: ]) asString) first.
	index := (JSONataDateReader fold: aString) indexOf: separator.
	index = 0 ifFalse: [
			^ {
				  (aString first: index - 1).
				  (aString allButFirst: index) } ].
	aString size <= 2 ifTrue: [
			^ {
				  aString.
				  '0' } ].
	^ {
		  (aString allButLast: 2).
		  (aString last: 2) }
]

{ #category : 'formatting' }
JSONataDateZoneMarker >> textFor: aNumber [

	| hours |
	self separator ifNotNil: [ ^ picture format: aNumber ].
	(picture isDecimal and: [ picture mandatoryDigits <= 4 ]) ifFalse: [
			^ (JSONataError code: 'D3134')
				  value: picture mandatoryDigits;
				  signal ].
	picture mandatoryDigits > 2 ifTrue: [ ^ picture format: aNumber ].
	(JSONataNumbers isFinite: aNumber) ifFalse: [ ^ 'NaN:NaN' ].
	hours := picture format: aNumber // 100.
	^ aNumber \\ 100 = 0
		  ifTrue: [ hours ]
		  ifFalse: [ String streamContents: [ :stream | stream << hours << ':' << (aNumber \\ 100 printPaddedWith: $0 to: 2) ] ]
]
