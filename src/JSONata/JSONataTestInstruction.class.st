"
I look at the place without going past anything: `^`, `$`, `\b` and `\B`. The block `test` gets the machine and answers a Boolean.
"
Class {
	#name : 'JSONataTestInstruction',
	#superclass : 'JSONataPatternInstruction',
	#instVars : [
		'test'
	],
	#category : 'JSONata-Patterns',
	#package : 'JSONata',
	#tag : 'Patterns'
}

{ #category : 'running' }
JSONataTestInstruction >> runIn: aMachine [

	^ (test value: aMachine)
		  ifTrue: [ next ]
		  ifFalse: [ aMachine fail ]
]

{ #category : 'initialization' }
JSONataTestInstruction >> test: aBlock [

	test := aBlock
]
