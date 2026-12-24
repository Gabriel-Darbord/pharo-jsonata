"
I compare this library with the reference on expressions that a program generated. The file comes from `tools/generate.js`: its first line tells how many cases follow, so a file that was cut is an error.

```smalltalk
| differential |
differential := JSONataDifferential on: JSONataDifferential sampleFile.
differential problems isEmpty	""true""
```

`problems` answers an association between a case and a text for each case that is not as expected. The file `known.json` lists the cases on which the two differ on purpose, by seed and number, with the reason. One of these that does not differ any more is a problem too. JSONataShrinker makes a case smaller.
"
Class {
	#name : 'JSONataDifferential',
	#superclass : 'Object',
	#instVars : [
		'header',
		'cases',
		'known'
	],
	#category : 'JSONata-Tests-Differential',
	#package : 'JSONata-Tests',
	#tag : 'Differential'
}

{ #category : 'accessing' }
JSONataDifferential class >> counterexamplesFile [

	^ self directory / 'counterexamples.jsonl'
]

{ #category : 'accessing' }
JSONataDifferential class >> directory [

	^ JSONataRepository directory / 'conformance' / 'differential'
]

{ #category : 'accessing' }
JSONataDifferential class >> knownDifferences [
	"Answer the reasons, by number, by seed."

	^ JSONataTestReader fromString: (self directory / 'known.json') contents
]

{ #category : 'instance creation' }
JSONataDifferential class >> on: aFile [

	^ self new readLines: aFile contents lines
]

{ #category : 'accessing' }
JSONataDifferential class >> sampleFile [

	^ self directory / 'sample.jsonl'
]

{ #category : 'accessing' }
JSONataDifferential >> cases [

	^ cases
]

{ #category : 'accessing' }
JSONataDifferential >> count [

	^ header at: 'count'
]

{ #category : 'running' }
JSONataDifferential >> problemOf: aCase [

	| problem |
	problem := aCase problem.
	(known includesKey: aCase number asString) ifFalse: [ ^ problem ].
	^ problem ifNil: [ 'It is no known difference any more' ] ifNotNil: [ nil ]
]

{ #category : 'running' }
JSONataDifferential >> problems [

	^ cases collect: [ :case | case -> (self problemOf: case) ] thenSelect: [ :each | each value isNotNil ]
]

{ #category : 'initialization' }
JSONataDifferential >> readLines: someLines [

	header := JSONataTestReader fromString: someLines first.
	cases := someLines allButFirst collect: [ :line | JSONataDifferentialCase from: (JSONataTestReader fromString: line) ].
	cases size = self count ifFalse: [
			JSONataSuiteError signal: ('{1} cases instead of {2}' format: {
						 cases size.
						 self count }) ].
	known := self class knownDifferences at: self seed asString ifAbsent: [ Dictionary new ]
]

{ #category : 'accessing' }
JSONataDifferential >> reference [
	"Answer the name and the version of what gave the expected results."

	^ header at: 'reference'
]

{ #category : 'accessing' }
JSONataDifferential >> seed [
	"The counterexamples come from no seed."

	^ header at: 'seed' ifAbsent: [ nil ]
]
