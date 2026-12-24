"
I know how JavaScript reads, keeps and writes a number, on my class side.

Every number of JSONata is a 64-bit float. Pharo has integers as well, so I give a number one form: an Integer when it is whole and its absolute value is at most 2 raisedTo: 53, a Float otherwise. The results of all operations have that form.

```smalltalk
JSONataNumbers normalize: 3.0.	""3""
JSONataNumbers normalize: 1/3.	""0.3333333333333333""
JSONataNumbers print: 1.0e21.	""'1e+21'""
JSONataNumbers parse: '1.50'	""1.5""
```
"
Class {
	#name : 'JSONataNumbers',
	#superclass : 'Object',
	#classVars : [
		'MaxSafeInteger'
	],
	#category : 'JSONata-Values',
	#package : 'JSONata',
	#tag : 'Values'
}

{ #category : 'converting' }
JSONataNumbers class >> comparable: aNumber [
	"Answer a number that Pharo compares as JavaScript compares the original: a fraction and a long integer are rounded to a double."

	^ aNumber isFloat
		  ifTrue: [ aNumber ]
		  ifFalse: [ self normalize: aNumber ]
]

{ #category : 'comparing' }
JSONataNumbers class >> compare: aNumber with: anotherNumber [
	"Answer -1, 0 or 1. What is not a number goes after the others."

	| first second |
	first := self comparable: aNumber.
	second := self comparable: anotherNumber.
	first = second ifTrue: [ ^ 0 ].
	^ first < second
		  ifTrue: [ -1 ]
		  ifFalse: [ 1 ]
]

{ #category : 'converting' }
JSONataNumbers class >> digits: aString exponent: anInteger negative: aBoolean [
	"Answer the double nearest to these digits, multiplied by a power of ten. After 800 digits, it only matters whether one is not zero."

	| digits exponent value |
	digits := aString trimLeft: [ :digit | digit == $0 ].
	(digits isEmpty or: [ digits size + anInteger < -330 ]) ifTrue: [
			^ aBoolean
				  ifTrue: [ Float negativeZero ]
				  ifFalse: [ 0 ] ].
	exponent := anInteger.
	digits size > 800 ifTrue: [
			| rest |
			rest := digits allButFirst: 800.
			exponent := exponent + rest size - 1.
			digits := (digits first: 800) , ((rest allSatisfy: [ :digit | digit == $0 ])
				           ifTrue: [ '0' ]
				           ifFalse: [ '1' ]) ].
	digits size + exponent > 310 ifTrue: [
			^ aBoolean
				  ifTrue: [ Float negativeInfinity ]
				  ifFalse: [ Float infinity ] ].
	value := digits asInteger * (10 raisedTo: exponent).
	^ self normalize: (aBoolean
			   ifTrue: [ value negated ]
			   ifFalse: [ value ])
]

{ #category : 'private - reading' }
JSONataNumbers class >> digitsFrom: aStream [

	^ String streamContents: [ :digits |
		  [ aStream atEnd not and: [ aStream peek between: $0 and: $9 ] ] whileTrue: [ digits nextPut: aStream next ] ]
]

{ #category : 'converting' }
JSONataNumbers class >> digitsOf: aNumber do: aBlock [
	"Give the block the shortest digits that name this positive number and no other, and how many of them stand before the decimal point: a negative count tells the zeros that follow the point."

	| text exponentIndex mantissa pointIndex whole exponent digits leading pointPosition |
	aNumber = 0 ifTrue: [ ^ aBlock value: '0' value: 1 ].
	text := aNumber printString.
	exponentIndex := text indexOf: $e.
	exponent := exponentIndex = 0
		            ifTrue: [ 0 ]
		            ifFalse: [ (text allButFirst: exponentIndex) asInteger ].
	mantissa := exponentIndex = 0
		            ifTrue: [ text ]
		            ifFalse: [ text first: exponentIndex - 1 ].
	pointIndex := mantissa indexOf: $. ifAbsent: [ mantissa size + 1 ].
	whole := mantissa first: pointIndex - 1.
	digits := whole , (mantissa allButFirst: (pointIndex min: mantissa size)).
	leading := digits findFirst: [ :digit | digit ~~ $0 ].
	digits := (digits allButFirst: leading - 1) trimRight: [ :digit | digit == $0 ].
	pointPosition := whole size + exponent - leading + 1.
	^ aBlock value: (self evenDigits: digits point: pointPosition of: aNumber) value: pointPosition
]

{ #category : 'arithmetic' }
JSONataNumbers class >> divide: aNumber by: anotherNumber [
	"Dividing by zero does not fail: it answers an infinite number, or, for zero, what is not a number."

	(aNumber isInteger and: [ anotherNumber isInteger and: [ anotherNumber ~= 0 and: [ aNumber \\ anotherNumber = 0 ] ] ]) ifTrue: [
			^ aNumber = 0
				  ifTrue: [ self zeroWithSignOf: anotherNumber ]
				  ifFalse: [ aNumber // anotherNumber ] ].
	anotherNumber isZero ifFalse: [ ^ aNumber asFloat / anotherNumber asFloat ].
	aNumber isZero ifTrue: [ ^ Float nan ].
	^ aNumber > 0 == (self isNegativeZero: anotherNumber)
		  ifTrue: [ Float negativeInfinity ]
		  ifFalse: [ Float infinity ]
]

{ #category : 'private - printing' }
JSONataNumbers class >> evenDigits: digits point: anInteger of: aNumber [
	"The number can lie exactly between two texts that are both the shortest. Pharo takes the greater one, and JavaScript the even one. Only a float with nearly all of its digits can be in this case. The even text does not name a power of two when the doubles below it are too close."

	| lower unit |
	(aNumber isFloat and: [ digits size >= 15 and: [ digits last digitValue odd ] ]) ifFalse: [ ^ digits ].
	lower := digits asInteger - 1.
	unit := 10 raisedTo: anInteger - digits size.
	^ ((self exact: aNumber) = (lower + (1 / 2) * unit) and: [ (lower * unit) asFloat = aNumber ])
		  ifTrue: [ lower printString ]
		  ifFalse: [ digits ]
]

{ #category : 'converting' }
JSONataNumbers class >> exact: aNumber [
	"Answer the value of a finite number as an integer or a fraction."

	^ aNumber isFloat
		  ifTrue: [ aNumber asTrueFraction ]
		  ifFalse: [ aNumber ]
]

{ #category : 'private - reading' }
JSONataNumbers class >> exponentFrom: aStream [
	"An exponent that does not fit in eight digits gives zero or infinity, whatever it is."

	| negative digits exponent |
	negative := aStream peekFor: $-.
	negative ifFalse: [ aStream peekFor: $+ ].
	digits := (self digitsFrom: aStream) trimLeft: [ :digit | digit == $0 ].
	exponent := digits size > 8
		            ifTrue: [ 99999999 ]
		            ifFalse: [ digits ifEmpty: [ 0 ] ifNotEmpty: [ digits asInteger ] ].
	^ negative
		  ifTrue: [ exponent negated ]
		  ifFalse: [ exponent ]
]

{ #category : 'class initialization' }
JSONataNumbers class >> initialize [

	MaxSafeInteger := 2 raisedTo: 53
]

{ #category : 'arithmetic' }
JSONataNumbers class >> integerNearestTo: aFraction [
	"A half goes to the even neighbour."

	| floor rest |
	floor := aFraction floor.
	rest := aFraction - floor.
	^ (rest > (1 / 2) or: [ rest = (1 / 2) and: [ floor odd ] ])
		  ifTrue: [ floor + 1 ]
		  ifFalse: [ floor ]
]

{ #category : 'private - reading' }
JSONataNumbers class >> is: aCharacter digitIn: radix [

	^ aCharacter asInteger < 128 and: [ aCharacter asUppercase digitValue between: 0 and: radix - 1 ]
]

{ #category : 'reading' }
JSONataNumbers class >> isDecimal: aString [
	"Answer whether the whole string is a decimal number as JSON writes it, extra zeros allowed."

	| input digits |
	input := aString readStream.
	digits := [ (self digitsFrom: input) isNotEmpty ].
	input peekFor: $-.
	digits value ifFalse: [ ^ false ].
	((input peekFor: $.) and: [ digits value not ]) ifTrue: [ ^ false ].
	((input peekFor: $e) or: [ input peekFor: $E ]) ifTrue: [
			(input peekFor: $+) ifFalse: [ input peekFor: $- ].
			digits value ifFalse: [ ^ false ] ].
	^ input atEnd
]

{ #category : 'testing' }
JSONataNumbers class >> isFinite: aNumber [

	^ aNumber isFloat not or: [ aNumber isFinite ]
]

{ #category : 'testing' }
JSONataNumbers class >> isNaN: aNumber [

	^ aNumber isFloat and: [ aNumber isNaN ]
]

{ #category : 'arithmetic' }
JSONataNumbers class >> isNegativeZero: aNumber [

	^ aNumber isFloat and: [ aNumber isZero and: [ aNumber asIEEE64BitWord ~= 0 ] ]
]

{ #category : 'testing' }
JSONataNumbers class >> isNumeric: anObject [
	"Answer whether the value is a number that can be used. An infinite one is an error, and what is not a number, such as 0/0, is not one."

	anObject isNumber ifFalse: [ ^ false ].
	anObject isFloat ifFalse: [ ^ true ].
	anObject isNaN ifTrue: [ ^ false ].
	anObject isInfinite ifFalse: [ ^ true ].
	^ (JSONataError code: 'D1001')
		  value: anObject;
		  signal
]

{ #category : 'testing' }
JSONataNumbers class >> isWhole: aNumber [
	"Answer whether JavaScript takes the number for an integer."

	aNumber isInteger ifTrue: [ ^ true ].
	^ (self isFinite: aNumber) and: [ aNumber fractionPart = 0 ]
]

{ #category : 'reading' }
JSONataNumbers class >> leadingIntegerOf: aString [
	"Answer the whole number at the beginning of the string, whatever follows it, or NaN if there is none. It may be hexadecimal: 0x1F."

	| text negative radix end value |
	text := aString trimLeft.
	negative := text beginsWith: '-'.
	(negative or: [ text beginsWith: '+' ]) ifTrue: [ text := text allButFirst ].
	radix := 10.
	(text size > 1 and: [ text first == $0 and: [ 'xX' includes: text second ] ]) ifTrue: [
			radix := 16.
			text := text allButFirst: 2 ].
	end := text findFirst: [ :character | (self is: character digitIn: radix) not ].
	end = 0 ifFalse: [ text := text first: end - 1 ].
	text ifEmpty: [ ^ Float nan ].
	value := radix = 10
		         ifTrue: [ self digits: text exponent: 0 negative: false ]
		         ifFalse: [ self normalize: (Integer readFrom: text asUppercase base: radix) ].
	^ negative
		  ifTrue: [ self negate: value ]
		  ifFalse: [ value ]
]

{ #category : 'private - reading' }
JSONataNumbers class >> looksPrefixed: aString [
	"The same test as /^(0[xX][0-9A-Fa-f]+)|(0[oO][0-7]+)|(0[bB][0-1]+)$/, whose alternatives are not all anchored."

	| lower lastDigit |
	lower := aString asLowercase.
	((lower beginsWith: '0x') and: [ lower size > 2 and: [ self is: (lower at: 3) digitIn: 16 ] ]) ifTrue: [ ^ true ].
	1 to: lower size - 2 do: [ :index |
			((lower at: index) == $0 and: [ (lower at: index + 1) == $o and: [ self is: (lower at: index + 2) digitIn: 8 ] ]) ifTrue: [
				^ true ] ].
	lastDigit := lower findLast: [ :character | (self is: character digitIn: 2) not ].
	^ lastDigit > 1 and: [ lastDigit < lower size and: [ (lower at: lastDigit) == $b and: [ (lower at: lastDigit - 1) == $0 ] ] ]
]

{ #category : 'arithmetic' }
JSONataNumbers class >> multiply: aNumber by: anotherNumber [
	"Integers lose the sign of a zero."

	| product |
	product := aNumber * anotherNumber.
	^ product == 0
		  ifTrue: [ self zeroWithSignOf: aNumber + anotherNumber ]
		  ifFalse: [ product ]
]

{ #category : 'arithmetic' }
JSONataNumbers class >> negate: aNumber [

	aNumber isZero ifFalse: [ ^ aNumber negated ].
	^ (self isNegativeZero: aNumber)
		  ifTrue: [ 0 ]
		  ifFalse: [ Float negativeZero ]
]

{ #category : 'converting' }
JSONataNumbers class >> normalize: aNumber [
	"Answer the double that JavaScript would hold, as an Integer when it is whole and exact. Minus zero stays a Float, because no Integer tells it from zero."

	| float |
	(aNumber isInteger and: [ aNumber between: MaxSafeInteger negated and: MaxSafeInteger ]) ifTrue: [ ^ aNumber ].
	float := aNumber asFloat.
	(float abs <= MaxSafeInteger and: [ float fractionPart = 0.0 ]) ifFalse: [ ^ float ].
	^ (self isNegativeZero: float)
		  ifTrue: [ float ]
		  ifFalse: [ float truncated ]
]

{ #category : 'converting' }
JSONataNumbers class >> parse: aString [
	"Read a decimal number, with an optional sign, fraction and exponent. Answer the nearest double: infinity when the number is too large."

	| input negative whole fraction exponent |
	input := aString readStream.
	negative := input peekFor: $-.
	whole := self digitsFrom: input.
	fraction := (input peekFor: $.)
		            ifTrue: [ self digitsFrom: input ]
		            ifFalse: [ '' ].
	exponent := ((input peekFor: $e) or: [ input peekFor: $E ])
		            ifTrue: [ self exponentFrom: input ]
		            ifFalse: [ 0 ].
	^ self digits: whole , fraction exponent: exponent - fraction size negative: negative
]

{ #category : 'reading' }
JSONataNumbers class >> parsePrefixed: aString [
	"Read a hexadecimal, octal or binary number, such as 0x1F. Answer nil if the string does not look like one. The reference does not look at the whole string: some strings that are not numbers are then read as NaN."

	| text radix digits |
	(self looksPrefixed: aString) ifFalse: [ ^ nil ].
	text := aString trimBoth.
	(text size > 2 and: [ text first == $0 ]) ifFalse: [ ^ Float nan ].
	radix := (Dictionary newFromPairs: #( $x 16 $o 8 $b 2 )) at: text second asLowercase ifAbsent: [ ^ Float nan ].
	digits := text allButFirst: 2.
	(digits allSatisfy: [ :digit | self is: digit digitIn: radix ]) ifFalse: [ ^ Float nan ].
	^ self normalize: (Integer readFrom: digits asUppercase base: radix)
]

{ #category : 'converting' }
JSONataNumbers class >> print: aNumber [
	"Answer the text that JavaScript gives a number."

	^ String streamContents: [ :stream | self print: aNumber on: stream ]
]

{ #category : 'converting' }
JSONataNumbers class >> print: aNumber on: aStream [

	| number |
	number := self normalize: aNumber.
	number isInteger ifTrue: [ ^ aStream print: number ].
	number isNaN ifTrue: [ ^ aStream nextPutAll: 'NaN' ].
	number < 0 ifTrue: [ aStream nextPut: $- ].
	number isInfinite ifTrue: [ ^ aStream nextPutAll: 'Infinity' ].
	self digitsOf: number abs do: [ :digits :pointPosition | self printDigits: digits point: pointPosition on: aStream ]
]

{ #category : 'printing' }
JSONataNumbers class >> print: aNumber radix: anInteger [
	"Answer the text of a whole number. JavaScript computes the digits with doubles. It writes zeros at the end, as long as the number without the next digit is still 2 raisedTo: 53 or more. Above that, only the digit before the zeros can lose something."

	| zeros number digit whole |
	(anInteger = 10 or: [ (self isFinite: aNumber) not ]) ifTrue: [ ^ self print: aNumber ].
	zeros := 0.
	number := aNumber abs asFloat.
	[ number / anInteger >= MaxSafeInteger ] whileTrue: [
			number := number / anInteger.
			zeros := zeros + 1 ].
	digit := (self exact: number) \\ anInteger.
	whole := (number - digit asFloat / anInteger) truncated * anInteger + digit truncated.
	^ String streamContents: [ :stream |
			  aNumber < 0 ifTrue: [ stream nextPut: $- ].
			  stream << (whole printStringBase: anInteger) asLowercase.
			  zeros timesRepeat: [ stream nextPut: $0 ] ]
]

{ #category : 'private - printing' }
JSONataNumbers class >> printDigits: digits exponent: exponent on: aStream [

	aStream nextPut: digits first.
	digits size > 1 ifTrue: [ aStream << '.' << digits allButFirst ].
	aStream << (exponent < 0
		 ifTrue: [ 'e-' ]
		 ifFalse: [ 'e+' ]).
	aStream print: exponent abs
]

{ #category : 'private - printing' }
JSONataNumbers class >> printDigits: digits point: position on: aStream [
	"JavaScript uses an exponent below 1e-6 and from 1e21."

	position > 21 | (position < -5) ifTrue: [ ^ self printDigits: digits exponent: position - 1 on: aStream ].
	position <= 0 ifTrue: [
			aStream << '0.'.
			position negated timesRepeat: [ aStream nextPut: $0 ].
			^ aStream << digits ].
	digits size <= position ifTrue: [
			aStream << digits.
			^ position - digits size timesRepeat: [ aStream nextPut: $0 ] ].
	aStream << (digits first: position) << '.' << (digits allButFirst: position)
]

{ #category : 'arithmetic' }
JSONataNumbers class >> raise: aNumber to: anotherNumber [
	"Answer what `Math.pow` answers, which is not a finite number when there is no real result."

	| base exponent power isOdd |
	base := self normalize: aNumber.
	exponent := self normalize: anotherNumber.
	exponent isZero ifTrue: [ ^ 1 ].
	(self isNaN: exponent) | (self isNaN: base) ifTrue: [ ^ Float nan ].
	(self isFinite: exponent) ifFalse: [
			base abs = 1 ifTrue: [ ^ Float nan ].
			^ base abs > 1 == (exponent > 0)
				  ifTrue: [ Float infinity ]
				  ifFalse: [ 0 ] ].
	(base < 0 and: [ self isWhole: exponent ]) | (base >= 0) ifFalse: [ ^ Float nan ].
	isOdd := exponent isInteger and: [ exponent odd ].
	power := (base isZero or: [ base isFloat and: [ base isInfinite ] ])
		         ifTrue: [
				         base isZero == (exponent < 0)
					         ifTrue: [ Float infinity ]
					         ifFalse: [ 0 ] ]
		         ifFalse: [ self normalize: (JSONataPower raise: base abs to: exponent) ].
	^ (isOdd and: [ base < 0 or: [ self isNegativeZero: base ] ])
		  ifTrue: [ self negate: power ]
		  ifFalse: [ power ]
]

{ #category : 'arithmetic' }
JSONataNumbers class >> remainderOf: aNumber by: anotherNumber [
	"The remainder has the sign of the first number. It is exact, whatever the size of the numbers."

	| remainder |
	anotherNumber isZero ifTrue: [ ^ Float nan ].
	remainder := (self exact: aNumber) rem: (self exact: anotherNumber).
	^ remainder = 0
		  ifTrue: [ self zeroWithSignOf: aNumber ]
		  ifFalse: [ remainder ]
]

{ #category : 'arithmetic' }
JSONataNumbers class >> round: aNumber to: anObject [
	"Round to that many decimal places, or to the nearest integer when there is no second number. A half goes to the even neighbour. It is the decimal text of the number that counts: 1.005 is just below a half in binary, and is taken for a half here."

	| shifted |
	(anObject == JSONataUndefined soleInstance or: [ anObject isZero or: [ self isNaN: anObject ] ]) ifTrue: [
		^ self roundHalfToEven: aNumber ].
	((self isFinite: aNumber) and: [ self isWhole: anObject ]) ifFalse: [ ^ Float nan ].
	shifted := self shift: aNumber by: anObject asInteger.
	(self isFinite: shifted) ifFalse: [ ^ Float nan ].
	^ self shift: (self roundHalfToEven: shifted) by: anObject asInteger negated
]

{ #category : 'arithmetic' }
JSONataNumbers class >> roundHalfToEven: aNumber [

	(aNumber isInteger or: [ (self isFinite: aNumber) not ]) ifTrue: [ ^ self comparable: aNumber ].
	^ self normalize: (self integerNearestTo: (self exact: aNumber))
]

{ #category : 'converting' }
JSONataNumbers class >> roundToFifteenDigits: aNumber [
	"Answer the number that `$string` writes. As in the reference, a number that is not whole gets the 15 most significant digits of this one, as `Number(value.toPrecision(15))` does. It hides the last digits that binary fractions add: 0.1 + 0.2 gives 0.3."

	| number power scaled |
	number := self normalize: aNumber.
	(self isWhole: number) ifTrue: [ ^ number ].
	self digitsOf: number abs do: [ :digits :pointPosition |
			digits size <= 15 ifTrue: [ ^ number ].
			power := pointPosition - 15 ].
	scaled := ((self exact: number abs) / (10 raisedTo: power) + (1 / 2)) floor.
	^ self normalize: scaled * (10 raisedTo: power) * number sign
]

{ #category : 'arithmetic' }
JSONataNumbers class >> shift: aNumber by: anInteger [
	"Multiply by a power of ten. The product is the double nearest to the decimal result."

	| number |
	number := self normalize: aNumber.
	number isZero ifTrue: [ ^ 0 ].
	self
		digitsOf: number abs
		do: [ :digits :pointPosition | ^ self digits: digits exponent: pointPosition - digits size + anInteger negative: number < 0 ]
]

{ #category : 'arithmetic' }
JSONataNumbers class >> sum: aCollection [
	"Add from left to right and round after each addition, as JavaScript does."

	^ aCollection inject: 0 into: [ :total :number | self normalize: total + (self comparable: number) ]
]

{ #category : 'converting' }
JSONataNumbers class >> wholeDigitsOf: aNumber [
	"Answer a whole positive number as digits, without an exponent."

	(self isFinite: aNumber) ifFalse: [ ^ self print: aNumber ].
	^ self digitsOf: aNumber do: [ :digits :pointPosition | digits padRightTo: pointPosition with: $0 ]
]

{ #category : 'accessing' }
JSONataNumbers class >> zeroWithSignOf: aNumber [
	"Answer minus zero for a negative number and for minus zero itself, or zero. Dividing by it gives an infinite number of the same sign."

	^ (aNumber < 0 or: [ self isNegativeZero: aNumber ])
		  ifTrue: [ Float negativeZero ]
		  ifFalse: [ 0 ]
]
