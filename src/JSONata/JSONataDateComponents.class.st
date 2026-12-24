"
I hold the components that were read in a text, and make one point in time of them. The larger components that miss are taken from the present, the smaller ones are the first possible: an hour alone is an hour of today, and a year alone is its first day.
"
Class {
	#name : 'JSONataDateComponents',
	#superclass : 'Object',
	#instVars : [
		'values',
		'now'
	],
	#category : 'JSONata-Dates',
	#package : 'JSONata',
	#tag : 'Dates'
}

{ #category : 'instance creation' }
JSONataDateComponents class >> now: aMoment [

	^ self new setNow: aMoment
]

{ #category : 'accessing' }
JSONataDateComponents >> at: aCharacter put: aNumber [
	"The number is nil when the text gave none."

	values at: aCharacter put: aNumber
]

{ #category : 'private' }
JSONataDateComponents >> complete: aString [
	"Nothing may miss between two components that are given."

	| hasStarted hasEnded |
	hasStarted := hasEnded := false.
	aString do: [ :component |
			(values at: component ifAbsent: [ nil ])
				ifNil: [
						hasEnded := hasStarted.
						values at: component put: (hasStarted
								 ifTrue: [ self firstOf: component ]
								 ifFalse: [ self presentOf: component ]) ]
				ifNotNil: [
						hasStarted := true.
						hasEnded ifTrue: [ ^ self refuse ] ] ]
]

{ #category : 'private' }
JSONataDateComponents >> findHour [

	| hour |
	hour := values at: $h.
	hour = 12 ifTrue: [ hour := 0 ].
	values at: $H put: ((values at: $P) = 1
			 ifTrue: [ hour + 12 ]
			 ifFalse: [ hour ])
]

{ #category : 'private' }
JSONataDateComponents >> findMonth [
	"Find the month and the day from the day of the year."

	| moment |
	moment := (self hasNumbers: 'Yd')
		          ifTrue: [ JSONataMoment year: (self year: $Y) month: 0 day: (values at: $d) ]
		          ifFalse: [ JSONataMoment at: Float nan ].
	values
		at: $M put: (moment component: $M);
		at: $D put: (moment component: $D)
]

{ #category : 'private' }
JSONataDateComponents >> firstOf: aCharacter [

	^ ('MDd' includes: aCharacter)
		  ifTrue: [ 1 ]
		  ifFalse: [ 0 ]
]

{ #category : 'private' }
JSONataDateComponents >> gives: aCharacter [

	| value |
	value := values at: aCharacter ifAbsent: [ nil ].
	^ (value isNil or: [ value = 0 or: [ JSONataNumbers isNaN: value ] ]) not
]

{ #category : 'private' }
JSONataDateComponents >> hasNumbers: aString [

	^ aString allSatisfy: [ :component | JSONataNumbers isFinite: (values at: component) ]
]

{ #category : 'testing' }
JSONataDateComponents >> isEmpty [

	^ values isEmpty
]

{ #category : 'converting' }
JSONataDateComponents >> milliseconds [
	"Answer the point in time, or NaN if a component is no number."

	| usesDayOfYear usesHalfDay order |
	(self uses: 'YMD' amongst: 'YXMxWwdD') ifFalse: [
			usesDayOfYear := self uses: 'Yd' amongst: 'YXMxWwdD'.
			(usesDayOfYear not and: [ (self uses: 'Xxw' amongst: 'YXMxWwdD') or: [ self uses: 'XW' amongst: 'YXMxWwdD' ] ]) ifTrue: [
				^ self refuse ] ].
	usesHalfDay := (self uses: 'Hmsf' amongst: 'PHhmsf') not and: [ self uses: 'Phmsf' amongst: 'PHhmsf' ].
	usesDayOfYear := usesDayOfYear = true.
	order := (usesDayOfYear
		          ifTrue: [ 'Yd' ]
		          ifFalse: [ 'YMD' ]) , (usesHalfDay
		          ifTrue: [ 'Phmsf' ]
		          ifFalse: [ 'Hmsf' ]).
	self complete: order.
	usesDayOfYear ifTrue: [ self findMonth ].
	usesHalfDay ifTrue: [ self findHour ].
	^ self total
]

{ #category : 'private' }
JSONataDateComponents >> presentOf: aCharacter [
	"The half of the day is never taken from the present."

	^ aCharacter == $P
		  ifTrue: [ 0 ]
		  ifFalse: [ now component: aCharacter ]
]

{ #category : 'private' }
JSONataDateComponents >> refuse [

	^ (JSONataError code: 'D3136') signal
]

{ #category : 'initialization' }
JSONataDateComponents >> setNow: aMoment [

	values := Dictionary new.
	now := aMoment
]

{ #category : 'private' }
JSONataDateComponents >> total [

	| month milliseconds zone |
	(self hasNumbers: 'YDHmsf') ifFalse: [ ^ Float nan ].
	month := values at: $M.
	month := month > 0
		         ifTrue: [ month - 1 ]
		         ifFalse: [ 0 ].
	(JSONataNumbers isFinite: month) ifFalse: [ ^ Float nan ].
	milliseconds := JSONataMoment daysToYear: (self year: $Y) month: month truncated day: (values at: $D) truncated.
	#( $H 24 $m 60 $s 60 $f 1000 ) pairsDo: [ :component :factor |
		milliseconds := milliseconds * factor + (values at: component) truncated ].
	milliseconds abs > 8640000000000000 ifTrue: [ ^ Float nan ].
	zone := #( $Z $z ) detect: [ :component | self gives: component ] ifNone: [ ^ milliseconds ].
	^ JSONataNumbers normalize: milliseconds - ((values at: zone) * 60000)
]

{ #category : 'private' }
JSONataDateComponents >> uses: some amongst: all [
	"Answer whether at least one of some components has a value, and none of the others. A zero counts for no value."

	| given |
	given := all select: [ :component | self gives: component ].
	^ given isNotEmpty and: [ given allSatisfy: [ :component | some includes: component ] ]
]

{ #category : 'private' }
JSONataDateComponents >> year: aCharacter [

	^ JSONataMoment fullYear: (values at: aCharacter) truncated
]
