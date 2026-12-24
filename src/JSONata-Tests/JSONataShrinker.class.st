"
I make a generated case smaller while this library and the reference still differ on it. It is a tool for a person who looks for the cause of a difference, and no test uses me.

In each round, `tools/shrink.js` writes every variant that is one step smaller, with what the reference gives for it. I take the smallest one that still differs. So I need Node, and the packages of `tools/package-lock.json`.

```
| differential |
differential := JSONataDifferential on: 'tools/out/cases.jsonl' asFileReference.
differential problems collect: [ :each |
	(JSONataShrinker for: each key seed: differential seed) shrink ]
```

`node:` tells where the command is, when it is not on the path of the image.
"
Class {
	#name : 'JSONataShrinker',
	#superclass : 'Object',
	#instVars : [
		'seed',
		'case',
		'choices',
		'node'
	],
	#category : 'JSONata-Tests-Differential',
	#package : 'JSONata-Tests',
	#tag : 'Differential'
}

{ #category : 'instance creation' }
JSONataShrinker class >> for: aCase seed: anInteger [

	^ self new setCase: aCase seed: anInteger
]

{ #category : 'accessing' }
JSONataShrinker >> node: aCommand [

	node := aCommand
]

{ #category : 'initialization' }
JSONataShrinker >> setCase: aCase seed: anInteger [

	case := aCase.
	seed := anInteger.
	choices := OrderedCollection with: aCase number.
	node := 'node'
]

{ #category : 'running' }
JSONataShrinker >> shrink [
	"Answer the smallest case found."

	| smaller |
	[ (smaller := self variants detect: [ :each | each problem isNotNil ] ifNone: [ nil ]) isNotNil ] whileTrue: [
			case := smaller.
			choices add: smaller number ].
	^ case
]

{ #category : 'private' }
JSONataShrinker >> variants [
	"The arguments of the command are integers only."

	| output script |
	output := FileReference newTempFilePrefix: 'jsonata' suffix: '.jsonl'.
	script := JSONataRepository directory / 'tools' / 'shrink.js'.
	^ [
		  LibC runCommand: ('{1} "{2}" {3} {4} > "{5}"' format: {
					   node.
					   script pathString.
					   seed asString.
					   (' ' join: (choices collect: [ :each | each asString ])).
					   output pathString }).
		  (JSONataDifferential on: output) cases ] ensure: [ output ensureDelete ]
]
