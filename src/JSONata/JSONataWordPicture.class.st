"
I write numbers in English words. The picture is `W`, `w` or `Ww`, and `;o` after it asks for an ordinal number.

	(JSONataIntegerPicture on: 'w;o') format: 121 ""'one hundred and twenty-first'"".

`Values` holds the number that each word stands for, and `Words` the words by their first letter.
"
Class {
	#name : 'JSONataWordPicture',
	#superclass : 'JSONataIntegerPicture',
	#instVars : [
		'letterCase',
		'isOrdinal'
	],
	#classVars : [
		'Magnitudes',
		'Ordinals',
		'Tens',
		'Units',
		'Values',
		'Words'
	],
	#category : 'JSONata-Dates',
	#package : 'JSONata',
	#tag : 'Dates'
}

{ #category : 'class initialization' }
JSONataWordPicture class >> initialize [

	<script>
	Units := #( Zero One Two Three Four Five Six Seven Eight Nine Ten Eleven Twelve Thirteen Fourteen Fifteen Sixteen Seventeen
	            Eighteen Nineteen ) collect: [ :word | word asString ].
	Ordinals := #( Zeroth First Second Third Fourth Fifth Sixth Seventh Eighth Ninth Tenth Eleventh Twelfth Thirteenth Fourteenth
	               Fifteenth Sixteenth Seventeenth Eighteenth Nineteenth ) collect: [ :word | word asString ].
	Tens := #( Twenty Thirty Forty Fifty Sixty Seventy Eighty Ninety ) collect: [ :word | word asString ].
	Magnitudes := #( Thousand Million Billion Trillion ) collect: [ :word | word asString ].
	self initializeValues.
	self initializeWords
]

