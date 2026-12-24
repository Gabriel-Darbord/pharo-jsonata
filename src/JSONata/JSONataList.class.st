"
I am a JSON array that the evaluation builds. Unlike my subclass JSONataSequence, I stay an array whatever my size: `[1]` is not 1.

When `isConstructed` is true, I come from an array constructor that is the first or the last step of a path, as in `Account.Order.[OrderID]`. The path then keeps me as one item, where it would take my items out of another array.

At the end of the evaluation I become an Array.
"
Class {
	#name : 'JSONataList',
	#superclass : 'OrderedCollection',
	#instVars : [
		'isConstructed'
	],
	#category : 'JSONata-Values',
	#package : 'JSONata',
	#tag : 'Values'
}

{ #category : 'initialization' }
JSONataList >> beConstructed [

	isConstructed := true
]

{ #category : 'testing' }
JSONataList >> isConstructed [

	^ isConstructed == true
]

{ #category : 'testing' }
JSONataList >> isJSONataValue [

	^ true
]

{ #category : 'converting' }
JSONataList >> jsonataAddTo: aSequence [
	"The array of a constructor at the end of a path is one value."

	isConstructed == true
		ifTrue: [ aSequence add: self ]
		ifFalse: [ aSequence addAll: self ]
]

{ #category : 'converting' }
JSONataList >> jsonataSingletonArray [

	^ isConstructed == true
		  ifTrue: [ (JSONataSequence with: self) jsonataSingletonArray ]
		  ifFalse: [ self ]
]
