"
I am the set of UTF-16 units that one place of a regular expression accepts, such as `[a-z_]`, `\d`, `.` or a single letter.

	(JSONataUnitSet new addRangeFrom: 97 to: 122; yourself) includes: $c	""true""

When `ignoresCase` is true, a unit is in me as soon as another form of the same letter is. `table` has my answers for the first 256 units.
"
Class {
	#name : 'JSONataUnitSet',
	#superclass : 'Object',
	#instVars : [
		'ranges',
		'isNegated',
		'ignoresCase',
		'table'
	],
	#category : 'JSONata-Patterns',
	#package : 'JSONata',
	#tag : 'Patterns'
}

{ #category : 'adding' }
JSONataUnitSet >> addAll: aUnitSet [

	aUnitSet rangesDo: [ :first :last | self addRangeFrom: first to: last ]
]

{ #category : 'adding' }
JSONataUnitSet >> addBlanks [

	#( 9 13 32 32 160 160 16r1680 16r1680 16r2000 16r200A 16r2028 16r2029 16r202F 16r202F 16r205F 16r205F 16r3000 16r3000 16rFEFF
	   16rFEFF ) pairsDo: [ :first :last | self addRangeFrom: first to: last ]
]

{ #category : 'adding' }
JSONataUnitSet >> addDigits [

	self addRangeFrom: 48 to: 57
]

{ #category : 'adding' }
JSONataUnitSet >> addLineEnds [

	#( 10 10 13 13 16r2028 16r2029 ) pairsDo: [ :first :last | self addRangeFrom: first to: last ]
]

{ #category : 'adding' }
JSONataUnitSet >> addRangeFrom: aCode to: anotherCode [

	ranges add: aCode -> anotherCode
]

{ #category : 'adding' }
JSONataUnitSet >> addUnit: aCharacter [

	self addRangeFrom: aCharacter asInteger to: aCharacter asInteger
]

{ #category : 'adding' }
JSONataUnitSet >> addWordUnits [

	self addDigits.
	self addRangeFrom: 65 to: 90.
	self addRangeFrom: 95 to: 95.
	self addRangeFrom: 97 to: 122
]

{ #category : 'private' }
JSONataUnitSet >> computeIncludes: aCharacter [

	| isIncluded |
	isIncluded := ignoresCase
		              ifTrue: [ (JSONataCase formsOfUnit: aCharacter) anySatisfy: [ :unit | self hasCode: unit asInteger ] ]
		              ifFalse: [ self hasCode: aCharacter asInteger ].
	^ isIncluded ~= isNegated
]

{ #category : 'private' }
JSONataUnitSet >> hasCode: anInteger [

	^ ranges anySatisfy: [ :range | anInteger between: range key and: range value ]
]

{ #category : 'initialization' }
JSONataUnitSet >> ignoreCase [

	ignoresCase := true
]

{ #category : 'testing' }
JSONataUnitSet >> includes: aCharacter [

	| code |
	code := aCharacter asInteger.
	code > 255 ifTrue: [ ^ self computeIncludes: aCharacter ].
	^ (table ifNil: [ table := (0 to: 255) collect: [ :each | self computeIncludes: (Character value: each) ] as: Array ]) at:
		  code + 1
]

{ #category : 'initialization' }
JSONataUnitSet >> initialize [

	super initialize.
	ranges := OrderedCollection new.
	isNegated := false.
	ignoresCase := false
]

{ #category : 'initialization' }
JSONataUnitSet >> negate [

	isNegated := isNegated not
]

{ #category : 'enumerating' }
JSONataUnitSet >> rangesDo: aBlock [
	"Give the first and the last code of each range that I have, after the negation."

	| next |
	isNegated ifFalse: [ ^ ranges do: [ :range | aBlock value: range key value: range value ] ].
	next := 0.
	(ranges sorted: [ :a :b | a key <= b key ]) do: [ :range |
			range key > next ifTrue: [ aBlock value: next value: range key - 1 ].
			next := next max: range value + 1 ].
	next <= 16rFFFF ifTrue: [ aBlock value: next value: 16rFFFF ]
]
