"
I go through a value of any kind: the value sends me the message for its kind, such as `visitObject:`.

I count how deep I am, and I refuse a value that is nested deeper than `maximumLevel`, such as an array that contains itself: the error is P1003.
"
Class {
	#name : 'JSONataVisitor',
	#superclass : 'Object',
	#instVars : [
		'level',
		'maximumLevel'
	],
	#pools : [
		'JSONataConstants'
	],
	#category : 'JSONata-Values',
	#package : 'JSONata',
	#tag : 'Values'
}

{ #category : 'initialization' }
JSONataVisitor >> initialize [

	super initialize.
	level := 0.
	maximumLevel := 10000
]

{ #category : 'accessing' }
JSONataVisitor >> maximumLevel: anInteger [

	maximumLevel := anInteger
]

{ #category : 'visiting' }
JSONataVisitor >> nest: aBlock [
	"Evaluate the block, one level deeper."

	| result |
	level := level + 1.
	level > maximumLevel ifTrue: [
			^ (JSONataError code: 'P1003')
				  value: maximumLevel;
				  signal ].
	result := aBlock value.
	level := level - 1.
	^ result
]

{ #category : 'visiting' }
JSONataVisitor >> visit: anObject [

	^ anObject jsonataAccept: self
]

{ #category : 'visiting' }
JSONataVisitor >> visitArray: aCollection [

	^ self subclassResponsibility
]

{ #category : 'visiting' }
JSONataVisitor >> visitBoolean: aBoolean [

	^ self visitScalar: aBoolean
]

{ #category : 'visiting' }
JSONataVisitor >> visitFunction: aFunction [

	^ self visitScalar: aFunction
]

{ #category : 'visiting' }
JSONataVisitor >> visitNull [

	^ self visitScalar: nil
]

{ #category : 'visiting' }
JSONataVisitor >> visitNumber: aNumber [

	^ self visitScalar: aNumber
]

{ #category : 'visiting' }
JSONataVisitor >> visitObject: aDictionary [

	^ self subclassResponsibility
]

{ #category : 'visiting' }
JSONataVisitor >> visitScalar: anObject [
	"Unless a subclass says more, what has nothing inside it is treated here."

	^ self subclassResponsibility
]

{ #category : 'visiting' }
JSONataVisitor >> visitString: aString [

	^ self visitScalar: aString
]

{ #category : 'visiting' }
JSONataVisitor >> visitUndefined [

	^ self visitScalar: Undefined
]
