"
I show a component as a name, such as `[MNn]` for a month, `[FNn]` for a day of the week and `[P]` for am or pm.
"
Class {
	#name : 'JSONataDateNameMarker',
	#superclass : 'JSONataDateMarker',
	#instVars : [
		'letterCase'
	],
	#classVars : [
		'Days',
		'Months'
	],
	#category : 'JSONata-Dates',
	#package : 'JSONata',
	#tag : 'Dates'
}

{ #category : 'class initialization' }
JSONataDateNameMarker class >> initialize [

	<script>
	Months := #( 'January' 'February' 'March' 'April' 'May' 'June' 'July' 'August' 'September' 'October' 'November' 'December' ).
	Days := #( 'Monday' 'Tuesday' 'Wednesday' 'Thursday' 'Friday' 'Saturday' 'Sunday' )
]

{ #category : 'reading' }
JSONataDateNameMarker >> checkReadable [

	component == $P ifFalse: [ self names ]
]

{ #category : 'reading' }
JSONataDateNameMarker >> endsIn: aReader from: anInteger [

	^ aReader endsOf: JSONataDateReader letters from: anInteger
]

{ #category : 'formatting' }
JSONataDateNameMarker >> format: aMoment offset: anObject on: aStream [

	| name |
	('CE' includes: component) ifTrue: [ ^ aStream nextPutAll: 'ISO' ].
	component == $P ifTrue: [
			name := aMoment isAfternoon
				        ifTrue: [ 'pm' ]
				        ifFalse: [ 'am' ].
			^ aStream nextPutAll: (letterCase == #upper
					   ifTrue: [ name asUppercase ]
					   ifFalse: [ name ]) ].
	aStream nextPutAll: (self nameFor: aMoment)
]

{ #category : 'formatting' }
JSONataDateNameMarker >> nameFor: aMoment [

	| names name |
	names := self names.
	name := aMoment isValid
		        ifTrue: [ names at: (aMoment component: component) ]
		        ifFalse: [ '' ].
	letterCase == #upper ifTrue: [ name := name asUppercase ].
	letterCase == #lower ifTrue: [ name := name asLowercase ].
	^ maximum ifNil: [ name ] ifNotNil: [ name first: (maximum min: name size) ]
]

{ #category : 'accessing' }
JSONataDateNameMarker >> names [

	('Mx' includes: component) ifTrue: [ ^ Months ].
	component == $F ifTrue: [ ^ Days ].
	^ self refuseName
]

{ #category : 'reading' }
JSONataDateNameMarker >> read: aString into: components [
	"A name that is not one of mine counts as missing."

	components at: component put: (self valueOf: aString)
]

{ #category : 'reading' }
JSONataDateNameMarker >> readable: aString [

	^ (maximum isNil or: [ maximum = 0 ])
		  ifTrue: [ aString ]
		  ifFalse: [ aString first: (maximum min: aString size) ]
]

{ #category : 'initialization' }
JSONataDateNameMarker >> setPicture [

	letterCase := #given.
	presentation first == $n ifTrue: [ letterCase := #lower ].
	presentation first == $N ifTrue: [
			letterCase := (presentation allButFirst beginsWith: 'n')
				              ifTrue: [ #title ]
				              ifFalse: [ #upper ] ]
]

{ #category : 'reading' }
JSONataDateNameMarker >> valueOf: aString [
	"When the width makes two names equal, the later one counts."

	component == $P ifTrue: [
			(#( 'am' 'AM' ) includes: aString) ifTrue: [ ^ 0 ].
			^ (#( 'pm' 'PM' ) includes: aString) ifTrue: [ 1 ] ].
	^ (self names size to: 1 by: -1) detect: [ :index | (self readable: (self names at: index)) = aString ] ifNone: [ nil ]
]
