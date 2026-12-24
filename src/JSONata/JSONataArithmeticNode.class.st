"
I am an operator between two numbers. When one side is no value, I am none either. My subclasses do the operation in `calculate:with:`.

The numbers are those of JSONataNumbers. A result outside the range of a double is infinite, as in JavaScript, and it is an error only when it is used.
"
Class {
	#name : 'JSONataArithmeticNode',
	#superclass : 'JSONataBinaryNode',
	#category : 'JSONata-Nodes',
	#package : 'JSONata',
	#tag : 'Nodes'
}

{ #category : 'private - evaluating' }
JSONataArithmeticNode >> calculate: aNumber with: anotherNumber [
	"Answer the exact result for integers, or the nearest double."

	^ self subclassResponsibility
]

{ #category : 'evaluating' }
JSONataArithmeticNode >> combine: anObject with: anotherObject in: aFrame [

	| first second |
	first := self operand: anObject refusal: 'T2001'.
	second := self operand: anotherObject refusal: 'T2002'.
	(first == Undefined or: [ second == Undefined ]) ifTrue: [ ^ Undefined ].
	^ JSONataNumbers normalize: (self calculate: first with: second)
]

{ #category : 'private - evaluating' }
JSONataArithmeticNode >> operand: anObject refusal: aCode [

	anObject == Undefined ifTrue: [ ^ anObject ].
	anObject isNumber ifFalse: [ ^ self refuse: anObject with: aCode ].
	anObject isFloat ifFalse: [ ^ JSONataNumbers normalize: anObject ].
	anObject isNaN ifTrue: [ ^ self refuse: anObject with: aCode ].
	anObject isInfinite ifTrue: [ ^ self refuse: anObject with: 'D1001' ].
	^ anObject
]

{ #category : 'private - evaluating' }
JSONataArithmeticNode >> refuse: anObject with: aCode [

	^ (self error: aCode)
		  value: anObject;
		  signal
]