{ #category : 'class initialization' }
JSONataWordPicture class >> initializeValues [
	"The order counts: it is the one in which the words are tried in a text."

	Values := OrderedDictionary new.
	Units withIndexDo: [ :word :index | Values at: word asLowercase put: index - 1 ].
	Ordinals withIndexDo: [ :word :index | Values at: word asLowercase put: index - 1 ].
	Tens withIndexDo: [ :word :index |
			Values at: word asLowercase put: index + 1 * 10.
			Values at: word allButLast asLowercase , 'ieth' put: index + 1 * 10 ].
	Values at: 'hundred' put: 100.
	Values at: 'hundredth' put: 100.
	Magnitudes withIndexDo: [ :word :index |
			Values at: word asLowercase put: (1000 raisedTo: index).
			Values at: word asLowercase , 'th' put: (1000 raisedTo: index) ]
]

{ #category : 'class initialization' }
JSONataWordPicture class >> initializeWords [

	Words := Dictionary new.
	Values keysDo: [ :word | (Words at: word first asUppercase ifAbsentPut: [ OrderedCollection new ]) add: word asUppercase ].
	(Words at: $A ifAbsentPut: [ OrderedCollection new ]) add: 'AND'.
	'-, ' do: [ :separator | Words at: separator put: { separator asString } ]
]

{ #category : 'private - reading' }
JSONataWordPicture >> collectEndsIn: aReader from: anInteger in: ends seen: seen [
	"The longest sequence of words comes first, then the shorter ones."

	(Words at: (aReader characterAt: anInteger) ifAbsent: [ ^ self ]) do: [ :word |
			| end |
			end := anInteger + word size.
			((aReader has: word at: anInteger) and: [ (seen includes: end) not ]) ifTrue: [
					seen add: end.
					self
						collectEndsIn: aReader
						from: end
						in: ends
						seen: seen.
					ends add: end ] ]
]

{ #category : 'reading' }
JSONataWordPicture >> endsIn: aReader from: anInteger width: aWidth [

	| ends |
	ends := OrderedCollection new.
	self
		collectEndsIn: aReader
		from: anInteger
		in: ends
		seen: Set new.
	^ ends
]

{ #category : 'initialization' }
JSONataWordPicture >> letterCase: aSymbol isOrdinal: aBoolean [

	letterCase := aSymbol.
	isOrdinal := aBoolean
]

{ #category : 'reading' }
JSONataWordPicture >> parse: aString [
	"The words add up, until one that multiplies what stands before it."

	| parts |
	parts := OrderedCollection with: 0.
	(self wordsIn: aString asLowercase) do: [ :word |
			| value top |
			value := Values at: word ifAbsent: [ ^ Float nan ].
			top := parts removeLast.
			value < 100
				ifTrue: [
						top >= 1000 ifTrue: [
								parts addLast: top.
								top := 0 ].
						parts addLast: top + value ]
				ifFalse: [ parts addLast: (JSONataNumbers normalize: top * value) ] ].
	^ JSONataNumbers normalize: parts sum
]

{ #category : 'private - reading' }
JSONataWordPicture >> separatorIn: aString at: anInteger [
	"Answer the length of the separator that starts there, or 0."

	| character isSpace |
	isSpace := [ :index | index <= aString size and: [ (aString at: index) isSeparator ] ].
	character := aString at: anInteger.
	(character == $, and: [ isSpace value: anInteger + 1 ]) ifTrue: [ ^ 2 ].
	character isSeparator ifFalse: [
			^ ('\-' includes: character)
				  ifTrue: [ 1 ]
				  ifFalse: [ 0 ] ].
	^ ((isSpace value: anInteger + 4) and: [ (aString copyFrom: anInteger + 1 to: anInteger + 3) = 'and' ])
		  ifTrue: [ 5 ]
		  ifFalse: [ 1 ]
]

{ #category : 'formatting' }
JSONataWordPicture >> textFor: aNumber [

	| text |
	(JSONataNumbers isNaN: aNumber) ifTrue: [ ^ '' ].
	text := String streamContents: [ :stream |
			        self
				        write: aNumber
				        joined: false
				        ordinal: isOrdinal
				        on: stream ].
	letterCase == #upper ifTrue: [ ^ text asUppercase ].
	letterCase == #lower ifTrue: [ ^ text asLowercase ].
	^ text
]

{ #category : 'private - reading' }
JSONataWordPicture >> wordsIn: aString [
	"Answer what stands between spaces, hyphens, commas and the word `and`."

	| words word index |
	words := OrderedCollection new.
	word := WriteStream on: String new.
	index := 1.
	[ index <= aString size ] whileTrue: [
			| length |
			length := self separatorIn: aString at: index.
			length = 0
				ifTrue: [ word nextPut: (aString at: index) ]
				ifFalse: [
						words add: word contents.
						word reset ].
			index := index + (length max: 1) ].
	words add: word contents.
	^ words
]

{ #category : 'private - writing' }
JSONataWordPicture >> write: aNumber joined: isJoined ordinal: aBoolean on: aStream [
	"Write the words. `isJoined` tells that a larger part of the number comes before them."

	aNumber < 1000 ifFalse: [
			^ self
				  writeLarge: aNumber
				  joined: isJoined
				  ordinal: aBoolean
				  on: aStream ].
	aNumber < 100 ifFalse: [
			isJoined ifTrue: [ aStream nextPutAll: ', ' ].
			aStream
				nextPutAll: (Units at: aNumber // 100 + 1);
				nextPutAll: ' Hundred'.
			^ self writeRest: aNumber \\ 100 ordinal: aBoolean on: aStream ].
	isJoined ifTrue: [ aStream nextPutAll: ' and ' ].
	aNumber < 20 ifTrue: [
			^ aStream nextPutAll: ((aBoolean
					    ifTrue: [ Ordinals ]
					    ifFalse: [ Units ]) at: aNumber + 1) ].
	self writeTens: aNumber ordinal: aBoolean on: aStream
]

{ #category : 'private - writing' }
JSONataWordPicture >> writeLarge: aNumber joined: isJoined ordinal: aBoolean on: aStream [
	"There is no word above a trillion: a larger number is so many trillions."

	| magnitude factor count |
	magnitude := (1 to: Magnitudes size - 1) detect: [ :index | aNumber < (1000 raisedTo: index + 1) ] ifNone: [ Magnitudes size ].
	factor := 1000 raisedTo: magnitude.
	count := JSONataNumbers normalize: (aNumber / factor) floor.
	isJoined ifTrue: [ aStream nextPutAll: ', ' ].
	self
		write: count
		joined: false
		ordinal: false
		on: aStream.
	aStream
		space;
		nextPutAll: (Magnitudes at: magnitude).
	self writeRest: (JSONataNumbers normalize: aNumber - (JSONataNumbers normalize: count * factor)) ordinal: aBoolean on: aStream
]

{ #category : 'private - writing' }
JSONataWordPicture >> writeRest: aNumber ordinal: aBoolean on: aStream [

	aNumber > 0 ifTrue: [
			^ self
				  write: aNumber
				  joined: true
				  ordinal: aBoolean
				  on: aStream ].
	aBoolean ifTrue: [ aStream nextPutAll: 'th' ]
]

{ #category : 'private - writing' }
JSONataWordPicture >> writeTens: anInteger ordinal: aBoolean on: aStream [

	| tens |
	tens := Tens at: anInteger // 10 - 1.
	anInteger \\ 10 = 0 ifTrue: [
			^ aStream nextPutAll: (aBoolean
					   ifTrue: [ tens allButLast , 'ieth' ]
					   ifFalse: [ tens ]) ].
	aStream
		nextPutAll: tens;
		nextPut: $-.
	self
		write: anInteger \\ 10
		joined: false
		ordinal: aBoolean
		on: aStream
]
