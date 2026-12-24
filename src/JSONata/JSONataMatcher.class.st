"
I am what a regular expression answers. I look for the first match in a string, and I answer an object with `match`, `start`, `end`, `groups`, and `next`, the function that looks for the match after it.
"
Class {
	#name : 'JSONataMatcher',
	#superclass : 'JSONataFunction',
	#instVars : [
		'regex'
	],
	#category : 'JSONata-Functions',
	#package : 'JSONata',
	#tag : 'Functions'
}

{ #category : 'instance creation' }
JSONataMatcher class >> regex: aRegex [

	^ self new regex: aRegex
]

{ #category : 'matching' }
JSONataMatcher >> matchIn: units from: anInteger in: anEvaluation [
	"Answer an object for the first match, or Undefined. Positions count UTF-16 units, from 0."

	| match |
	match := regex matchIn: units from: anInteger evaluation: anEvaluation.
	match ifNil: [ ^ Undefined ].
	^ JSONataObject new
		  at: 'match' put: match text;
		  at: 'start' put: match start;
		  at: 'end' put: match end;
		  at: 'groups' put: match groups;
		  at: 'next' put: (JSONataNextMatch matcher: self subject: units index: match end);
		  yourself
]

{ #category : 'matching' }
JSONataMatcher >> nextMatchIn: units from: anInteger in: anEvaluation [
	"An empty match would be found again and again."

	| next |
	anInteger >= units size ifTrue: [ ^ Undefined ].
	next := self matchIn: units from: anInteger in: anEvaluation.
	(next ~~ Undefined and: [ (next at: 'match') isEmpty ]) ifTrue: [
			^ (JSONataError code: 'D1004')
				  value: regex pattern;
				  signal ].
	^ next
]

{ #category : 'accessing' }
JSONataMatcher >> parameterCount [
	"The string, and the index where to start."

	^ 2
]

{ #category : 'initialization' }
JSONataMatcher >> regex: aRegex [

	regex := aRegex
]

{ #category : 'applying' }
JSONataMatcher >> run: aCollection context: anObject in: aFrame [

	| arguments subject index |
	arguments := self fit: aCollection to: 2.
	arguments first == Undefined ifTrue: [ ^ Undefined ].
	arguments first isString ifFalse: [
			^ (JSONataError code: 'T0410')
				  value: arguments first;
				  index: 1;
				  signal ].
	subject := JSONataStrings unitsOf: arguments first.
	index := arguments second.
	index := (index isNumber and: [ JSONataNumbers isFinite: index ])
		         ifTrue: [ index truncated max: 0 ]
		         ifFalse: [ 0 ].
	^ self matchIn: subject from: index in: aFrame evaluation
]
