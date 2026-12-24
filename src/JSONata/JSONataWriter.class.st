"
I write a value as JSON text, exactly as `JSON.stringify` of JavaScript does. The messages of the errors use me, and `$string` uses my subclass.

```smalltalk
JSONataWriter write: { 1. nil. 'a' }	""'[1,null,""""a""""]'""
```
"
Class {
	#name : 'JSONataWriter',
	#superclass : 'JSONataVisitor',
	#instVars : [
		'stream',
		'indent'
	],
	#category : 'JSONata-Values',
	#package : 'JSONata',
	#tag : 'Values'
}

{ #category : 'writing' }
JSONataWriter class >> beginningOf: anObject size: anInteger [
	"Answer the text of the value. A longer one is cut, and ends with three dots. Nothing after the cut is visited, so the size bounds the time and the depth too."

	| isWhole text |
	isWhole := false.
	text := String
		        streamContents: [ :stream |
				        self write: anObject on: stream.
				        isWhole := true ]
		        limitedTo: anInteger.
	^ isWhole
		  ifTrue: [ text ]
		  ifFalse: [ text , '...' ]
]

{ #category : 'writing' }
JSONataWriter class >> write: anObject [

	^ self new write: anObject
]

{ #category : 'writing' }
JSONataWriter class >> write: anObject on: aStream [

	self new
		stream: aStream;
		visit: anObject
]

{ #category : 'accessing' }
JSONataWriter >> indent: anInteger [
	"With more than zero, write each item on its own line, that many spaces further than its container."

	indent := anInteger
]

{ #category : 'initialization' }
JSONataWriter >> initialize [

	super initialize.
	indent := 0
]

{ #category : 'accessing' }
JSONataWriter >> stream: aStream [

	stream := aStream
]

{ #category : 'visiting' }
JSONataWriter >> visitArray: aCollection [

	self
		writeItems: aCollection
		between: '['
		and: ']'
		with: [ :item | self visit: item ]
]

{ #category : 'visiting' }
JSONataWriter >> visitBoolean: aBoolean [

	stream print: aBoolean
]

{ #category : 'visiting' }
JSONataWriter >> visitFunction: aFunction [

	stream << '""'
]

{ #category : 'visiting' }
JSONataWriter >> visitNull [

	stream << 'null'
]

{ #category : 'visiting' }
JSONataWriter >> visitNumber: aNumber [

	(JSONataNumbers isFinite: aNumber)
		ifTrue: [ JSONataNumbers print: aNumber on: stream ]
		ifFalse: [ stream << 'null' ]
]

{ #category : 'visiting' }
JSONataWriter >> visitObject: aDictionary [

	self
		writeItems: (JSONataObject keysOf: aDictionary)
		between: '{'
		and: '}'
		with: [ :key |
				self visitString: key.
				stream nextPut: $:.
				indent > 0 ifTrue: [ stream space ].
				self visit: (aDictionary at: key) ]
]

{ #category : 'visiting' }
JSONataWriter >> visitString: aString [

	stream nextPut: $".
	aString do: [ :character | self writeCharacter: character ].
	stream nextPut: $"
]

{ #category : 'visiting' }
JSONataWriter >> visitUndefined [

	stream << 'undefined'
]

{ #category : 'writing' }
JSONataWriter >> write: anObject [
	"Answer the text of the value."

	^ String streamContents: [ :output |
			  stream := output.
			  self visit: anObject ]
]

{ #category : 'private' }
JSONataWriter >> writeCharacter: aCharacter [

	| code |
	code := aCharacter asInteger.
	(code between: 32 and: 16rD7FF) ifTrue: [
			(aCharacter == $" or: [ aCharacter == $\ ]) ifTrue: [ stream nextPut: $\ ].
			^ stream nextPut: aCharacter ].
	code > 16rDFFF ifTrue: [ ^ stream nextPut: aCharacter ].
	#( 8 'b' 9 't' 10 'n' 12 'f' 13 'r' ) pairsDo: [ :escaped :letter | code = escaped ifTrue: [ ^ stream << $\ << letter ] ].
	stream << '\u'.
	stream << (code printPaddedWith: $0 to: 4 base: 16) asLowercase
]

{ #category : 'writing' }
JSONataWriter >> writeItems: aCollection between: opening and: closing with: aBlock [

	stream << opening.
	aCollection ifNotEmpty: [
			self nest: [
					aCollection
						do: [ :item |
								self writeLineBreak.
								aBlock value: item ]
						separatedBy: [ stream nextPut: $, ] ].
			self writeLineBreak ].
	stream << closing
]

{ #category : 'private' }
JSONataWriter >> writeLineBreak [

	indent > 0 ifFalse: [ ^ self ].
	stream nextPut: Character lf.
	level * indent timesRepeat: [ stream space ]
]
