"
I am the absence of a value: what an expression answers when it selects nothing. JSON null is another thing, a value, which Pharo writes nil.

I have one instance, which `JSONata undefined` answers too.

```smalltalk
JSONata evaluate: 'missing' on: { ('a' -> nil) } asDictionary.	""undefined""
JSONata evaluate: 'a' on: { ('a' -> nil) } asDictionary	""nil""
```
"
Class {
	#name : 'JSONataUndefined',
	#superclass : 'Object',
	#classInstVars : [
		'soleInstance'
	],
	#category : 'JSONata-Values',
	#package : 'JSONata',
	#tag : 'Values'
}

{ #category : 'instance creation' }
JSONataUndefined class >> new [

	^ self soleInstance
]

{ #category : 'accessing' }
JSONataUndefined class >> soleInstance [

	^ soleInstance ifNil: [ soleInstance := super new ]
]

{ #category : 'visiting' }
JSONataUndefined >> jsonataAccept: aVisitor [

	^ aVisitor visitUndefined
]

{ #category : 'converting' }
JSONataUndefined >> jsonataAddTo: aSequence [
	"No value adds nothing."

	
]

{ #category : 'accessing' }
JSONataUndefined >> jsonataTypeSymbol [
	"m stands for missing."

	^ $m
]

{ #category : 'printing' }
JSONataUndefined >> printOn: aStream [

	aStream << 'undefined'
]
