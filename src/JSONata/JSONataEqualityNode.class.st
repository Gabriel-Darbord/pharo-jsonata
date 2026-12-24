"
I am `=`. Arrays and objects are equal when all that is in them is equal. When one side is no value, I answer false.
"
Class {
	#name : 'JSONataEqualityNode',
	#superclass : 'JSONataBinaryNode',
	#category : 'JSONata-Nodes',
	#package : 'JSONata',
	#tag : 'Nodes'
}

{ #category : 'accessing' }
JSONataEqualityNode class >> operator [

	^ '='
]

{ #category : 'private - evaluating' }
JSONataEqualityNode >> accepts: aBoolean [

	^ aBoolean
]

{ #category : 'evaluating' }
JSONataEqualityNode >> combine: anObject with: anotherObject in: aFrame [

	(anObject == Undefined or: [ anotherObject == Undefined ]) ifTrue: [ ^ false ].
	^ self accepts: (JSONataEquality is: anObject equalTo: anotherObject in: aFrame evaluation)
]
