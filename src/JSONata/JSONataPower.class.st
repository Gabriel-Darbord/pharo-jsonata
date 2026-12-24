"
I raise a positive number to a power. `Float>>raisedTo:` goes through a logarithm and loses the last digits. I work with integers instead, so that the result is the double nearest to the exact power:

- the whole part of the exponent needs multiplications only;
- each bit of its fraction needs one more square root of the base.

	JSONataPower raise: 2 to: 0.5 >>> 2 sqrt

My value is the mantissa, which has about 192 bits, multiplied by a power of two.
"
Class {
	#name : 'JSONataPower',
	#superclass : 'Object',
	#instVars : [
		'mantissa',
		'exponent'
	],
	#classVars : [
		'Precision'
	],
	#category : 'JSONata-Values',
	#package : 'JSONata',
	#tag : 'Values'
}

{ #category : 'class initialization' }
JSONataPower class >> initialize [

	Precision := 192
]

{ #category : 'instance creation' }
JSONataPower class >> mantissa: anInteger exponent: anotherInteger [

	^ self new setMantissa: anInteger exponent: anotherInteger
]

{ #category : 'instance creation' }
JSONataPower class >> of: aNumber [

	| fraction |
	fraction := JSONataNumbers exact: aNumber.
	^ self mantissa: (fraction numerator bitShift: Precision) // fraction denominator exponent: Precision negated
]

{ #category : 'computing' }
JSONataPower class >> raise: aNumber to: anotherNumber [
	"Answer the power of a positive number, zero or infinity when it does not fit in a double."

	| result root fraction |
	result := (self of: aNumber) raisedToInteger: anotherNumber abs truncated.
	fraction := (JSONataNumbers exact: anotherNumber abs) fractionPart.
	root := self of: aNumber.
	[ fraction isZero ] whileFalse: [
			root := root sqrt.
			fraction := fraction * 2.
			fraction >= 1 ifTrue: [
					result := result * root.
					fraction := fraction - 1 ] ].
	^ (anotherNumber < 0
		   ifTrue: [ result reciprocal ]
		   ifFalse: [ result ]) asFloat
]

{ #category : 'arithmetic' }
JSONataPower >> * aPower [

	^ self class mantissa: mantissa * aPower mantissa exponent: exponent + aPower exponent
]

{ #category : 'converting' }
JSONataPower >> asFloat [

	exponent + Precision > 1100 ifTrue: [ ^ Float infinity ].
	exponent + Precision < -1200 ifTrue: [ ^ 0.0 ].
	^ (mantissa * (2 raisedTo: exponent)) asFloat
]

{ #category : 'accessing' }
JSONataPower >> exponent [

	^ exponent
]

{ #category : 'accessing' }
JSONataPower >> mantissa [

	^ mantissa
]

{ #category : 'arithmetic' }
JSONataPower >> raisedToInteger: anInteger [
	"The exponent of a double can have a thousand bits: the exponent of my value then grows with it, but not my mantissa."

	| result square rest |
	result := self class mantissa: 1 exponent: 0.
	square := self.
	rest := anInteger.
	[ rest = 0 ] whileFalse: [
			rest odd ifTrue: [ result := result * square ].
			square := square * square.
			rest := rest // 2 ].
	^ result
]

{ #category : 'arithmetic' }
JSONataPower >> reciprocal [

	^ self class mantissa: (1 bitShift: Precision * 2) // mantissa exponent: (Precision * 2) negated - exponent
]

{ #category : 'initialization' }
JSONataPower >> setMantissa: anInteger exponent: anotherInteger [
	"Keep the most significant bits only."

	| excess |
	excess := anInteger highBit - Precision.
	mantissa := anInteger bitShift: excess negated.
	exponent := anotherInteger + excess
]

{ #category : 'arithmetic' }
JSONataPower >> sqrt [
	"The exponent has to be even."

	| shift |
	shift := exponent odd
		         ifTrue: [ Precision + 1 ]
		         ifFalse: [ Precision ].
	^ self class mantissa: (mantissa bitShift: shift) sqrtFloor exponent: exponent - shift // 2
]
