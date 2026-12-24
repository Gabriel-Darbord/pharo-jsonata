"
I write a number with digits of any script, and with separators. In the picture, a digit stands for a digit that is always written, `#` for an optional one, and any other character is a separator.

	(JSONataIntegerPicture on: '#,##0') format: 1234567 ""'1,234,567'"".
	(JSONataIntegerPicture on: '001;o') format: 2 ""'002nd'"".

A separator that comes at regular distances is repeated as long as there are digits: `period` is that distance, or nil. `separators` holds the position of each separator, counted in digits from the right, and its character.
"
Class {
	#name : 'JSONataDecimalPicture',
	#superclass : 'JSONataIntegerPicture',
	#instVars : [
		'zeroCode',
		'mandatoryDigits',
		'optionalDigits',
		'separators',
		'period',
		'isOrdinal'
	],
	#classVars : [
		'Zeros'
	],
	#category : 'JSONata-Dates',
	#package : 'JSONata',
	#tag : 'Dates'
}

{ #category : 'instance creation' }
JSONataDecimalPicture class >> digits: aString isOrdinal: aBoolean [
	"Without any digit, the string is no decimal picture."

	| picture |
	picture := self new setDigits: aString isOrdinal: aBoolean.
	^ picture mandatoryDigits = 0
		  ifTrue: [ JSONataSequencePicture new token: aString ]
		  ifFalse: [ picture ]
]

{ #category : 'class initialization' }
JSONataDecimalPicture class >> initialize [

	<script>
	Zeros := #( 16r30 16r0660 16r06F0 16r07C0 16r0966 16r09E6 16r0A66 16r0AE6 16r0B66 16r0BE6 16r0C66 16r0CE6 16r0D66 16r0DE6 16r0E50
	            16r0ED0 16r0F20 16r1040 16r1090 16r17E0 16r1810 16r1946 16r19D0 16r1A80 16r1A90 16r1B50 16r1BB0 16r1C40 16r1C50
	            16rA620 16rA8D0 16rA900 16rA9D0 16rA9F0 16rAA50 16rABF0 16rFF10 )
]

{ #category : 'accessing' }
JSONataDecimalPicture class >> zeroOf: aCharacter [
	"Answer the code of the zero that belongs to a digit of any script, or nil if the character is not a digit."

	| code |
	code := aCharacter asInteger.
	^ Zeros detect: [ :zero | code between: zero and: zero + 9 ] ifNone: [ nil ]
]

{ #category : 'accessing' }
JSONataDecimalPicture >> digitCount [

	^ mandatoryDigits + optionalDigits
]

{ #category : 'accessing' }
JSONataDecimalPicture >> digitFor: aCharacter [
	"Answer the digit of my script for a digit of ASCII."

	^ (aCharacter asInteger - 48 + zeroCode) asCharacter
]

{ #category : 'reading' }
JSONataDecimalPicture >> endsIn: aReader from: anInteger width: aWidth [

	| end |
	(aWidth isNil and: [ isOrdinal not ]) ifTrue: [ ^ aReader endsOf: JSONataDateReader digits from: anInteger ].
	end := aReader endOf: JSONataDateReader digits from: anInteger width: aWidth.
	end ifNil: [ ^ #(  ) ].
	isOrdinal ifFalse: [ ^ { end } ].
	^ (#( 'TH' 'ST' 'ND' 'RD' ) anySatisfy: [ :suffix | aReader has: suffix at: end ])
		  ifTrue: [ { (end + 2) } ]
		  ifFalse: [ #(  ) ]
]

{ #category : 'initialization' }
JSONataDecimalPicture >> findPeriod [
	"Answer the distance at which one and the same separator comes back, or nil."

	| distance places |
	separators ifEmpty: [ ^ nil ].
	(separators allSatisfy: [ :separator | separator value = separators first value ]) ifFalse: [ ^ nil ].
	places := separators collect: [ :separator | separator key ] as: Set.
	distance := places inject: 0 into: [ :divisor :place | divisor gcd: place ].
	distance = 0 ifTrue: [ ^ nil ].
	^ ((1 to: separators size) allSatisfy: [ :index | places includes: index * distance ]) ifTrue: [ distance ]
]

{ #category : 'testing' }
JSONataDecimalPicture >> isDecimal [

	^ true
]

{ #category : 'accessing' }
JSONataDecimalPicture >> isDigit: aCharacter [

	^ aCharacter asInteger between: zeroCode and: zeroCode + 9
]

{ #category : 'accessing' }
JSONataDecimalPicture >> mandatoryDigits [

	^ mandatoryDigits
]

{ #category : 'accessing' }
JSONataDecimalPicture >> mandatoryDigits: anInteger [

	mandatoryDigits := anInteger
]

{ #category : 'reading' }
JSONataDecimalPicture >> parse: aString [

	| digits characters |
	digits := isOrdinal
		          ifTrue: [ aString allButLast: (2 min: aString size) ]
		          ifFalse: [ aString ].
	characters := separators collect: [ :separator | separator value ] as: Set.
	characters ifNotEmpty: [ digits := digits reject: [ :character | characters includes: character ] ].
	zeroCode = 48 ifFalse: [
			digits := digits collect: [ :character |
					          (self isDigit: character)
						          ifTrue: [ (character asInteger - zeroCode + 48) asCharacter ]
						          ifFalse: [ character ] ] ].
	^ JSONataNumbers leadingIntegerOf: digits
]

{ #category : 'accessing' }
JSONataDecimalPicture >> period [

	^ period
]

{ #category : 'formatting' }
JSONataDecimalPicture >> separate: aString [
	"Each separator has one place. In a number that is too short for it, it comes first: this is what the reference does."

	^ separators reverse inject: aString into: [ :text :separator |
			  | index |
			  index := text size - separator key.
			  index < 0
				  ifTrue: [ separator value asString , (text last: (index negated min: text size)) ]
				  ifFalse: [ (text first: index) , separator value asString , (text allButFirst: index) ] ]
]

{ #category : 'formatting' }
JSONataDecimalPicture >> separateRegularly: aString [

	^ String streamContents: [ :stream |
			  aString withIndexDo: [ :digit :index |
					  stream nextPut: digit.
					  (index < aString size and: [ aString size - index \\ period = 0 ]) ifTrue: [ stream nextPut: self separator ] ] ]
]

{ #category : 'accessing' }
JSONataDecimalPicture >> separator [
	"Answer the character that comes back at regular distances."

	^ separators first value
]

{ #category : 'initialization' }
JSONataDecimalPicture >> setDigits: aString isOrdinal: aBoolean [

	| position |
	isOrdinal := aBoolean.
	mandatoryDigits := 0.
	optionalDigits := 0.
	separators := OrderedCollection new.
	position := 0.
	aString reverseDo: [ :character |
			(self class zeroOf: character)
				ifNotNil: [ :zero |
						zeroCode ifNil: [ zeroCode := zero ].
						zero = zeroCode ifFalse: [ ^ (JSONataError code: 'D3131') signal ].
						mandatoryDigits := mandatoryDigits + 1.
						position := position + 1 ]
				ifNil: [
						character == $#
							ifTrue: [
									optionalDigits := optionalDigits + 1.
									position := position + 1 ]
							ifFalse: [ separators add: position -> character ] ] ].
	period := self findPeriod
]

{ #category : 'formatting' }
JSONataDecimalPicture >> suffixFor: aString [

	(aString size > 1 and: [ (aString at: aString size - 1) = $1 ]) ifTrue: [ ^ 'th' ].
	^ (Dictionary newFromPairs: #( $1 'st' $2 'nd' $3 'rd' )) at: aString last ifAbsent: [ 'th' ]
]

{ #category : 'formatting' }
JSONataDecimalPicture >> textFor: aNumber [

	| text |
	text := (JSONataNumbers wholeDigitsOf: aNumber) padLeftTo: mandatoryDigits with: $0.
	zeroCode = 48 ifFalse: [ text := text collect: [ :digit | self digitFor: digit ] as: WideString ].
	text := period ifNil: [ self separate: text ] ifNotNil: [ self separateRegularly: text ].
	^ isOrdinal
		  ifTrue: [ text , (self suffixFor: text) ]
		  ifFalse: [ text ]
]
