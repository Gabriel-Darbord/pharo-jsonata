"
I write a whole number the way a picture asks for, and read it back. My class side answers the subclass that fits a picture:

	(JSONataIntegerPicture on: '#,##0') format: 12345 ""'12,345'"".
	(JSONataIntegerPicture on: 'Ww') format: 12 ""'Twelve'"".
	(JSONataIntegerPicture on: 'I') parse: 'XIV' ""14"".

A picture may end with `;o`, which asks for an ordinal number.
"
Class {
	#name : 'JSONataIntegerPicture',
	#superclass : 'Object',
	#category : 'JSONata-Dates',
	#package : 'JSONata',
	#tag : 'Dates'
}

{ #category : 'instance creation' }
JSONataIntegerPicture class >> on: aString [
	"What follows the last semicolon is a modifier."

	| index |
	index := aString lastIndexOf: $;.
	index = 0 ifTrue: [ ^ self on: aString isOrdinal: false ].
	^ self on: (aString first: index - 1) isOrdinal: ((aString allButFirst: index) beginsWith: 'o')
]

{ #category : 'instance creation' }
JSONataIntegerPicture class >> on: aString isOrdinal: aBoolean [

	^ aString
		  caseOf: {
				  ([ 'A' ] -> [ JSONataLetterPicture new isUppercase: true ]).
				  ([ 'a' ] -> [ JSONataLetterPicture new isUppercase: false ]).
				  ([ 'I' ] -> [ JSONataRomanPicture new isUppercase: true ]).
				  ([ 'i' ] -> [ JSONataRomanPicture new isUppercase: false ]).
				  ([ 'W' ] -> [ JSONataWordPicture new letterCase: #upper isOrdinal: aBoolean ]).
				  ([ 'w' ] -> [ JSONataWordPicture new letterCase: #lower isOrdinal: aBoolean ]).
				  ([ 'Ww' ] -> [ JSONataWordPicture new letterCase: #title isOrdinal: aBoolean ]) }
		  otherwise: [ JSONataDecimalPicture digits: aString isOrdinal: aBoolean ]
]

{ #category : 'reading' }
JSONataIntegerPicture >> checkReadable [
	"Refuse to read, if I cannot do it."

	
]

{ #category : 'accessing' }
JSONataIntegerPicture >> digitCount [

	^ 0
]

{ #category : 'reading' }
JSONataIntegerPicture >> endsIn: aReader from: anInteger width: aWidth [
	"Answer where a number that starts there can end, the first to try before the others. The width is nil when it is free."

	^ self subclassResponsibility
]

{ #category : 'formatting' }
JSONataIntegerPicture >> format: aNumber [
	"Answer the text for the number, rounded down."

	| whole text |
	whole := aNumber.
	(JSONataNumbers isFinite: aNumber)
		ifTrue: [ whole := JSONataNumbers normalize: aNumber floor ]
		ifFalse: [
				(JSONataNumbers isNaN: aNumber) ifFalse: [
						^ (JSONataError code: 'D1001')
							  value: aNumber;
							  signal ] ].
	text := self textFor: whole abs.
	^ whole < 0
		  ifTrue: [ '-' , text ]
		  ifFalse: [ text ]
]

{ #category : 'testing' }
JSONataIntegerPicture >> isDecimal [

	^ false
]

{ #category : 'accessing' }
JSONataIntegerPicture >> mandatoryDigits [
	"Answer how many digits are always written, or nil if I do not write digits."

	^ nil
]

{ #category : 'accessing' }
JSONataIntegerPicture >> mandatoryDigits: anInteger [
	"It matters for a decimal picture only."

	
]

{ #category : 'reading' }
JSONataIntegerPicture >> parse: aString [
	"Answer the number that the text stands for, or NaN if it stands for none."

	^ self subclassResponsibility
]

{ #category : 'formatting' }
JSONataIntegerPicture >> textFor: aNumber [
	"Answer the text for a whole number that is not negative. It can be NaN."

	^ self subclassResponsibility
]
