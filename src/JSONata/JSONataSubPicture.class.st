"
I am one picture of a JSONataNumberPicture. I follow the sections 4.7.3 to 4.7.5 of XPath Functions and Operators 3.1, as the reference reads them.

- `prefix` and `suffix` are copied as they are, and `active` is what lies between them.
- The minimum and maximum numbers of digits, and the places of the grouping separators, come from `active`.
"
Class {
	#name : 'JSONataSubPicture',
	#superclass : 'Object',
	#instVars : [
		'picture',
		'text',
		'prefix',
		'suffix',
		'active',
		'mantissaPart',
		'exponentPart',
		'integerPart',
		'fractionPart',
		'scale',
		'integerGroups',
		'regularGroup',
		'fractionGroups',
		'minimumInteger',
		'minimumFraction',
		'maximumFraction',
		'minimumExponent'
	],
	#category : 'JSONata-Formats',
	#package : 'JSONata',
	#tag : 'Formats'
}

{ #category : 'instance creation' }
JSONataSubPicture class >> on: aString for: aPicture [

	^ self new setText: aString picture: aPicture
]

{ #category : 'private - analysing' }
JSONataSubPicture >> adjustSizes [
	"At least one digit is always written."

	(minimumInteger = 0 and: [ maximumFraction = 0 ]) ifTrue: [
			self hasExponent
				ifTrue: [ minimumFraction := maximumFraction := 1 ]
				ifFalse: [ minimumInteger := 1 ] ].
	(self hasExponent and: [ minimumInteger = 0 and: [ integerPart includes: (picture at: 'digit') ] ]) ifTrue: [
		minimumInteger := 1 ].
	(minimumInteger = 0 and: [ minimumFraction = 0 ]) ifTrue: [ minimumFraction := 1 ]
]

{ #category : 'analysing' }
JSONataSubPicture >> analyse [

	integerGroups := self groupsOf: integerPart with: [ :index | integerPart allButFirst: index - 1 ].
	regularGroup := self regularGroupOf: integerGroups.
	fractionGroups := self groupsOf: fractionPart with: [ :index | fractionPart first: (index - 1 min: fractionPart size) ].
	minimumInteger := scale := self countDigitsOf: integerPart.
	minimumFraction := self countDigitsOf: fractionPart.
	maximumFraction := fractionPart count: [ :each | picture isDigitOrOptional: each ].
	self adjustSizes.
	minimumExponent := self hasExponent
		                   ifTrue: [ self countDigitsOf: exponentPart ]
		                   ifFalse: [ 0 ]
]

{ #category : 'private - analysing' }
JSONataSubPicture >> countDigitsOf: aString [

	^ aString count: [ :each | picture isDigit: each ]
]

{ #category : 'formatting' }
JSONataSubPicture >> format: aNumber [

	| number |
	number := JSONataNumbers normalize: aNumber.
	(self has: 'percent')
		ifTrue: [ number := JSONataNumbers normalize: number * 100 ]
		ifFalse: [ (self has: 'per-mille') ifTrue: [ number := JSONataNumbers normalize: number * 1000 ] ].
	(JSONataNumbers isFinite: number) ifFalse: [ ^ prefix , (picture textAt: 'infinity') , suffix ].
	^ prefix , (JSONataNumbers
		   digitsOf: number abs
		   do: [ :digits :pointPosition |
		   self formatDecimal: digits asInteger * (10 raisedTo: pointPosition - digits size) point: pointPosition ]) , suffix
]

{ #category : 'private - formatting' }
JSONataSubPicture >> formatDecimal: aFraction point: pointPosition [
	"The digits are cut out of the decimal text of the number, not out of the double."

	| exponent digits unit |
	unit := 10 raisedTo: maximumFraction.
	minimumExponent = 0 ifTrue: [ ^ self write: (JSONataNumbers integerNearestTo: aFraction * unit) ].
	exponent := aFraction isZero
		            ifTrue: [ 0 ]
		            ifFalse: [ pointPosition - scale ].
	digits := JSONataNumbers integerNearestTo: aFraction / (10 raisedTo: exponent) * unit.
	digits >= ((10 raisedTo: scale) * unit) ifTrue: [
			digits := JSONataNumbers integerNearestTo: digits / 10.
			exponent := exponent + 1 ].
	^ (self write: digits) , (self writeExponent: exponent)
]

{ #category : 'private - formatting' }
JSONataSubPicture >> group: aString [

	| places |
	places := regularGroup > 0
		          ifTrue: [ (1 to: aString size - 1 // regularGroup) collect: [ :index | index * regularGroup ] ]
		          ifFalse: [ integerGroups select: [ :place | place < aString size ] ].
	^ String streamContents: [ :stream |
			  aString doWithIndex: [ :digit :index |
					  (index > 1 and: [ places includes: aString size - index + 1 ]) ifTrue: [
						  stream nextPut: (picture at: 'grouping-separator') ].
					  stream nextPut: digit ] ]
]

{ #category : 'private - formatting' }
JSONataSubPicture >> groupFraction: aString [
	"A place counts the separators written before it, and one after the last digit is written too, as in the reference."

	| result |
	result := aString.
	fractionGroups do: [ :place |
			| size |
			size := place min: result size.
			result := (result first: size) , (picture at: 'grouping-separator') asString , (result allButFirst: size) ].
	^ result
]

{ #category : 'private - analysing' }
JSONataSubPicture >> groupsOf: aString with: aBlock [
	"Answer how many digits lie between each grouping separator and the decimal point. The reference finds the first separator in the string, and the others in the integer part, even for a fraction."

	| groups index grouping |
	grouping := picture at: 'grouping-separator'.
	groups := OrderedCollection new.
	index := aString indexOf: grouping.
	[ index = 0 ] whileFalse: [
			groups add: ((aBlock value: index) count: [ :each | picture isDigitOrOptional: each ]).
			index := integerPart indexOf: grouping startingAt: index + 1 ].
	^ groups
]

{ #category : 'testing' }
JSONataSubPicture >> has: aName [
	"Answer whether the text with this role, such as the percent sign, is in the picture."

	^ text includesSubstring: (picture textAt: aName)
]

{ #category : 'testing' }
JSONataSubPicture >> hasExponent [

	^ exponentPart isNotNil
]

{ #category : 'private - validating' }
JSONataSubPicture >> hasGroupingNearPoint [

	| index grouping |
	index := text indexOf: (picture at: 'decimal-separator').
	index = 0 ifTrue: [ ^ false ].
	grouping := picture at: 'grouping-separator'.
	^ (text at: index - 1 ifAbsent: [ nil ]) == grouping or: [ (text at: index + 1 ifAbsent: [ nil ]) == grouping ]
]

{ #category : 'private - validating' }
JSONataSubPicture >> hasOptionalAfterDigit: aString [
	"The digits that are always written are next to the decimal point."

	| index |
	index := aString indexOf: (picture at: 'digit').
	^ index > 0 and: [ (aString first: index - 1) anySatisfy: [ :each | picture isDigit: each ] ]
]

{ #category : 'private - analysing' }
JSONataSubPicture >> regularGroupOf: groups [
	"Answer the size that all the groups have, or 0."

	| size |
	groups ifEmpty: [ ^ 0 ].
	size := groups inject: 0 into: [ :divisor :each | divisor gcd: each ].
	^ ((1 to: groups size) allSatisfy: [ :index | groups includes: index * size ])
		  ifTrue: [ size ]
		  ifFalse: [ 0 ]
]

{ #category : 'testing' }
JSONataSubPicture >> repeats: aName [

	| sign first |
	sign := picture textAt: aName.
	first := text indexOfSubCollection: sign.
	^ first > 0 and: [ (text indexOfSubCollection: sign startingAt: first + 1) > 0 ]
]

{ #category : 'validating' }
JSONataSubPicture >> rules [
	"Answer each error with the block that finds it."

	| grouping |
	grouping := picture at: 'grouping-separator'.
	^ {
		  ('D3081' -> [ (text occurrencesOf: (picture at: 'decimal-separator')) > 1 ]).
		  ('D3082' -> [ self repeats: 'percent' ]).
		  ('D3083' -> [ self repeats: 'per-mille' ]).
		  ('D3084' -> [ (self has: 'percent') and: [ self has: 'per-mille' ] ]).
		  ('D3085' -> [ mantissaPart noneSatisfy: [ :each | picture isDigitOrOptional: each ] ]).
		  ('D3086' -> [ active anySatisfy: [ :each | (picture isActive: each) not ] ]).
		  ('D3087' -> [ self hasGroupingNearPoint ]).
		  ('D3088'
		   -> [
		   (text includes: (picture at: 'decimal-separator')) not and: [ integerPart isNotEmpty and: [ integerPart last == grouping ] ] ]).
		  ('D3089' -> [ text includesSubstring: (String with: grouping with: grouping) ]).
		  ('D3090' -> [ self hasOptionalAfterDigit: integerPart ]).
		  ('D3091' -> [ self hasOptionalAfterDigit: fractionPart reversed ]).
		  ('D3092' -> [ self hasExponent and: [ exponentPart isNotEmpty and: [ (self has: 'percent') or: [ self has: 'per-mille' ] ] ] ]).
		  ('D3093'
		   -> [ self hasExponent and: [ exponentPart isEmpty or: [ exponentPart anySatisfy: [ :each | (picture isDigit: each) not ] ] ] ]) }
]

{ #category : 'initialization' }
JSONataSubPicture >> setPrefix: aString [

	prefix := aString
]

{ #category : 'initialization' }
JSONataSubPicture >> setText: aString picture: aPicture [

	text := aString.
	picture := aPicture.
	self split
]

{ #category : 'private - parsing' }
JSONataSubPicture >> split [
	"The exponent is searched in the whole text but cut out of the active part, as in the reference: a prefix then moves the cut."

	| isActive first last exponentIndex decimalIndex |
	isActive := [ :character | (picture isActive: character) and: [ character ~~ (picture at: 'exponent-separator') ] ].
	first := text findFirst: isActive.
	last := text findLast: isActive.
	prefix := text first: (first - 1 max: 0).
	suffix := last = 0
		          ifTrue: [ '' ]
		          ifFalse: [ text allButFirst: last ].
	active := text copyFrom: prefix size + 1 to: text size - suffix size.
	mantissaPart := active.
	exponentIndex := text indexOf: (picture at: 'exponent-separator') startingAt: prefix size + 1.
	(exponentIndex = 0 or: [ exponentIndex - 1 > (text size - suffix size) ]) ifFalse: [
			mantissaPart := active first: (exponentIndex - 1 min: active size).
			exponentPart := active allButFirst: (exponentIndex min: active size) ].
	decimalIndex := mantissaPart indexOf: (picture at: 'decimal-separator').
	decimalIndex = 0
		ifTrue: [
				integerPart := mantissaPart.
				fractionPart := suffix ]
		ifFalse: [
				integerPart := mantissaPart first: decimalIndex - 1.
				fractionPart := mantissaPart allButFirst: decimalIndex ]
]

{ #category : 'validating' }
JSONataSubPicture >> validate [
	"When the picture breaks several rules, the last one is reported, as in the reference."

	| code |
	self rules associationsDo: [ :rule | rule value value ifTrue: [ code := rule key ] ].
	code ifNotNil: [ ^ (JSONataError code: code) signal ]
]

{ #category : 'copying' }
JSONataSubPicture >> withPrefix: aString [
	"Answer the picture of the negative numbers when only one is given."

	^ self copy setPrefix: aString , prefix
]

{ #category : 'private - formatting' }
JSONataSubPicture >> write: anInteger [
	"The integer holds the digits of the fraction too."

	| unit zero whole fraction result |
	unit := 10 raisedTo: maximumFraction.
	zero := picture at: 'zero-digit'.
	whole := (picture digitsOf: anInteger // unit) trimLeft: [ :each | each == zero ].
	fraction := maximumFraction = 0
		            ifTrue: [ '' ]
		            ifFalse: [ (picture digitsOf: anInteger \\ unit) padLeftTo: maximumFraction with: zero ].
	fraction := fraction trimRight: [ :each | each == zero ].
	whole := whole padLeftTo: minimumInteger with: zero.
	fraction := fraction padRightTo: minimumFraction with: zero.
	result := (self group: whole) , (picture at: 'decimal-separator') asString , (self groupFraction: fraction).
	^ (fraction isEmpty and: [ fractionGroups isEmpty ]) | (text includes: (picture at: 'decimal-separator')) not
		  ifTrue: [ result allButLast ]
		  ifFalse: [ result ]
]

{ #category : 'private - formatting' }
JSONataSubPicture >> writeExponent: anInteger [

	^ String streamContents: [ :stream |
			  stream nextPut: (picture at: 'exponent-separator').
			  anInteger < 0 ifTrue: [ stream << (picture textAt: 'minus-sign') ].
			  stream << ((picture digitsOf: anInteger abs) padLeftTo: minimumExponent with: (picture at: 'zero-digit')) ]
]
