"
I implement the functions on strings. `$length`, `$substring` and `$pad` count characters, so a character outside the Basic Multilingual Plane counts for one. The positions of a match count UTF-16 units, where it counts for two.

	(JSONata evaluate: '$substringBefore(name, "" "")' on: { 'name' -> 'Ada Lovelace' } asDictionary) >>> 'Ada'
"
Class {
	#name : 'JSONataStringLibrary',
	#superclass : 'JSONataLibrary',
	#category : 'JSONata-Libraries',
	#package : 'JSONata',
	#tag : 'Libraries'
}

{ #category : 'functions' }
JSONataStringLibrary >> base64Decode: aString [
	"Each byte gives one character. A character outside the alphabet is skipped, and `=` ends the text."

	<jsonata: 'base64decode' signature: '<s-:s>'>
	aString == Undefined ifTrue: [ ^ Undefined ].
	^ String streamContents: [ :stream |
			  | bits count |
			  bits := 0.
			  count := 0.
			  (aString copyUpTo: $=) do: [ :character |
					  (self base64ValueOf: character) ifNotNil: [ :value |
							  bits := (bits bitShift: 6) + value.
							  count := count + 6.
							  count >= 8 ifTrue: [
									  count := count - 8.
									  stream nextPut: (Character value: (bits bitShift: count negated)).
									  bits := bits bitAnd: (1 bitShift: count) - 1 ] ] ] ]
]

{ #category : 'functions' }
JSONataStringLibrary >> base64Encode: aString [
	"Only the lowest byte of each UTF-16 unit counts, as in the reference."

	<jsonata: 'base64encode' signature: '<s-:s>'>
	aString == Undefined ifTrue: [ ^ Undefined ].
	^ ((JSONataStrings unitsOf: aString) collect: [ :unit | unit asInteger bitAnd: 16rFF ] as: ByteArray) base64Encoded
]

{ #category : 'private' }
JSONataStringLibrary >> base64ValueOf: aCharacter [
	"Both alphabets are read, the usual one and the one for URLs."

	(aCharacter between: $A and: $Z) ifTrue: [ ^ aCharacter asInteger - 65 ].
	(aCharacter between: $a and: $z) ifTrue: [ ^ aCharacter asInteger - 71 ].
	(aCharacter between: $0 and: $9) ifTrue: [ ^ aCharacter asInteger + 4 ].
	('+-' includes: aCharacter) ifTrue: [ ^ 62 ].
	('/_' includes: aCharacter) ifTrue: [ ^ 63 ].
	^ nil
]

{ #category : 'private' }
JSONataStringLibrary >> checkGroups: anObject [

	(anObject jsonataTypeSymbol == $a and: [ anObject allSatisfy: [ :group | group == Undefined or: [ group isString ] ] ]) ifFalse: [
		self refuseMatch ]
]

{ #category : 'private - matching' }
JSONataStringLibrary >> checkLimit: aNumber code: aCode index: anInteger [

	(aNumber ~~ Undefined and: [ aNumber < 0 ]) ifTrue: [ ^ self error: aCode value: aNumber index: anInteger ]
]

{ #category : 'private - matching' }
JSONataStringLibrary >> checkMatch: aMatch [
	"The function that matches can come from the expression. The reference reads these values without a check."

	(aMatch at: 'match' ifAbsent: [ nil ]) isString ifFalse: [ ^ self refuseMatch ].
	#( 'start' 'end' ) do: [ :name |
			| place |
			place := aMatch at: name ifAbsent: [ nil ].
			(place isNumber and: [ JSONataNumbers isWhole: place ]) ifFalse: [ ^ self refuseMatch ] ].
	self checkGroups: (aMatch at: 'groups' ifAbsent: [ nil ])
]

{ #category : 'private' }
JSONataStringLibrary >> code: aString for: aName with: aBlock [

	aString == Undefined ifTrue: [ ^ Undefined ].
	^ aBlock value ifNil: [
			  (JSONataError code: 'D3140')
				  value: aString;
				  insertAt: 'functionName' put: aName;
				  signal ]
]

{ #category : 'functions' }
JSONataStringLibrary >> decodeUrl: aString [

	<jsonata: 'decodeUrl' signature: '<s-:s>'>
	^ self code: aString for: 'decodeUrl' with: [ JSONataURLCodec forURL decode: aString ]
]

{ #category : 'functions' }
JSONataStringLibrary >> decodeUrlComponent: aString [

	<jsonata: 'decodeUrlComponent' signature: '<s-:s>'>
	^ self code: aString for: 'decodeUrlComponent' with: [ JSONataURLCodec forComponent decode: aString ]
]

{ #category : 'functions' }
JSONataStringLibrary >> encodeUrl: aString [

	<jsonata: 'encodeUrl' signature: '<s-:s>'>
	^ self code: aString for: 'encodeUrl' with: [ JSONataURLCodec forURL encode: aString ]
]

{ #category : 'functions' }
JSONataStringLibrary >> encodeUrlComponent: aString [

	<jsonata: 'encodeUrlComponent' signature: '<s-:s>'>
	^ self code: aString for: 'encodeUrlComponent' with: [ JSONataURLCodec forComponent encode: aString ]
]

{ #category : 'private - matching' }
JSONataStringLibrary >> firstMatchOf: aFunction in: aString [

	^ self nextMatchOf: aFunction with: { aString }
]

{ #category : 'private' }
JSONataStringLibrary >> indexOf: aPart in: aString from: anIndex [
	"Answer 0 when the part is not there. An empty part is everywhere."

	aPart == Undefined ifTrue: [ ^ 0 ].
	aPart ifEmpty: [ ^ anIndex ].
	^ aString findString: aPart startingAt: anIndex caseSensitive: true
]

{ #category : 'functions' }
JSONataStringLibrary >> is: aString containing: aPattern [
	"The pattern is a string or a function that matches."

	<jsonata: 'contains' signature: '<s-(sf):b>'>
	(aString == Undefined or: [ aPattern == Undefined ]) ifTrue: [ ^ Undefined ].
	aPattern isString ifTrue: [ ^ (self indexOf: aPattern in: aString from: 1) > 0 ].
	^ (self firstMatchOf: aPattern in: aString) ~~ Undefined
]

{ #category : 'private' }
JSONataStringLibrary >> isMissing: aNumber [

	^ aNumber == Undefined or: [ JSONataNumbers isNaN: aNumber ]
]

{ #category : 'functions' }
JSONataStringLibrary >> join: anArray with: aSeparator [

	<jsonata: 'join' signature: '<a<s>s?:s>'>
	| separator |
	anArray == Undefined ifTrue: [ ^ Undefined ].
	self evaluation spend: anArray size.
	separator := aSeparator == Undefined
		             ifTrue: [ '' ]
		             ifFalse: [ aSeparator ].
	^ JSONataStrings joinSurrogates: (String streamContents: [ :stream |
				   anArray
					   do: [ :string |
							   stream nextPutAll: string.
							   self evaluation checkStringSize: stream position ]
					   separatedBy: [ stream nextPutAll: separator ] ])
]

{ #category : 'functions' }
JSONataStringLibrary >> lengthOf: aString [

	<jsonata: 'length' signature: '<s-:n>'>
	aString == Undefined ifTrue: [ ^ Undefined ].
	^ aString size
]

{ #category : 'functions' }
JSONataStringLibrary >> lowercase: aString [

	<jsonata: 'lowercase' signature: '<s-:s>'>
	aString == Undefined ifTrue: [ ^ Undefined ].
	^ JSONataCase lowercase: aString
]

{ #category : 'functions' }
JSONataStringLibrary >> match: aString with: aFunction limit: aNumber [

	<jsonata: 'match' signature: '<s-f<s:o>n?:a<o>>'>
	| result |
	aString == Undefined ifTrue: [ ^ Undefined ].
	self checkLimit: aNumber code: 'D3040' index: 3.
	result := JSONataSequence new.
	self
		matchesOf: aFunction
		in: aString
		limit: aNumber
		do: [ :match |
				| object |
				object := JSONataObject new.
				#( 'match' 'start' 'groups' ) with: #( 'match' 'index' 'groups' ) do: [ :name :newName |
						| value |
						value := match at: name ifAbsent: [ Undefined ].
						value == Undefined ifFalse: [ object at: newName put: value ] ].
				result add: object.
				self evaluation check: result ].
	^ result
]

{ #category : 'private - matching' }
JSONataStringLibrary >> matchesOf: aFunction in: aString limit: aNumber do: aBlock [
	"The function `next` of a match looks for the one after it, even if the limit is reached."

	| count match next |
	aNumber == Undefined ifFalse: [ aNumber > 0 ifFalse: [ ^ self ] ].
	count := 0.
	match := self firstMatchOf: aFunction in: aString.
	[ match ~~ Undefined and: [ aNumber == Undefined or: [ count < aNumber ] ] ] whileTrue: [
			aBlock value: match.
			count := count + 1.
			next := match at: 'next' ifAbsent: [ nil ].
			next jsonataTypeSymbol == $f ifFalse: [ ^ self refuseMatch ].
			match := self nextMatchOf: next with: #(  ) ]
]

{ #category : 'private - matching' }
JSONataStringLibrary >> nextMatchOf: aFunction with: aCollection [
	"Answer the object that describes a match, or Undefined."

	| match |
	match := self apply: aFunction to: aCollection.
	match == Undefined ifTrue: [ ^ Undefined ].
	match jsonataTypeSymbol == $o ifFalse: [ ^ self refuseMatch ].
	((match at: 'start' ifAbsent: [ nil ]) isNumber or: [
		 (match at: 'groups' ifAbsent: [ nil ]) jsonataTypeSymbol == $a or: [
			 (match at: 'next' ifAbsent: [ nil ]) jsonataTypeSymbol == $f ] ]) ifFalse: [ ^ self refuseMatch ].
	^ match
]

{ #category : 'private' }
JSONataStringLibrary >> offset: aNumber in: aSize [

	aNumber >= aSize ifTrue: [ ^ aSize ].
	aNumber + aSize <= 0 ifTrue: [ ^ 0 ].
	^ aNumber < 0
		  ifTrue: [ aSize + aNumber ceiling ]
		  ifFalse: [ aNumber floor ]
]

{ #category : 'functions' }
JSONataStringLibrary >> pad: aString width: aNumber with: aFiller [
	"A negative width puts the filler on the left."

	<jsonata: 'pad' signature: '<s-ns?:s>'>
	| missing filler padding |
	aString == Undefined ifTrue: [ ^ Undefined ].
	(self isMissing: aNumber) ifTrue: [ ^ aString ].
	missing := aNumber abs - aString size.
	missing > 10000000 ifTrue: [
			^ (JSONataError code: 'D2016')
				  value: missing;
				  signal ].
	missing := missing floor.
	missing <= 0 ifTrue: [ ^ aString ].
	self evaluation checkStringSize: missing.
	filler := (aFiller == Undefined or: [ aFiller isEmpty ])
		          ifTrue: [ ' ' ]
		          ifFalse: [ aFiller ].
	padding := String new: missing streamContents: [ :stream |
			           missing // filler size timesRepeat: [ stream nextPutAll: filler ].
			           stream nextPutAll: (filler first: missing \\ filler size) ].
	^ aNumber > 0
		  ifTrue: [ JSONataStrings join: aString with: padding ]
		  ifFalse: [ JSONataStrings join: padding with: aString ]
]

{ #category : 'private - matching' }
JSONataStringLibrary >> refuseMatch [

	^ (JSONataError code: 'T1010') signal
]

{ #category : 'private - replacing' }
JSONataStringLibrary >> replaceIn: aString matchesOf: aFunction with: aReplacement limit: aNumber [
	"The offsets of the matches count UTF-16 units."

	| units start template |
	units := JSONataStrings unitsOf: aString.
	start := 0.
	template := aReplacement isString ifTrue: [ JSONataReplacement template: aReplacement ].
	^ JSONataStrings joinSurrogates: (String streamContents: [ :stream |
				   self
					   matchesOf: aFunction
					   in: aString
					   limit: aNumber
					   do: [ :match |
							   self checkMatch: match.
							   stream nextPutAll: (self unitsOf: units from: start to: (match at: 'start')).
							   self
								   write: (template ifNil: [ self apply: aReplacement to: { match } ] ifNotNil: [ template textFor: match ])
								   on: stream.
							   start := (match at: 'start') + (JSONataStrings unitsOf: (match at: 'match')) size ].
				   stream nextPutAll: (self unitsOf: units from: start to: units size) ])
]

{ #category : 'private - replacing' }
JSONataStringLibrary >> replaceIn: aString part: aPart with: aReplacement limit: aNumber [
	"The replacement is taken as it is. The dollar has a meaning only with a function that matches."

	| count start |
	count := 0.
	start := 1.
	^ JSONataStrings joinSurrogates: (String streamContents: [ :stream |
				   | index |
				   [ (aNumber == Undefined or: [ count < aNumber ]) and: [ (index := self indexOf: aPart in: aString from: start) > 0 ] ]
					   whileTrue: [
							   stream nextPutAll: (aString copyFrom: start to: index - 1).
							   self write: aReplacement on: stream.
							   start := index + aPart size.
							   count := count + 1 ].
				   stream nextPutAll: (aString allButFirst: start - 1) ])
]

{ #category : 'functions' }
JSONataStringLibrary >> replaceIn: aString pattern: aPattern with: aReplacement limit: aNumber [

	<jsonata: 'replace' signature: '<s-(sf)(sf)n?:s>'>
	(aString == Undefined or: [ aPattern == Undefined ]) ifTrue: [ ^ Undefined ].
	aPattern = '' ifTrue: [ ^ self error: 'D3010' value: aPattern index: 2 ].
	self checkLimit: aNumber code: 'D3011' index: 4.
	^ aPattern isString
		  ifTrue: [
				  self
					  replaceIn: aString
					  part: aPattern
					  with: aReplacement
					  limit: aNumber ]
		  ifFalse: [
				  self
					  replaceIn: aString
					  matchesOf: aPattern
					  with: aReplacement
					  limit: aNumber ]
]

{ #category : 'private' }
JSONataStringLibrary >> split: aString at: aSeparator [

	| parts start index |
	parts := OrderedCollection new.
	start := 1.
	[ (index := self indexOf: aSeparator in: aString from: start) > 0 ] whileTrue: [
			parts add: (aString copyFrom: start to: index - 1).
			start := index + aSeparator size ].
	parts add: (aString allButFirst: start - 1).
	^ parts
]

{ #category : 'functions' }
JSONataStringLibrary >> split: aString at: aSeparator limit: aNumber [

	<jsonata: 'split' signature: '<s-(sf)n?:a<s>>'>
	| parts |
	(aString == Undefined or: [ aSeparator == Undefined ]) ifTrue: [ ^ Undefined ].
	self checkLimit: aNumber code: 'D3020' index: 3.
	aSeparator isString ifFalse: [ ^ self split: aString atMatchesOf: aSeparator limit: aNumber ].
	parts := aSeparator isEmpty
		         ifTrue: [ (JSONataStrings unitsOf: aString) asArray collect: [ :unit | unit asString ] ]
		         ifFalse: [ self split: aString at: aSeparator ].
	self evaluation checkLength: parts size.
	^ JSONataList withAll: (aNumber == Undefined
			   ifTrue: [ parts ]
			   ifFalse: [ parts first: (aNumber floor min: parts size) ])
]

{ #category : 'private' }
JSONataStringLibrary >> split: aString atMatchesOf: aFunction limit: aNumber [

	| result units start |
	result := JSONataList new.
	units := JSONataStrings unitsOf: aString.
	start := 0.
	self
		matchesOf: aFunction
		in: aString
		limit: aNumber
		do: [ :match |
				self checkMatch: match.
				result add: (JSONataStrings joinSurrogates: (self unitsOf: units from: start to: (match at: 'start'))).
				self evaluation check: result.
				start := match at: 'end' ].
	(aNumber == Undefined or: [ result size < aNumber ]) ifTrue: [
		result add: (JSONataStrings joinSurrogates: (self unitsOf: units from: start to: units size)) ].
	^ result
]

{ #category : 'functions' }
JSONataStringLibrary >> string: anObject indented: aBoolean [

	<jsonata: 'string' signature: '<x-b?:s>' arity: 1>
	| indent |
	anObject == Undefined ifTrue: [ ^ Undefined ].
	indent := aBoolean == true
		          ifTrue: [ 2 ]
		          ifFalse: [ 0 ].
	^ JSONataStringWriter textOf: anObject indent: indent in: self evaluation
]

{ #category : 'functions' }
JSONataStringLibrary >> substring: aString after: aSeparator [

	<jsonata: 'substringAfter' signature: '<s-s:s>'>
	| index |
	aString == Undefined ifTrue: [ ^ Undefined ].
	index := self indexOf: aSeparator in: aString from: 1.
	^ index = 0
		  ifTrue: [ aString ]
		  ifFalse: [ aString allButFirst: index - 1 + aSeparator size ]
]

{ #category : 'functions' }
JSONataStringLibrary >> substring: aString before: aSeparator [

	<jsonata: 'substringBefore' signature: '<s-s:s>'>
	| index |
	aString == Undefined ifTrue: [ ^ Undefined ].
	index := self indexOf: aSeparator in: aString from: 1.
	^ index = 0
		  ifTrue: [ aString ]
		  ifFalse: [ aString first: index - 1 ]
]

{ #category : 'functions' }
JSONataStringLibrary >> substring: aString from: aNumber size: anotherNumber [
	"The start counts from 0, or from the end when it is negative."

	<jsonata: 'substring' signature: '<s-nn?:s>'>
	| size start end |
	aString == Undefined ifTrue: [ ^ Undefined ].
	(self isMissing: aNumber) ifTrue: [ ^ '' ].
	size := aString size.
	start := aNumber max: size negated.
	end := size.
	anotherNumber == Undefined ifFalse: [
			anotherNumber > 0 ifFalse: [ ^ '' ].
			end := (start >= 0
				        ifTrue: [ start ]
				        ifFalse: [ size + start ]) + anotherNumber ].
	start := self offset: start in: size.
	end := self offset: end in: size.
	^ start < end
		  ifTrue: [ aString copyFrom: start + 1 to: end ]
		  ifFalse: [ '' ]
]

{ #category : 'functions' }
JSONataStringLibrary >> trim: aString [
	"Each run of blanks becomes one space, and none is left at the ends."

	<jsonata: 'trim' signature: '<s-:s>'>
	aString == Undefined ifTrue: [ ^ Undefined ].
	^ String streamContents: [ :stream |
			  (aString splitOn: [ :character | #( 32 9 10 13 ) includes: character asInteger ])
				  select: [ :word | word isNotEmpty ]
				  thenDo: [ :word |
						  stream position > 0 ifTrue: [ stream space ].
						  stream nextPutAll: word ] ]
]

{ #category : 'private - matching' }
JSONataStringLibrary >> unitsOf: aString from: aStart to: aStop [
	"Answer the units between two offsets that count from 0. In JavaScript they can come in any order and lie outside the string."

	| start stop |
	start := (aStart max: 0) min: aString size.
	stop := (aStop max: 0) min: aString size.
	^ aString copyFrom: (start min: stop) + 1 to: (start max: stop)
]

{ #category : 'functions' }
JSONataStringLibrary >> uppercase: aString [

	<jsonata: 'uppercase' signature: '<s-:s>'>
	aString == Undefined ifTrue: [ ^ Undefined ].
	^ JSONataCase uppercase: aString
]

{ #category : 'private - replacing' }
JSONataStringLibrary >> write: aReplacement on: aStream [

	aReplacement isString ifFalse: [
			^ (JSONataError code: 'D3012')
				  value: aReplacement;
				  signal ].
	aStream nextPutAll: aReplacement.
	self evaluation checkStringSize: aStream position
]
