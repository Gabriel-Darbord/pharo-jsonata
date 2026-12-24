"
I know how JavaScript sees a string, on my class side: as a list of UTF-16 units, where a character above U+FFFF takes two, called surrogates. Pharo sees characters.

The strings of an evaluation are Pharo strings. I am used where the difference shows: to order strings, to count the offsets of a match, to run a pattern, and to put together two halves of a character that an expression wrote or cut apart.

```smalltalk
(JSONataStrings unitsOf: (String with: (Character value: 16r1F600))) size	""2""
```
"
Class {
	#name : 'JSONataStrings',
	#superclass : 'Object',
	#category : 'JSONata-Values',
	#package : 'JSONata',
	#tag : 'Values'
}

{ #category : 'private' }
JSONataStrings class >> characterFrom: high with: low [

	^ Character value: (high asInteger - 16rD800 bitShift: 10) + (low asInteger - 16rDC00) + 16r10000
]

{ #category : 'comparing' }
JSONataStrings class >> compare: aString with: anotherString [
	"Answer -1, 0 or 1, for the order that JavaScript gives the strings: it compares their UTF-16 units."

	| left right |
	left := self unitsOf: aString.
	right := self unitsOf: anotherString.
	1 to: (left size min: right size) do: [ :index |
			| a b |
			a := left at: index.
			b := right at: index.
			a == b ifFalse: [ ^ (a asInteger - b asInteger) sign ] ].
	^ (left size - right size) sign
]

{ #category : 'testing' }
JSONataStrings class >> hasLoneSurrogate: aString [
	"The string has its pairs of surrogates joined already."

	^ aString isByteString not and: [
		  aString anySatisfy: [ :character | (self isHighSurrogate: character) or: [ self isLowSurrogate: character ] ] ]
]

{ #category : 'testing' }
JSONataStrings class >> isHighSurrogate: aCharacter [

	^ aCharacter asInteger between: 16rD800 and: 16rDBFF
]

{ #category : 'testing' }
JSONataStrings class >> isLowSurrogate: aCharacter [

	^ aCharacter asInteger between: 16rDC00 and: 16rDFFF
]

{ #category : 'converting' }
JSONataStrings class >> join: aString with: anotherString [
	"Answer both strings in one. Two halves of a character that meet become that character."

	aString ifEmpty: [ ^ anotherString ].
	anotherString ifEmpty: [ ^ aString ].
	^ ((self isHighSurrogate: aString last) and: [ self isLowSurrogate: anotherString first ])
		  ifTrue: [ self joinSurrogates: aString , anotherString ]
		  ifFalse: [ aString , anotherString ]
]

{ #category : 'converting' }
JSONataStrings class >> joinSurrogates: aString [
	"Answer the string with each pair of surrogates replaced by the character it stands for. A half that stands alone is kept."

	(aString isByteString or: [ (aString anySatisfy: [ :character | self isLowSurrogate: character ]) not ]) ifTrue: [ ^ aString ].
	^ String streamContents: [ :output |
			  | input |
			  input := aString readStream.
			  [ input atEnd ] whileFalse: [
					  | character |
					  character := input next.
					  ((self isHighSurrogate: character) and: [ input atEnd not and: [ self isLowSurrogate: input peek ] ])
						  ifTrue: [ output nextPut: (self characterFrom: character with: input next) ]
						  ifFalse: [ output nextPut: character ] ] ]
]

{ #category : 'converting' }
JSONataStrings class >> unitsOf: aString [
	"Answer the string with each character above U+FFFF replaced by its two surrogates."

	(aString isByteString or: [ (aString anySatisfy: [ :character | character asInteger > 16rFFFF ]) not ]) ifTrue: [ ^ aString ].
	^ String streamContents: [ :output |
			  aString do: [ :character |
					  | code |
					  code := character asInteger - 16r10000.
					  code < 0
						  ifTrue: [ output nextPut: character ]
						  ifFalse: [
								  output
									  nextPut: (Character value: 16rD800 + (code bitShift: -10));
									  nextPut: (Character value: 16rDC00 + (code bitAnd: 16r3FF)) ] ] ]
]
