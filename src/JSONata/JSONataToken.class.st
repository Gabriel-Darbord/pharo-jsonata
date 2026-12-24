"
I am one token of an expression.

My `type` is one of #operator, #name, #variable, #string, #number, #value, #regex, #template, #templateText, #templateEnd and #end. `start` is my first character, counted from 1, and `position` is my last one, which is also the number of characters read when I ended.
"
Class {
	#name : 'JSONataToken',
	#superclass : 'Object',
	#instVars : [
		'type',
		'value',
		'start',
		'position'
	],
	#category : 'JSONata-Parsing',
	#package : 'JSONata',
	#tag : 'Parsing'
}

{ #category : 'instance creation' }
JSONataToken class >> type: aSymbol value: anObject from: start to: position [

	^ self new
		  setType: aSymbol
		  value: anObject
		  from: start
		  to: position
]

{ #category : 'accessing' }
JSONataToken >> id [
	"Answer what the tables of the parser know me by."

	^ self isOperator
		  ifTrue: [ value ]
		  ifFalse: [ type ]
]

{ #category : 'testing' }
JSONataToken >> isEnd [

	^ type == #end
]

{ #category : 'testing' }
JSONataToken >> isOperator [

	^ type == #operator
]

{ #category : 'testing' }
JSONataToken >> isOperator: aSymbol [

	^ value == aSymbol and: [ self isOperator ]
]

{ #category : 'accessing' }
JSONataToken >> position [

	^ position
]

{ #category : 'printing' }
JSONataToken >> printOn: aStream [

	super printOn: aStream.
	(aStream << '(' << type)
		<< ' ';
		print: value;
		<< ')'
]

{ #category : 'initialization' }
JSONataToken >> setType: aSymbol value: anObject from: aStart to: aPosition [

	type := aSymbol.
	value := anObject.
	start := aStart.
	position := aPosition
]

{ #category : 'accessing' }
JSONataToken >> start [

	^ start
]

{ #category : 'accessing' }
JSONataToken >> type [

	^ type
]

{ #category : 'evaluating' }
JSONataToken >> value [

	^ value
]
