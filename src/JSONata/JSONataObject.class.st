"
I am an object that the evaluation builds. My class tells me from the dictionaries of the input, which nobody may change. At the end of the evaluation I become an OrderedDictionary.

My class side also knows the order of the keys of any object: as in JavaScript, the keys that are array indexes come first, in increasing order, then the others in the order they were added.

```smalltalk
JSONataObject keysOf: (OrderedDictionary with: 'b' -> 1 with: '2' -> 1 with: '1' -> 1)	""#('1' '2' 'b')""
```
"
Class {
	#name : 'JSONataObject',
	#superclass : 'OrderedDictionary',
	#category : 'JSONata-Values',
	#package : 'JSONata',
	#tag : 'Values'
}

{ #category : 'private' }
JSONataObject class >> isIndex: aString [
	"Answer whether the key names an index of a JavaScript array: a whole number below 2 raisedTo: 32, without a leading zero."

	(aString isNotEmpty and: [ aString first between: $0 and: $9 ]) ifFalse: [ ^ false ].
	aString size = 1 ifTrue: [ ^ true ].
	(aString first == $0 or: [ aString size > 10 ]) ifTrue: [ ^ false ].
	^ (aString allSatisfy: [ :character | character between: $0 and: $9 ]) and: [ aString asInteger < 4294967295 ]
]

{ #category : 'accessing' }
JSONataObject class >> keysOf: aDictionary [
	"Answer the keys in the order JavaScript gives them."

	| keys indexes hasIndex |
	keys := aDictionary keys.
	hasIndex := false.
	keys do: [ :key |
			key isString ifFalse: [
					^ (JSONataError code: 'P2001')
						  value: key class name;
						  signal ].
			hasIndex := hasIndex or: [ self isIndex: key ] ].
	hasIndex ifFalse: [ ^ keys ].
	indexes := keys select: [ :key | self isIndex: key ].
	^ (indexes sorted: [ :a :b | a asInteger < b asInteger ]) , (keys reject: [ :key | self isIndex: key ])
]

{ #category : 'testing' }
JSONataObject >> isJSONataValue [

	^ true
]
