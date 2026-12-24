"
I implement the functions on dates and times, and the pictures of whole numbers. A time is a number of milliseconds since the beginning of 1970 in UTC.

	(JSONata evaluate: '$fromMillis(0, ""[D1] [MNn] [Y]"")' on: nil) >>> '1 January 1970'

`$now` and `$millis` answer the same time during a whole evaluation. A text without a time zone is read as UTC.
"
Class {
	#name : 'JSONataDateLibrary',
	#superclass : 'JSONataLibrary',
	#pools : [
		'JSONataConstants'
	],
	#category : 'JSONata-Libraries',
	#package : 'JSONata',
	#tag : 'Libraries'
}

{ #category : 'integers' }
JSONataDateLibrary >> formatInteger: aNumber picture: aString [

	<jsonata: 'formatInteger' signature: '<n-s:s>'>
	aNumber == Undefined ifTrue: [ ^ Undefined ].
	^ (JSONataIntegerPicture on: aString) format: aNumber
]

{ #category : 'times' }
JSONataDateLibrary >> fromMillis: aNumber picture: aString zone: anotherString [

	<jsonata: 'fromMillis' signature: '<n-s?s?:s>'>
	| picture offset |
	aNumber == Undefined ifTrue: [ ^ Undefined ].
	picture := aString == Undefined
		           ifTrue: [ JSONataDatePicture default ]
		           ifFalse: [ JSONataDatePicture on: aString ].
	offset := anotherString == Undefined
		          ifTrue: [ 0 ]
		          ifFalse: [ JSONataNumbers leadingIntegerOf: anotherString ].
	^ picture format: aNumber offset: offset
]

{ #category : 'times' }
JSONataDateLibrary >> millis [

	<jsonata: 'millis' signature: '<:n>'>
	^ self evaluation timestamp
]

{ #category : 'times' }
JSONataDateLibrary >> now: aString zone: anotherString [

	<jsonata: 'now' signature: '<s?s?:s>'>
	^ self fromMillis: self evaluation timestamp picture: aString zone: anotherString
]

{ #category : 'integers' }
JSONataDateLibrary >> parseInteger: aString picture: anotherString [

	<jsonata: 'parseInteger' signature: '<s-s:n>'>
	| picture |
	aString == Undefined ifTrue: [ ^ Undefined ].
	picture := JSONataIntegerPicture on: anotherString.
	picture checkReadable.
	^ picture parse: aString
]

{ #category : 'times' }
JSONataDateLibrary >> toMillis: aString picture: anotherString [

	<jsonata: 'toMillis' signature: '<s-s?:n>'>
	aString == Undefined ifTrue: [ ^ Undefined ].
	anotherString == Undefined ifFalse: [
		^ ((JSONataDatePicture on: anotherString) parse: aString in: self evaluation) ifNil: [ Undefined ] ].
	^ (JSONataMoment millisecondsFrom: aString) ifNil: [ self error: 'D3110' value: aString index: 1 ]
]
