"
I am the values that a step selects. I am not a JSON array yet, and what I become depends on my size, when the expression that made me ends:

- with no item, I am no value: undefined;
- with one item, I am that item, unless `keepsSingleton` is true because the expression holds `[]`;
- with more, I am an array of them.

`isWrapper` is true for the sequence that holds the input when the input is an array: `$` is then that array, and the path goes over its items.

```smalltalk
(JSONataSequence with: 3) jsonataCollapsed.	""3""
JSONataSequence new jsonataCollapsed	""undefined""
```
"
Class {
	#name : 'JSONataSequence',
	#superclass : 'JSONataList',
	#instVars : [
		'keepsSingleton',
		'isWrapper'
	],
	#category : 'JSONata-Values',
	#package : 'JSONata',
	#tag : 'Values'
}

{ #category : 'instance creation' }
JSONataSequence class >> wrapping: anArray [
	"Answer a sequence that makes one value of an array."

	^ (self with: anArray)
		  beWrapper;
		  yourself
]

{ #category : 'initialization' }
JSONataSequence >> beWrapper [

	isWrapper := true
]

{ #category : 'testing' }
JSONataSequence >> isJSONataSequence [

	^ true
]

{ #category : 'testing' }
JSONataSequence >> isWrapper [

	^ isWrapper == true
]

{ #category : 'converting' }
JSONataSequence >> jsonataCollapsed [

	self size > 1 ifTrue: [ ^ self ].
	self isEmpty ifTrue: [ ^ JSONataUndefined soleInstance ].
	^ keepsSingleton == true
		  ifTrue: [ self ]
		  ifFalse: [ self first ]
]

{ #category : 'converting' }
JSONataSequence >> jsonataCollapsedKeepingArray [

	keepsSingleton := true.
	^ self jsonataCollapsed
]

{ #category : 'converting' }
JSONataSequence >> jsonataSingletonArray [

	keepsSingleton := true
]

{ #category : 'initialization' }
JSONataSequence >> keepSingleton [

	keepsSingleton := true
]
