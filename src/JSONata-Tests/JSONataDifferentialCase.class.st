"
I am an expression that a program generated, with its input, and what the reference gives for them: the typed text of a value, or the code and the position of an error. `tools/generate.js` writes me as one line of JSON.
"
Class {
	#name : 'JSONataDifferentialCase',
	#superclass : 'Object',
	#instVars : [
		'json'
	],
	#category : 'JSONata-Tests-Differential',
	#package : 'JSONata-Tests',
	#tag : 'Differential'
}

{ #category : 'instance creation' }
JSONataDifferentialCase class >> from: aDictionary [

	^ self new setJSON: aDictionary
]

{ #category : 'running' }
JSONataDifferentialCase >> actual [
	"Every error that is not one of the language is a failure, and never what the case expects."

	^ [ JSONataCanonicalText of: (JSONata evaluate: self expression on: self input) ]
		  on: Error
		  do: [ :error |
				  error class == JSONataError
					  ifTrue: [ self textOfCode: error code position: (self hasPosition ifTrue: [ error position ]) ]
					  ifFalse: [ 'Failure: ' , error description ] ]
]

{ #category : 'accessing' }
JSONataDifferentialCase >> expected [
	"A counterexample may tell what this library gives instead of the reference."

	^ json at: 'here' ifAbsent: [ self referenceText ]
]

{ #category : 'accessing' }
JSONataDifferentialCase >> expression [

	^ json at: 'expression'
]

{ #category : 'testing' }
JSONataDifferentialCase >> hasPosition [
	"Answer whether the expected error says where it is."

	^ self isDifference or: [ (json at: 'position' ifAbsent: [ nil ]) isNotNil ]
]

{ #category : 'accessing' }
JSONataDifferentialCase >> input [

	^ (json at: 'input') ifNil: [ JSONata undefined ] ifNotNil: [ :text | JSONataTestReader fromString: text ]
]

{ #category : 'testing' }
JSONataDifferentialCase >> isDifference [
	"Answer whether this library gives something else than the reference on purpose."

	^ json includesKey: 'here'
]

{ #category : 'accessing' }
JSONataDifferentialCase >> json [

	^ json
]

{ #category : 'accessing' }
JSONataDifferentialCase >> number [
	"With the seed, it gives the case again."

	^ json at: 'number'
]

{ #category : 'printing' }
JSONataDifferentialCase >> printOn: aStream [

	super printOn: aStream.
	aStream << '(' << self expression << ')'
]

{ #category : 'running' }
JSONataDifferentialCase >> problem [
	"Answer a text that tells the difference, or nil."

	| actual |
	actual := self actual.
	^ actual = self expected ifFalse: [
			  '{1} instead of {2}' format: {
					  actual.
					  self expected } ]
]

{ #category : 'accessing' }
JSONataDifferentialCase >> reason [
	"Answer why this library differs from the reference."

	^ json at: 'reason'
]

{ #category : 'accessing' }
JSONataDifferentialCase >> referenceText [
	"Answer a typed text, or the code of an error with its position. The position is a question mark when the reference has none."

	^ json
		  at: 'value'
		  ifAbsent: [ json at: 'failure' ifAbsent: [ self textOfCode: (json at: 'code') position: (json at: 'position') ] ]
]

{ #category : 'initialization' }
JSONataDifferentialCase >> setJSON: aDictionary [

	json := aDictionary
]

{ #category : 'private' }
JSONataDifferentialCase >> textOfCode: aCode position: anInteger [

	^ '{1} at {2}' format: {
			  aCode.
			  (anInteger ifNil: [ '?' ]) }
]
