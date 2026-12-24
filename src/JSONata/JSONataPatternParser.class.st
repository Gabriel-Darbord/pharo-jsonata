"
I read a regular expression in the syntax of JavaScript without its `u` and `v` flags, and I answer its first instruction. I accept what browsers accept (annex B of ECMAScript), such as a `{` that means itself. What I refuse is the error P3001: a wrong pattern, a name given to two groups, and `(?i:...)`, the flags inside a pattern.
"
Class {
	#name : 'JSONataPatternParser',
	#superclass : 'Object',
	#instVars : [
		'source',
		'position',
		'groupCount',
		'groupTotal',
		'registerCount',
		'names',
		'isMultiline',
		'ignoresCase'
	],
	#category : 'JSONata-Patterns',
	#package : 'JSONata',
	#tag : 'Patterns'
}

{ #category : 'parsing - groups' }
JSONataPatternParser >> capture: aPart as: aNumber [

	| opening closing |
	opening := 2 * aNumber + 1.
	closing := 2 * aNumber + 2.
	^ self part: [ :next :isBackward |
			  | last |
			  last := self
				          mark: (isBackward
						           ifTrue: [ opening ]
						           ifFalse: [ closing ])
				          before: next.
			  self
				  mark: (isBackward
						   ifTrue: [ closing ]
						   ifFalse: [ opening ])
				  before: (aPart before: last isBackward: isBackward) ]
]

{ #category : 'initialization' }
JSONataPatternParser >> countGroupAt: anIndex [
	"The parentheses that start with a question mark make no group, unless a name follows."

	| isNamed |
	position := anIndex.
	isNamed := (self skipIfNext: '?<') and: [ self peek ~~ $= and: [ self peek ~~ $! ] ].
	(isNamed or: [ position = anIndex and: [ self peek ~~ $? ] ]) ifTrue: [ groupTotal := groupTotal + 1 ].
	isNamed ifTrue: [
			self readName ifNotNil: [ :name |
					(names includesKey: name) ifTrue: [ ^ self refuse: 'Duplicate capture group name' ].
					names at: name put: groupTotal ] ].
	position := 0
]

{ #category : 'initialization' }
JSONataPatternParser >> findGroups [
	"A reference can come before its group, so the groups are counted and their names are known first."

	| isInClass index |
	groupTotal := 0.
	isInClass := false.
	index := 1.
	[ index <= source size ] whileTrue: [
			| unit |
			unit := source at: index.
			unit == $\ ifTrue: [ index := index + 1 ].
			unit == $[ ifTrue: [ isInClass := true ].
			unit == $] ifTrue: [ isInClass := false ].
			(unit == $( and: [ isInClass not ]) ifTrue: [ self countGroupAt: index ].
			index := index + 1 ]
]

{ #category : 'accessing' }
JSONataPatternParser >> groupCount [

	^ groupTotal
]

{ #category : 'reading' }
JSONataPatternParser >> isAtEnd [

	^ position >= source size
]

{ #category : 'testing' }
JSONataPatternParser >> isBoundary: aMachine [

	^ (self isWordUnit: aMachine unitBefore) ~= (self isWordUnit: aMachine unitAfter)
]

{ #category : 'testing' }
JSONataPatternParser >> isLineEnd: aCharacter [
	"No unit at all is the end of the text."

	^ aCharacter isNil or: [ #( 10 13 16r2028 16r2029 ) includes: aCharacter asInteger ]
]

{ #category : 'reading' }
JSONataPatternParser >> isNext: aString [

	^ source size >= (position + aString size) and: [
		  (1 to: aString size) allSatisfy: [ :index | (source at: position + index) == (aString at: index) ] ]
]

{ #category : 'testing' }
JSONataPatternParser >> isWordUnit: aCharacter [

	^ aCharacter isNotNil and: [ aCharacter asInteger < 128 and: [ aCharacter isAlphaNumeric or: [ aCharacter == $_ ] ] ]
]

{ #category : 'parsing - groups' }
JSONataPatternParser >> mark: aSlot before: anInstruction [

	^ JSONataMarkInstruction new
		  slot: aSlot;
		  next: anInstruction;
		  yourself
]

{ #category : 'reading' }
JSONataPatternParser >> next [

	position := position + 1.
	^ source at: position
]

{ #category : 'parsing' }
JSONataPatternParser >> parse [
	"Answer the first instruction."

	| part |
	part := self parseChoice.
	self isAtEnd ifFalse: [ ^ self refuse: 'Unmatched '')''' ].
	^ part before: JSONataAcceptInstruction new isBackward: false
]

{ #category : 'parsing' }
JSONataPatternParser >> parseAtom [

	| unit |
	(self isNext: '(') ifTrue: [ ^ self parseGroup ].
	(self skipIf: $.) ifTrue: [
			^ self partOf: (JSONataUnitSet new
					   addLineEnds;
					   negate;
					   yourself) ].
	(self isNext: '[') ifTrue: [ ^ self parseClass ].
	(self isNext: '\') ifTrue: [ ^ self parseEscape ].
	(('*+?' includes: self peek) or: [ self quantifierAhead isNotNil ]) ifTrue: [ ^ self refuse: 'Nothing to repeat' ].
	unit := self next.
	^ self partOfUnit: unit
]

{ #category : 'parsing' }
JSONataPatternParser >> parseChoice [

	| options |
	options := OrderedCollection with: self parseSequence.
	[ self skipIf: $| ] whileTrue: [ options add: self parseSequence ].
	options size = 1 ifTrue: [ ^ options first ].
	^ self part: [ :next :isBackward |
			  options allButLast reversed inject: (options last before: next isBackward: isBackward) into: [ :other :option |
					  JSONataChoiceInstruction new
						  other: other;
						  next: (option before: next isBackward: isBackward);
						  yourself ] ]
]

{ #category : 'parsing - classes' }
JSONataPatternParser >> parseClass [

	| set isNegated |
	self next.
	set := JSONataUnitSet new.
	isNegated := self skipIf: $^.
	[ self isAtEnd or: [ self peek == $] ] ] whileFalse: [ self parseClassRangeIn: set ].
	(self skipIf: $]) ifFalse: [ ^ self refuse: 'Unterminated character class' ].
	isNegated ifTrue: [ set negate ].
	^ self partOf: set
]

{ #category : 'parsing - classes' }
JSONataPatternParser >> parseClassItemIn: aUnitSet [
	"Answer a unit, or nil if the item is a set, such as `\d`, which is then added."

	| unit |
	unit := self next.
	unit == $\ ifFalse: [ ^ unit ].
	self isAtEnd ifTrue: [ ^ self refuse: '\ at end of pattern' ].
	self parseSetEscape ifNotNil: [ :set |
			aUnitSet addAll: set.
			^ nil ].
	(self skipIf: $b) ifTrue: [ ^ Character backspace ].
	(self skipIf: $-) ifTrue: [ ^ $- ].
	(self peek == $c and: [ (self peekAt: 2) isNotNil and: [ ((self peekAt: 2) between: $0 and: $9) or: [ (self peekAt: 2) == $_ ] ] ])
		ifTrue: [
				self next.
				^ Character value: (self next asInteger bitAnd: 31) ].
	^ self parseUnitEscape
]

{ #category : 'parsing - classes' }
JSONataPatternParser >> parseClassRangeIn: aUnitSet [
	"A dash is a range only between two single units."

	| first last |
	first := self parseClassItemIn: aUnitSet.
	(self peek == $- and: [ (self peekAt: 2) isNotNil and: [ (self peekAt: 2) ~~ $] ] ]) ifFalse: [
			first ifNotNil: [ aUnitSet addUnit: first ].
			^ self ].
	self next.
	last := self parseClassItemIn: aUnitSet.
	(first isNotNil and: [ last isNotNil ]) ifTrue: [
			first > last ifTrue: [ ^ self refuse: 'Range out of order in character class' ].
			^ aUnitSet addRangeFrom: first asInteger to: last asInteger ].
	aUnitSet addUnit: $-.
	{
		first.
		last } do: [ :unit | unit ifNotNil: [ aUnitSet addUnit: unit ] ]
]

{ #category : 'parsing - escapes' }
JSONataPatternParser >> parseControl [
	"Without a letter after `\c`, the backslash means itself."

	| letter |
	letter := self peek.
	(letter isNotNil and: [ (letter between: $a and: $z) or: [ letter between: $A and: $Z ] ]) ifTrue: [
			self next.
			^ Character value: (letter asInteger bitAnd: 31) ].
	position := position - 1.
	^ $\
]

{ #category : 'parsing - escapes' }
JSONataPatternParser >> parseEscape [

	self next.
	self isAtEnd ifTrue: [ ^ self refuse: '\ at end of pattern' ].
	self parseReference ifNotNil: [ :reference | ^ reference ].
	self parseSetEscape ifNotNil: [ :set | ^ self partOf: set ].
	^ self partOfUnit: self parseUnitEscape
]

{ #category : 'parsing - groups' }
JSONataPatternParser >> parseGroup [

	| number isNamed |
	(self isNext: '(?=') ifTrue: [ ^ self parseLook: false isNegated: false ].
	(self isNext: '(?!') ifTrue: [ ^ self parseLook: false isNegated: true ].
	(self skipIfNext: '(?:') ifTrue: [ ^ self parseGroupBody ].
	isNamed := self skipIfNext: '(?<'.
	(isNamed not and: [ self isNext: '(?' ]) ifTrue: [ ^ self refuse: 'Invalid group' ].
	isNamed
		ifTrue: [ self readName ifNil: [ ^ self refuse: 'Invalid capture group name' ] ]
		ifFalse: [ self next ].
	groupCount := groupCount + 1.
	number := groupCount.
	^ self capture: self parseGroupBody as: number
]

{ #category : 'parsing - groups' }
JSONataPatternParser >> parseGroupBody [

	| part |
	part := self parseChoice.
	(self skipIf: $)) ifFalse: [ ^ self refuse: 'Unterminated group' ].
	^ part
]

{ #category : 'parsing - groups' }
JSONataPatternParser >> parseLook: isBehind isNegated: isNegated [

	| body |
	position := position + (isBehind
		             ifTrue: [ 4 ]
		             ifFalse: [ 3 ]).
	body := self parseGroupBody.
	^ self part: [ :next :isBackward |
			  JSONataLookInstruction new
				  body: (body before: JSONataAcceptInstruction new isBackward: isBehind) isNegated: isNegated;
				  next: next;
				  yourself ]
]

{ #category : 'parsing - escapes' }
JSONataPatternParser >> parseOctal [
	"Up to three digits, not above 377."

	| value |
	value := 0.
	[ self isAtEnd not and: [ (self peek between: $0 and: $7) and: [ value * 8 + self peek digitValue <= 255 and: [ value < 32 ] ] ] ]
		whileTrue: [ value := value * 8 + self next digitValue ].
	^ Character value: value
]

{ #category : 'parsing - repetitions' }
JSONataPatternParser >> parseQuantifier [
	"Answer the smallest and the largest number of times, or nil."

	(self skipIf: $*) ifTrue: [
			^ {
				  0.
				  SmallInteger maxVal } ].
	(self skipIf: $+) ifTrue: [
			^ {
				  1.
				  SmallInteger maxVal } ].
	(self skipIf: $?) ifTrue: [ ^ #( 0 1 ) ].
	^ self quantifierAhead ifNotNil: [ :quantifier |
			  position := quantifier third.
			  quantifier first > quantifier second ifTrue: [ ^ self refuse: 'numbers out of order in {} quantifier' ].
			  quantifier ]
]

{ #category : 'parsing - repetitions' }
JSONataPatternParser >> parseQuantifierOf: aPart groupsFrom: firstGroup [

	| bounds isLazy |
	bounds := self parseQuantifier ifNil: [ ^ aPart ].
	isLazy := self skipIf: $?.
	(aPart units isNil or: [ isLazy ]) ifTrue: [
			^ self
				  repeat: aPart
				  between: bounds
				  isLazy: isLazy
				  groupsFrom: firstGroup ].
	^ self part: [ :next :isBackward |
			  JSONataUnitRunInstruction new
				  units: aPart units
				  from: bounds first
				  to: bounds second
				  isBackward: isBackward;
				  next: next;
				  yourself ]
]

{ #category : 'parsing - escapes' }
JSONataPatternParser >> parseReference [
	"Answer nil if the escape means something else. A number larger than that of the last group is a character in octal."

	| start number |
	start := position.
	(self peek between: $1 and: $9) ifTrue: [
			number := self readNumber.
			number <= groupTotal ifTrue: [ ^ self referTo: number ].
			position := start.
			^ nil ].
	(names isNotEmpty and: [ self skipIf: $k ]) ifFalse: [ ^ nil ].
	(self skipIf: $<) ifFalse: [ ^ self refuse: 'Invalid named reference' ].
	number := names
		          at: (self readName ifNil: [ ^ self refuse: 'Invalid named reference' ])
		          ifAbsent: [ ^ self refuse: 'Invalid named capture referenced' ].
	^ self referTo: number
]

{ #category : 'parsing' }
JSONataPatternParser >> parseSequence [

	| parts |
	parts := OrderedCollection new.
	[ self isAtEnd or: [ self peek == $| or: [ self peek == $) ] ] ] whileFalse: [ parts add: self parseTerm ].
	parts size = 1 ifTrue: [ ^ parts first ].
	^ self part: [ :next :isBackward |
			  (isBackward
				   ifTrue: [ parts ]
				   ifFalse: [ parts reversed ]) inject: next into: [ :following :each | each before: following isBackward: isBackward ] ]
]

{ #category : 'parsing - escapes' }
JSONataPatternParser >> parseSetEscape [
	"Answer the set, or nil if the letter means something else."

	| set letter |
	letter := self peek.
	('dDwWsS' includes: letter) ifFalse: [ ^ nil ].
	self next.
	set := JSONataUnitSet new.
	letter asLowercase == $d ifTrue: [ set addDigits ].
	letter asLowercase == $w ifTrue: [ set addWordUnits ].
	letter asLowercase == $s ifTrue: [ set addBlanks ].
	letter isUppercase ifTrue: [ set negate ].
	^ set
]

{ #category : 'parsing' }
JSONataPatternParser >> parseTerm [
	"A test of the place, which cannot be repeated, or an atom with its repetition."

	| firstGroup atom |
	self parseTest ifNotNil: [ :test | ^ test ].
	firstGroup := groupCount + 1.
	(self isNext: '(?<=') ifTrue: [ ^ self parseLook: true isNegated: false ].
	(self isNext: '(?<!') ifTrue: [ ^ self parseLook: true isNegated: true ].
	atom := self parseAtom.
	^ self parseQuantifierOf: atom groupsFrom: firstGroup
]

{ #category : 'parsing' }
JSONataPatternParser >> parseTest [

	(self skipIf: $^) ifTrue: [
			^ self test: (isMultiline
					   ifTrue: [ [ :machine | self isLineEnd: machine unitBefore ] ]
					   ifFalse: [ [ :machine | machine unitBefore isNil ] ]) ].
	(self skipIf: $$) ifTrue: [
			^ self test: (isMultiline
					   ifTrue: [ [ :machine | self isLineEnd: machine unitAfter ] ]
					   ifFalse: [ [ :machine | machine unitAfter isNil ] ]) ].
	(self skipIfNext: '\b') ifTrue: [ ^ self test: [ :machine | self isBoundary: machine ] ].
	(self skipIfNext: '\B') ifTrue: [ ^ self test: [ :machine | (self isBoundary: machine) not ] ].
	^ nil
]

{ #category : 'parsing - escapes' }
JSONataPatternParser >> parseUnitEscape [
	"Answer the unit that is meant. The backslash is behind."

	| unit |
	(self peek between: $0 and: $7) ifTrue: [ ^ self parseOctal ].
	unit := self next.
	#( $t 9 $n 10 $v 11 $f 12 $r 13 ) pairsDo: [ :letter :code | unit == letter ifTrue: [ ^ Character value: code ] ].
	unit == $c ifTrue: [ ^ self parseControl ].
	unit == $x ifTrue: [ ^ (self readHexadecimal: 2) ifNil: [ unit ] ].
	unit == $u ifTrue: [ ^ (self readHexadecimal: 4) ifNil: [ unit ] ].
	^ unit
]

{ #category : 'building' }
JSONataPatternParser >> part: aBlock [

	^ JSONataPatternPart new
		  block: aBlock;
		  yourself
]

{ #category : 'building' }
JSONataPatternParser >> partOf: aUnitSet [

	ignoresCase ifTrue: [ aUnitSet ignoreCase ].
	^ JSONataPatternPart new
		  units: aUnitSet;
		  yourself
]

{ #category : 'building' }
JSONataPatternParser >> partOfUnit: aCharacter [

	^ self partOf: (JSONataUnitSet new
			   addUnit: aCharacter;
			   yourself)
]

{ #category : 'reading' }
JSONataPatternParser >> peek [

	^ self peekAt: 1
]

{ #category : 'reading' }
JSONataPatternParser >> peekAt: anOffset [

	^ source at: position + anOffset ifAbsent: [ nil ]
]

{ #category : 'parsing - repetitions' }
JSONataPatternParser >> quantifierAhead [
	"Answer the bounds between braces that come next, and the position after them, or nil. Other braces mean themselves."

	| start minimum maximum end |
	start := position.
	(self skipIf: ${) ifFalse: [ ^ nil ].
	minimum := self readNumber.
	maximum := (self skipIf: $,)
		           ifTrue: [ self readNumber ifNil: [ SmallInteger maxVal ] ]
		           ifFalse: [ minimum ].
	end := (self skipIf: $}) ifTrue: [ position ].
	position := start.
	^ (minimum isNotNil and: [ end isNotNil ]) ifTrue: [
			  {
				  (minimum min: SmallInteger maxVal).
				  (maximum min: SmallInteger maxVal).
				  end } ]
]

{ #category : 'reading' }
JSONataPatternParser >> readHexadecimal: aCount [
	"Answer the unit, or nil, and then read nothing."

	| digits |
	position + aCount > source size ifTrue: [ ^ nil ].
	digits := source copyFrom: position + 1 to: position + aCount.
	(digits allSatisfy: [ :digit | JSONataNumbers is: digit digitIn: 16 ]) ifFalse: [ ^ nil ].
	position := position + aCount.
	^ Character value: (Integer readFrom: digits asUppercase base: 16)
]

{ #category : 'reading' }
JSONataPatternParser >> readName [
	"Answer the name up to the `>`, and go past it, or answer nil."

	| start name |
	start := position.
	[ self isAtEnd or: [ self peek == $> ] ] whileFalse: [ self next ].
	name := source copyFrom: start + 1 to: position.
	(self skipIf: $>) ifFalse: [ ^ nil ].
	^ (name isNotEmpty and: [
		   (name first between: $0 and: $9) not and: [ name allSatisfy: [ :unit | unit isAlphaNumeric or: [ '$_' includes: unit ] ] ] ])
		  ifTrue: [ name ]
]

{ #category : 'reading' }
JSONataPatternParser >> readNumber [
	"Answer nil if no digit comes next."

	| start |
	start := position.
	[ self isAtEnd not and: [ self peek between: $0 and: $9 ] ] whileTrue: [ self next ].
	^ position > start ifTrue: [ (source copyFrom: start + 1 to: position) asInteger ]
]

{ #category : 'parsing - escapes' }
JSONataPatternParser >> referTo: aNumber [

	^ self part: [ :next :isBackward |
			  JSONataBackReferenceInstruction new
				  group: aNumber isBackward: isBackward ignoresCase: ignoresCase;
				  next: next;
				  yourself ]
]

{ #category : 'errors' }
JSONataPatternParser >> refuse: aString [

	^ (JSONataError code: 'P3001')
		  insertAt: 'message' put: aString;
		  signal
]

{ #category : 'parsing - repetitions' }
JSONataPatternParser >> repeat: aPart between: bounds isLazy: isLazy groupsFrom: firstGroup [
	"The groups of the part are the last ones that were read."

	| register lastGroup |
	registerCount := registerCount + 1.
	register := 2 * (groupTotal + registerCount) + 1.
	lastGroup := groupCount.
	^ self part: [ :next :isBackward |
			  | loop |
			  loop := JSONataLoopInstruction new
				          register: register
				          from: bounds first
				          to: bounds second
				          isLazy: isLazy;
				          next: next;
				          yourself.
			  loop round: (JSONataLoopRoundInstruction new
					   register: register groupsFrom: firstGroup to: lastGroup;
					   next: (aPart before: loop isBackward: isBackward);
					   yourself).
			  JSONataLoopEntryInstruction new
				  register: register;
				  next: loop;
				  yourself ]
]

{ #category : 'reading' }
JSONataPatternParser >> skipIf: aCharacter [

	self peek == aCharacter ifFalse: [ ^ false ].
	position := position + 1.
	^ true
]

{ #category : 'reading' }
JSONataPatternParser >> skipIfNext: aString [

	(self isNext: aString) ifFalse: [ ^ false ].
	position := position + aString size.
	^ true
]

{ #category : 'accessing' }
JSONataPatternParser >> slotCount [
	"Two slots for the match and for each group, then those of the repetitions."

	^ 2 * (groupTotal + 1 + registerCount)
]

{ #category : 'initialization' }
JSONataPatternParser >> source: aString ignoresCase: aBoolean isMultiline: anotherBoolean [

	source := JSONataStrings unitsOf: aString.
	ignoresCase := aBoolean.
	isMultiline := anotherBoolean.
	position := 0.
	groupCount := 0.
	registerCount := 0.
	names := Dictionary new.
	self findGroups
]

{ #category : 'building' }
JSONataPatternParser >> test: aBlock [

	^ self part: [ :next :isBackward |
			  JSONataTestInstruction new
				  test: aBlock;
				  next: next;
				  yourself ]
]
