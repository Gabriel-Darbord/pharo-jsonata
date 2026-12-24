"
I write and read the percent encoding of URLs as JavaScript does. For a whole URL, the characters that separate its parts are left alone.

	(JSONataURLCodec forComponent encode: 'a/b é') >>> 'a%2Fb%20%C3%A9'
	(JSONataURLCodec forURL encode: 'a/b é') >>> 'a/b%20%C3%A9'

I answer nil when the text is malformed.
"
Class {
	#name : 'JSONataURLCodec',
	#superclass : 'Object',
	#instVars : [
		'reserved'
	],
	#category : 'JSONata-Formats',
	#package : 'JSONata',
	#tag : 'Formats'
}

{ #category : 'instance creation' }
JSONataURLCodec class >> forComponent [

	^ self new
		  reserved: '';
		  yourself
]

{ #category : 'instance creation' }
JSONataURLCodec class >> forURL [

	^ self new
		  reserved: ';/?:@&=+$,#';
		  yourself
]

{ #category : 'private' }
JSONataURLCodec >> byteFrom: aStream [
	"Answer the byte that `%` and two digits stand for, or nil."

	| digits |
	(aStream peekFor: $%) ifFalse: [ ^ nil ].
	digits := aStream next: (2 min: aStream size - aStream position).
	(digits size = 2 and: [ digits allSatisfy: [ :digit | JSONataNumbers is: digit digitIn: 16 ] ]) ifFalse: [ ^ nil ].
	^ Integer readFrom: digits asUppercase base: 16
]

{ #category : 'private' }
JSONataURLCodec >> characterFrom: aStream [
	"The shortest form is the only one allowed, and halves of a character are not."

	| first count code |
	first := (self byteFrom: aStream) ifNil: [ ^ nil ].
	first < 16r80 ifTrue: [ ^ Character value: first ].
	count := #( 16rC0 16rE0 16rF0 16rF8 ) findLast: [ :limit | first >= limit ].
	(count between: 1 and: 3) ifFalse: [ ^ nil ].
	code := first bitAnd: (16r3F bitShift: count negated).
	count timesRepeat: [
			| byte |
			byte := (self byteFrom: aStream) ifNil: [ ^ nil ].
			(byte bitAnd: 16rC0) = 16r80 ifFalse: [ ^ nil ].
			code := (code bitShift: 6) + (byte bitAnd: 16r3F) ].
	(code < (#( 16r80 16r800 16r10000 ) at: count) or: [ code > 16r10FFFF or: [ code between: 16rD800 and: 16rDFFF ] ]) ifTrue: [
		^ nil ].
	^ Character value: code
]

{ #category : 'decoding' }
JSONataURLCodec >> decode: aString [
	"Answer nil if the bytes are not UTF-8."

	^ String streamContents: [ :output |
			  | input |
			  input := aString readStream.
			  [ input atEnd ] whileFalse: [
					  input peek == $%
						  ifTrue: [
								  | start character |
								  start := input position.
								  character := (self characterFrom: input) ifNil: [ ^ nil ].
								  (reserved includes: character)
									  ifTrue: [ output nextPutAll: (aString copyFrom: start + 1 to: input position) ]
									  ifFalse: [ output nextPut: character ] ]
						  ifFalse: [ output nextPut: input next ] ] ]
]

{ #category : 'encoding' }
JSONataURLCodec >> encode: aString [
	"Answer nil if the string holds half of a character."

	| text |
	text := JSONataStrings joinSurrogates: aString.
	(JSONataStrings hasLoneSurrogate: text) ifTrue: [ ^ nil ].
	^ String streamContents: [ :stream |
			  text do: [ :character |
					  (self isKept: character)
						  ifTrue: [ stream nextPut: character ]
						  ifFalse: [
								  character asString utf8Encoded do: [ :byte |
										  stream nextPut: $%.
										  stream << (byte printPaddedWith: $0 to: 2 base: 16) ] ] ] ]
]

{ #category : 'private' }
JSONataURLCodec >> isKept: aCharacter [

	^ aCharacter asInteger < 128 and: [
		  aCharacter isAlphaNumeric or: [ ('-_.!~*''()' includes: aCharacter) or: [ reserved includes: aCharacter ] ] ]
]

{ #category : 'initialization' }
JSONataURLCodec >> reserved: aString [

	reserved := aString
]
