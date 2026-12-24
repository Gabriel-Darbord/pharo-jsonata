"
I count with letters: a, b, … z, aa, ab. The picture is `A` or `a`.

	(JSONataIntegerPicture on: 'A') format: 28 ""'AB'"".
"
Class {
	#name : 'JSONataLetterPicture',
	#superclass : 'JSONataIntegerPicture',
	#instVars : [
		'isUppercase'
	],
	#category : 'JSONata-Dates',
	#package : 'JSONata',
	#tag : 'Dates'
}

{ #category : 'reading' }
JSONataLetterPicture >> endsIn: aReader from: anInteger width: aWidth [

	^ aReader endsOf: JSONataDateReader letters from: anInteger
]

{ #category : 'private' }
JSONataLetterPicture >> firstLetter [

	^ isUppercase
		  ifTrue: [ $A ]
		  ifFalse: [ $a ]
]

{ #category : 'initialization' }
JSONataLetterPicture >> isUppercase: aBoolean [

	isUppercase := aBoolean
]

{ #category : 'reading' }
JSONataLetterPicture >> parse: aString [

	| result power |
	result := 0.
	power := 1.
	aString reverseDo: [ :letter |
			result := JSONataNumbers normalize: letter asInteger - self firstLetter asInteger + 1 * power + result.
			power := JSONataNumbers normalize: power * 26 ].
	^ result
]

{ #category : 'formatting' }
JSONataLetterPicture >> textFor: aNumber [

	| rest letters |
	(JSONataNumbers isFinite: aNumber) ifFalse: [ ^ '' ].
	letters := OrderedCollection new.
	rest := aNumber.
	[ rest > 0 ] whileTrue: [
			| previous |
			previous := JSONataNumbers exact: (JSONataNumbers normalize: rest - 1).
			letters addFirst: (self firstLetter asInteger + (previous \\ 26)) asCharacter.
			rest := JSONataNumbers normalize: (JSONataNumbers normalize: previous / 26) floor ].
	^ String withAll: letters
]
