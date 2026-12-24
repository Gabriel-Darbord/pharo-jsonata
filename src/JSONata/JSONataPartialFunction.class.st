"
I am a function with some of its arguments already given, `$substring(?, 0, 3)`. `holes` tells which of the arguments are still to come.
When all the arguments are there, a function of the language and a registered block check them. A function that the expression defines does not, as in the reference.
"
Class {
	#name : 'JSONataPartialFunction',
	#superclass : 'JSONataFunction',
	#instVars : [
		'function',
		'arguments',
		'holes'
	],
	#category : 'JSONata-Functions',
	#package : 'JSONata',
	#tag : 'Functions'
}

{ #category : 'instance creation' }
JSONataPartialFunction class >> of: aFunction arguments: anArray holes: anotherArray [

	^ self new setFunction: aFunction arguments: anArray holes: anotherArray
]

{ #category : 'accessing' }
JSONataPartialFunction >> parameterCount [

	^ holes count: [ :isHole | isHole ]
]

{ #category : 'applying' }
JSONataPartialFunction >> run: aCollection context: anObject in: aFrame [

	| next all |
	next := 0.
	all := (1 to: function parameterCount)
		       collect: [ :index |
				       (holes at: index ifAbsent: [ false ])
					       ifTrue: [
							       next := next + 1.
							       aCollection at: next ifAbsent: [ Undefined ] ]
					       ifFalse: [ arguments at: index ifAbsent: [ Undefined ] ] ]
		       as: Array.
	^ function run: (function checkCompleted: all) context: Undefined in: aFrame
]

{ #category : 'initialization' }
JSONataPartialFunction >> setFunction: aFunction arguments: anArray holes: anotherArray [

	function := aFunction.
	arguments := anArray.
	holes := anotherArray first: (anotherArray size min: aFunction parameterCount)
]
