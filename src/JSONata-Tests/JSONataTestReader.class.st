"
I read JSON as JavaScript does: I keep the order of the keys, and I give each number the double that is nearest to it. The tests read their cases with me, so that a difference in a result never comes from the reader.

	(JSONataTestReader fromString: '{""b"": 1, ""a"": 0.1}') keys asArray >>> #('b' 'a')
"
Class {
	#name : 'JSONataTestReader',
	#superclass : 'STONReader',
	#category : 'JSONata-Tests-Support',
	#package : 'JSONata-Tests',
	#tag : 'Support'
}

{ #category : 'reading' }
JSONataTestReader class >> fromString: aString [

	^ (self on: aString readStream) next
]

{ #category : 'private' }
JSONataTestReader >> parseCharacterHex [
	"Half of a surrogate pair stays as it is."

	| value position |
	value := self parseCharacterHex4Value.
	(value between: 16rD800 and: 16rDBFF) ifFalse: [ ^ value asCharacter ].
	position := readStream position.
	(readStream next = $\ and: [ readStream next = $u ]) ifTrue: [
			| trail |
			trail := self parseCharacterHex4Value.
			(trail between: 16rDC00 and: 16rDFFF) ifTrue: [ ^ (value - 16rD800 * 16r400 + trail - 16rDC00 + 16r10000) asCharacter ] ].
	readStream position: position.
	^ value asCharacter
]

{ #category : 'parsing' }
JSONataTestReader >> parseMap [

	| map |
	map := OrderedDictionary new.
	self parseMapDo: [ :key :value | map at: key put: value ].
	^ map
]

{ #category : 'parsing-internal' }
JSONataTestReader >> parseNumber [

	| text |
	text := String streamContents: [ :stream |
		        [ readStream atEnd not and: [ '+-.0123456789eE' includes: readStream peek ] ] whileTrue: [
			        stream nextPut: readStream next ] ].
	self consumeWhitespace.
	^ JSONataNumbers parse: text
]
