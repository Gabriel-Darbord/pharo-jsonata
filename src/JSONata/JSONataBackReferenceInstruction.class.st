"
I accept again the text that a group matched, as `\1` does. A group that matched nothing yet gives an empty text.
"
Class {
	#name : 'JSONataBackReferenceInstruction',
	#superclass : 'JSONataPatternInstruction',
	#instVars : [
		'group',
		'isBackward',
		'ignoresCase'
	],
	#category : 'JSONata-Patterns',
	#package : 'JSONata',
	#tag : 'Patterns'
}

{ #category : 'initialization' }
JSONataBackReferenceInstruction >> group: anInteger isBackward: aBoolean ignoresCase: anotherBoolean [

	group := anInteger.
	isBackward := aBoolean.
	ignoresCase := anotherBoolean
]

{ #category : 'running' }
JSONataBackReferenceInstruction >> runIn: aMachine [

	| start stop |
	start := (aMachine slot: 2 * group + 1) ifNil: [ ^ next ].
	stop := (aMachine slot: 2 * group + 2) ifNil: [ ^ next ].
	^ (aMachine
		   acceptText: start
		   to: stop
		   isBackward: isBackward
		   ignoringCase: ignoresCase)
		  ifTrue: [ next ]
		  ifFalse: [ aMachine fail ]
]
