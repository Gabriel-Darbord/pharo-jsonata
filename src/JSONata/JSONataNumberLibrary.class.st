"
I implement the functions on numbers, such as `$round` and `$power`, and the aggregates, such as `$sum`.

	(JSONata evaluate: '$round($average([1, 2, 4]), 2)' on: nil) >>> 2.33

A result that is not finite, such as the one of `$max` for 1/0, is an infinite Float. It is refused as soon as it is used.
"
Class {
	#name : 'JSONataNumberLibrary',
	#superclass : 'JSONataLibrary',
	#category : 'JSONata-Libraries',
	#package : 'JSONata',
	#tag : 'Libraries'
}

{ #category : 'numbers' }
JSONataNumberLibrary >> abs: aNumber [

	<jsonata: 'abs' signature: '<n-:n>'>
	aNumber == Undefined ifTrue: [ ^ Undefined ].
	^ JSONataNumbers normalize: aNumber abs
]

{ #category : 'aggregates' }
JSONataNumberLibrary >> average: anArray [

	<jsonata: 'average' signature: '<a<n>:n>'>
	(anArray == Undefined or: [ anArray isEmpty ]) ifTrue: [ ^ Undefined ].
	^ JSONataNumbers normalize: (JSONataNumbers divide: (self sum: anArray) by: anArray size)
]

{ #category : 'numbers' }
JSONataNumberLibrary >> ceil: aNumber [

	<jsonata: 'ceil' signature: '<n-:n>'>
	^ self whole: aNumber with: [ :number | number ceiling ]
]

{ #category : 'aggregates' }
JSONataNumberLibrary >> count: anArray [

	<jsonata: 'count' signature: '<a:n>'>
	^ anArray == Undefined
		  ifTrue: [ 0 ]
		  ifFalse: [ anArray size ]
]

{ #category : 'private' }
JSONataNumberLibrary >> extremeOf: anArray sign: anInteger [
	"Zero is above minus zero."

	| result |
	(anArray == Undefined or: [ anArray isEmpty ]) ifTrue: [ ^ Undefined ].
	self evaluation spend: anArray size.
	result := anArray first.
	anArray do: [ :number |
			(JSONataNumbers isNaN: number) ifTrue: [ ^ number ].
			(JSONataNumbers compare: number with: result) = anInteger ifTrue: [ result := number ] ].
	result isZero ifFalse: [ ^ result ].
	^ anArray
		  detect: [ :number | number isZero and: [ (JSONataNumbers isNegativeZero: number) == (anInteger < 0) ] ]
		  ifNone: [ result ]
]

{ #category : 'numbers' }
JSONataNumberLibrary >> floor: aNumber [

	<jsonata: 'floor' signature: '<n-:n>'>
	^ self whole: aNumber with: [ :number | number floor ]
]

{ #category : 'converting' }
JSONataNumberLibrary >> formatBase: aNumber radix: anotherNumber [

	<jsonata: 'formatBase' signature: '<n-n?:s>'>
	| radix |
	aNumber == Undefined ifTrue: [ ^ Undefined ].
	radix := anotherNumber == Undefined
		         ifTrue: [ 10 ]
		         ifFalse: [ JSONataNumbers roundHalfToEven: anotherNumber ].
	(radix between: 2 and: 36) ifFalse: [ ^ self error: 'D3100' value: radix index: 2 ].
	^ JSONataNumbers print: (JSONataNumbers roundHalfToEven: aNumber) radix: radix
]

{ #category : 'converting' }
JSONataNumberLibrary >> formatNumber: aNumber picture: aString options: aDictionary [

	<jsonata: 'formatNumber' signature: '<n-so?:s>'>
	aNumber == Undefined ifTrue: [ ^ Undefined ].
	aString == Undefined ifTrue: [ ^ self error: 'T0410' value: aString index: 2 ].
	^ (JSONataNumberPicture on: aString options: aDictionary) format: aNumber
]

{ #category : 'aggregates' }
JSONataNumberLibrary >> max: anArray [

	<jsonata: 'max' signature: '<a<n>:n>'>
	^ self extremeOf: anArray sign: 1
]

{ #category : 'aggregates' }
JSONataNumberLibrary >> min: anArray [

	<jsonata: 'min' signature: '<a<n>:n>'>
	^ self extremeOf: anArray sign: -1
]

{ #category : 'converting' }
JSONataNumberLibrary >> number: anObject [

	<jsonata: 'number' signature: '<(nsb)-:n>'>
	| result |
	anObject == Undefined ifTrue: [ ^ Undefined ].
	anObject isNumber ifTrue: [ ^ anObject ].
	anObject == true ifTrue: [ ^ 1 ].
	anObject == false ifTrue: [ ^ 0 ].
	result := (JSONataNumbers isDecimal: anObject)
		          ifTrue: [ JSONataNumbers parse: anObject ]
		          ifFalse: [ JSONataNumbers parsePrefixed: anObject ].
	(result isNil or: [ result isFloat and: [ result isInfinite ] ]) ifTrue: [ ^ self error: 'D3030' value: anObject index: 1 ].
	^ result
]

{ #category : 'numbers' }
JSONataNumberLibrary >> power: aNumber to: anotherNumber [

	<jsonata: 'power' signature: '<n-n:n>'>
	| result |
	aNumber == Undefined ifTrue: [ ^ Undefined ].
	result := anotherNumber == Undefined
		          ifTrue: [ Float nan ]
		          ifFalse: [ JSONataNumbers raise: aNumber to: anotherNumber ].
	(JSONataNumbers isFinite: result) ifTrue: [ ^ result ].
	^ (JSONataError code: 'D3061')
		  value: aNumber;
		  index: 1;
		  insertAt: 'exp' put: anotherNumber;
		  signal
]

{ #category : 'numbers' }
JSONataNumberLibrary >> random [

	<jsonata: 'random' signature: '<:n>'>
	^ self evaluation random next
]

{ #category : 'numbers' }
JSONataNumberLibrary >> round: aNumber to: anInteger [

	<jsonata: 'round' signature: '<n-n?:n>'>
	aNumber == Undefined ifTrue: [ ^ Undefined ].
	^ JSONataNumbers round: aNumber to: anInteger
]

{ #category : 'numbers' }
JSONataNumberLibrary >> sqrt: aNumber [

	<jsonata: 'sqrt' signature: '<n-:n>'>
	aNumber == Undefined ifTrue: [ ^ Undefined ].
	aNumber < 0 ifTrue: [ ^ self error: 'D3060' value: aNumber index: 1 ].
	^ JSONataNumbers normalize: aNumber asFloat sqrt
]

{ #category : 'aggregates' }
JSONataNumberLibrary >> sum: anArray [

	<jsonata: 'sum' signature: '<a<n>:n>'>
	anArray == Undefined ifTrue: [ ^ Undefined ].
	self evaluation spend: anArray size.
	^ JSONataNumbers sum: anArray
]

{ #category : 'private' }
JSONataNumberLibrary >> whole: aNumber with: aBlock [

	| whole |
	aNumber == Undefined ifTrue: [ ^ Undefined ].
	(JSONataNumbers isFinite: aNumber) ifFalse: [ ^ aNumber ].
	whole := aBlock value: aNumber.
	^ whole = 0
		  ifTrue: [ JSONataNumbers zeroWithSignOf: aNumber ]
		  ifFalse: [ JSONataNumbers normalize: whole ]
]
