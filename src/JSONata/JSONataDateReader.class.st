"
I find where each part of a date picture stands in a text. A part can often end at several places. I try them in turn, and I remember the places from which the rest cannot be read, so that the time stays in proportion to the text and to the number of parts.

Positions count from 1, and an end is the position after the last character.
"
Class {
	#name : 'JSONataDateReader',
	#superclass : 'Object',
	#instVars : [
		'parts',
		'text',
		'folded',
		'runEnds',
		'failures',
		'tried',
		'starts',
		'evaluation',
		'occurrences'
	],
	#category : 'JSONata-Dates',
	#package : 'JSONata',
	#tag : 'Dates'
}

{ #category : 'accessing' }
JSONataDateReader class >> digits [

	^ '0123456789'
]

{ #category : 'converting' }
JSONataDateReader class >> fold: aString [
	"Answer the string without the difference between small and capital letters. No position changes."

	^ aString collect: [ :character | JSONataCase foldedUnit: character ] as: String
]

{ #category : 'accessing' }
JSONataDateReader class >> letters [

	^ 'ABCDEFGHIJKLMNOPQRSTUVWXYZ'
]

{ #category : 'instance creation' }
JSONataDateReader class >> parts: aCollection text: aString evaluation: anEvaluation [

	^ self new setParts: aCollection text: aString evaluation: anEvaluation
]

{ #category : 'searching' }
JSONataDateReader >> bordersOf: aString [
	"Answer, for each prefix of the string, the size of the longest shorter prefix that also ends it."

	| result matched |
	result := Array new: aString size withAll: 0.
	matched := 0.
	2 to: aString size do: [ :index |
			[ matched > 0 and: [ (aString at: matched + 1) ~= (aString at: index) ] ] whileTrue: [ matched := result at: matched ].
			(aString at: matched + 1) = (aString at: index) ifTrue: [ matched := matched + 1 ].
			result at: index put: matched ].
	^ result
]

{ #category : 'accessing' }
JSONataDateReader >> characterAt: anInteger [
	"Answer nil after the end."

	^ folded at: anInteger ifAbsent: [ nil ]
]

{ #category : 'accessing' }
JSONataDateReader >> endOf: aCharacterSet from: anInteger width: aWidth [
	"Answer the end of so many characters of the set, or of all there are if the width is nil. Answer nil if there are not enough."

	| end |
	end := self runEndOf: aCharacterSet from: anInteger.
	end = anInteger ifTrue: [ ^ nil ].
	(aWidth isNil or: [ aWidth = 0 ]) ifTrue: [ ^ end ].
	^ (aWidth > 0 and: [ anInteger + aWidth <= end ]) ifTrue: [ anInteger + aWidth ]
]

{ #category : 'accessing' }
JSONataDateReader >> endsOf: aCharacterSet from: anInteger [
	"Answer the places where a run of these characters can end, the longest run first."

	^ (self runEndOf: aCharacterSet from: anInteger) to: anInteger + 1 by: -1
]

{ #category : 'testing' }
JSONataDateReader >> has: aString at: anInteger [
	"Answer whether the folded string stands there. A long one is searched once in the whole text, or its length would count at each place."

	anInteger + aString size - 1 > folded size ifTrue: [ ^ false ].
	aString size > 32 ifTrue: [ ^ (occurrences at: aString ifAbsentPut: [ self occurrencesOf: aString ]) at: anInteger ].
	^ (1 to: aString size) allSatisfy: [ :index | (aString at: index) = (folded at: anInteger + index - 1) ]
]

{ #category : 'private' }
JSONataDateReader >> match: anInteger from: aPosition [

	| place |
	starts at: anInteger put: aPosition.
	anInteger > parts size ifTrue: [ ^ aPosition > text size ].
	place := aPosition * parts size + anInteger.
	(failures includes: place) ifTrue: [ ^ false ].
	evaluation spend: 1.
	(self newEndsOf: anInteger from: aPosition) do: [ :end |
			(self match: anInteger + 1 from: end) ifTrue: [
					starts at: anInteger put: aPosition.
					^ true ] ].
	failures add: place.
	^ false
]

{ #category : 'private' }
JSONataDateReader >> newEndsOf: anInteger from: aPosition [
	"When a part starts one digit earlier than before, it can end at the same places. They have failed already."

	| ends place lowest |
	ends := (parts at: anInteger) endsIn: self from: aPosition.
	(ends size > 1 and: [ ends first - ends last + 1 = ends size ]) ifFalse: [ ^ ends ].
	place := ends first * parts size + anInteger.
	lowest := tried at: place ifAbsent: [ nil ].
	tried at: place put: ends last.
	^ lowest ifNil: [ ends ] ifNotNil: [ lowest - 1 to: ends last by: -1 ]
]

{ #category : 'searching' }
JSONataDateReader >> occurrencesOf: aString [
	"Answer, for each position, whether the string starts there. This is the search of Knuth, Morris and Pratt."

	| result borders matched |
	result := Array new: folded size withAll: false.
	borders := self bordersOf: aString.
	matched := 0.
	folded doWithIndex: [ :character :index |
			[ matched > 0 and: [ matched = aString size or: [ (aString at: matched + 1) ~= character ] ] ] whileTrue: [
				matched := borders at: matched ].
			(aString at: matched + 1) = character ifTrue: [ matched := matched + 1 ].
			matched = aString size ifTrue: [ result at: index - matched + 1 put: true ] ].
	^ result
]

{ #category : 'reading' }
JSONataDateReader >> read [
	"Answer the text of each part, or nil if the text does not fit the parts."

	^ (self match: 1 from: 1) ifTrue: [
		  (1 to: parts size) collect: [ :index | text copyFrom: (starts at: index) to: (starts at: index + 1) - 1 ] ]
]

{ #category : 'private' }
JSONataDateReader >> runEndOf: aCharacterSet from: anInteger [

	| ends |
	ends := runEnds at: aCharacterSet ifAbsentPut: [ self runEndsOf: aCharacterSet ].
	^ ends at: anInteger ifAbsent: [ anInteger ]
]

{ #category : 'private' }
JSONataDateReader >> runEndsOf: aCharacterSet [
	"Answer, for each position, where the run of characters of the set that starts there ends."

	| ends end |
	ends := Array new: folded size.
	end := folded size + 1.
	folded size to: 1 by: -1 do: [ :index |
			| belongs |
			belongs := aCharacterSet includes: (folded at: index).
			ends at: index put: (belongs
					 ifTrue: [ end ]
					 ifFalse: [ index ]).
			belongs ifFalse: [ end := index ] ].
	^ ends
]

{ #category : 'initialization' }
JSONataDateReader >> setParts: aCollection text: aString evaluation: anEvaluation [

	parts := aCollection.
	text := aString.
	folded := self class fold: aString.
	evaluation := anEvaluation.
	runEnds := Dictionary new.
	occurrences := IdentityDictionary new.
	failures := Set new.
	tried := Dictionary new.
	starts := Array new: aCollection size + 1
]
