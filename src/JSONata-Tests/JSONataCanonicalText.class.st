"
I write a result as text, to compare it with one of the reference. I accept only the plain classes that an evaluation promises: any other object is an error. So an array of one element never looks like its element, and undefined never looks like null.

```smalltalk
JSONataCanonicalText of: { 1. nil. JSONata undefined }. ""'[1,null,undefined]'""
```
"
Class {
	#name : 'JSONataCanonicalText',
	#superclass : 'Object',
	#instVars : [
		'stream',
		'sortsKeys'
	],
	#category : 'JSONata-Tests-Support',
	#package : 'JSONata-Tests',
	#tag : 'Support'
}

{ #category : 'converting' }
JSONataCanonicalText class >> of: anObject [
	"The keys of an object stay in their order."

	^ self textOf: anObject sortingKeys: false
]

{ #category : 'converting' }
JSONataCanonicalText class >> sortedTextOf: anObject [
	"The keys of an object are sorted, for a comparison in which their order does not count."

	^ self textOf: anObject sortingKeys: true
]

{ #category : 'converting' }
JSONataCanonicalText class >> textOf: anObject sortingKeys: aBoolean [

	^ String streamContents: [ :stream |
			  self new
				  setStream: stream sortsKeys: aBoolean;
				  write: anObject ]
]

{ #category : 'initialization' }
JSONataCanonicalText >> setStream: aStream sortsKeys: aBoolean [

	stream := aStream.
	sortsKeys := aBoolean
]

{ #category : 'writing' }
JSONataCanonicalText >> write: anObject [

	anObject ifNil: [ ^ stream nextPutAll: 'null' ].
	anObject == JSONata undefined ifTrue: [ ^ stream nextPutAll: 'undefined' ].
	(anObject == true or: [ anObject == false ]) ifTrue: [ ^ stream print: anObject ].
	anObject isString ifTrue: [ ^ self writeString: anObject ].
	(anObject isInteger or: [ anObject isFloat ]) ifTrue: [ ^ JSONataNumbers print: anObject on: stream ].
	anObject class == Array ifTrue: [ ^ self writeArray: anObject ].
	anObject class == OrderedDictionary ifTrue: [ ^ self writeObject: anObject ].
	(anObject isKindOf: JSONataFunction) ifTrue: [ ^ stream nextPutAll: 'function' ].
	self error: 'A result must not hold ' , anObject class name
]

{ #category : 'writing' }
JSONataCanonicalText >> writeArray: anArray [

	stream nextPut: $[.
	anArray do: [ :element | self write: element ] separatedBy: [ stream nextPut: $, ].
	stream nextPut: $]
]

{ #category : 'writing' }
JSONataCanonicalText >> writeObject: aDictionary [

	| keys |
	keys := sortsKeys
		        ifTrue: [ aDictionary keys asArray sorted ]
		        ifFalse: [ aDictionary keys ].
	stream nextPut: ${.
	keys
		do: [ :key |
				self writeString: key.
				stream nextPut: $:.
				self write: (aDictionary at: key) ]
		separatedBy: [ stream nextPut: $, ].
	stream nextPut: $}
]

{ #category : 'writing' }
JSONataCanonicalText >> writeString: aString [
	"Everything outside ASCII is written as UTF-16 units."

	stream nextPut: $".
	(JSONataStrings unitsOf: aString) do: [ :unit |
			| code |
			code := unit asInteger.
			('"\' includes: unit) ifTrue: [ stream nextPut: $\ ].
			(code between: 32 and: 126)
				ifTrue: [ stream nextPut: unit ]
				ifFalse: [
						stream
							nextPutAll: '\u';
							nextPutAll: (code printPaddedWith: $0 to: 4 base: 16) asLowercase ] ].
	stream nextPut: $"
]
