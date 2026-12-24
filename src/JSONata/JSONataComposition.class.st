"
I am two functions joined with `~>`: I give my argument to the first one, and its answer to the second one.
"
Class {
	#name : 'JSONataComposition',
	#superclass : 'JSONataFunction',
	#instVars : [
		'first',
		'second'
	],
	#category : 'JSONata-Functions',
	#package : 'JSONata',
	#tag : 'Functions'
}

{ #category : 'instance creation' }
JSONataComposition class >> of: aFunction then: anotherFunction [

	^ self new setFirst: aFunction second: anotherFunction
]

{ #category : 'accessing' }
JSONataComposition >> parameterCount [

	^ 1
]

{ #category : 'applying' }
JSONataComposition >> run: aCollection context: anObject in: aFrame [

	| value |
	value := first applyTo: (self fit: aCollection to: 1) context: nil in: aFrame.
	^ second invoke: { value } context: anObject in: aFrame
]

{ #category : 'initialization' }
JSONataComposition >> setFirst: aFunction second: anotherFunction [

	first := aFunction.
	second := anotherFunction
]
