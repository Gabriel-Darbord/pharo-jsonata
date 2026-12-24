"
I write Roman numerals. The picture is `I` or `i`. A number above ten million would take too many letters: it is written with digits.

	(JSONataIntegerPicture on: 'i') format: 1984 ""'mcmlxxxiv'"".
"
Class {
	#name : 'JSONataRomanPicture',
	#superclass : 'JSONataIntegerPicture',
	#instVars : [
		'isUppercase'
	],
	#category : 'JSONata-Dates',
	#package : 'JSONata',
	#tag : 'Dates'
}

{ #category : 'reading' }
JSONataRomanPicture >> endsIn: aReader from: anInteger width: aWidth [

	^ aReader endsOf: 'MDCLXVI' from: anInteger
]

{ #category : 'initialization' }
JSONataRomanPicture >> isUppercase: aBoolean [

	isUppercase := aBoolean
]

{ #category : 'reading' }
JSONataRomanPicture >> parse: aString [
	"A numeral before a larger one is subtracted."

	| result largest values |
	values := Dictionary newFromPairs: #( $M 1000 $D 500 $C 100 $L 50 $X 10 $V 5 $I 1 ).
	result := 0.
	largest := 1.
	aString reverseDo: [ :letter |
			| value |
			value := values
				         at: (isUppercase
						          ifTrue: [ letter ]
						          ifFalse: [ letter asUppercase ])
				         ifAbsent: [ ^ Float nan ].
			value < largest
				ifTrue: [ result := result - value ]
				ifFalse: [
						largest := value.
						result := result + value ] ].
	^ result
]

{ #category : 'formatting' }
JSONataRomanPicture >> textFor: aNumber [

	| rest text |
	(JSONataNumbers isNaN: aNumber) ifTrue: [ ^ '' ].
	aNumber > 10000000 ifTrue: [ ^ JSONataNumbers wholeDigitsOf: aNumber ].
	rest := aNumber.
	text := String streamContents: [ :stream |
			        #( 1000 'm' 900 'cm' 500 'd' 400 'cd' 100 'c' 90 'xc' 50 'l' 40 'xl' 10 'x' 9 'ix' 5 'v' 4 'iv' 1 'i' ) pairsDo: [
					        :value
					        :letters |
					        rest // value timesRepeat: [ stream nextPutAll: letters ].
					        rest := rest \\ value ] ].
	^ isUppercase
		  ifTrue: [ text asUppercase ]
		  ifFalse: [ text ]
]
