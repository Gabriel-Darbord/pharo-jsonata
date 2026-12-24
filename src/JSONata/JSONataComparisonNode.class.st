"
I am an operator that orders two numbers or two strings. When one side is no value, I am none either. My subclasses say in `accepts:before:` which order they want.
"
Class {
	#name : 'JSONataComparisonNode',
	#superclass : 'JSONataBinaryNode',
	#category : 'JSONata-Nodes',
	#package : 'JSONata',
	#tag : 'Nodes'
}

{ #category : 'private - evaluating' }
JSONataComparisonNode >> accepts: first before: second [

	^ self subclassResponsibility
]

{ #category : 'evaluating' }
JSONataComparisonNode >> combine: anObject with: anotherObject in: aFrame [

	| first second |
	first := anObject jsonataTypeSymbol.
	second := anotherObject jsonataTypeSymbol.
	(self orders: first) ifFalse: [ ^ self refuse: anObject ].
	(self orders: second) ifFalse: [
			^ self refuse: (first == $m
					   ifTrue: [ anObject ]
					   ifFalse: [ anotherObject ]) ].
	(first == $m or: [ second == $m ]) ifTrue: [ ^ Undefined ].
	first == second ifFalse: [
			^ (self error: 'T2009')
				  value: anObject;
				  value2: anotherObject;
				  signal ].
	^ first == $n
		  ifTrue: [ self accepts: (JSONataNumbers comparable: anObject) before: (JSONataNumbers comparable: anotherObject) ]
		  ifFalse: [ self accepts: (JSONataStrings compare: anObject with: anotherObject) before: 0 ]
]

{ #category : 'private - evaluating' }
JSONataComparisonNode >> orders: aCharacter [

	^ aCharacter == $n or: [ aCharacter == $s or: [ aCharacter == $m ] ]
]

{ #category : 'private - evaluating' }
JSONataComparisonNode >> refuse: anObject [

	^ (self error: 'T2010')
		  value: anObject;
		  signal
]
