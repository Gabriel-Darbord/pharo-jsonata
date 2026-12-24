"
I am one instruction of a compiled regular expression. `runIn:` does my work on a JSONataPatternMachine and answers the instruction to run after me: `next`, the one of another way, or what the machine answers when I fail. Nil stops the machine.
"
Class {
	#name : 'JSONataPatternInstruction',
	#superclass : 'Object',
	#instVars : [
		'next'
	],
	#category : 'JSONata-Patterns',
	#package : 'JSONata',
	#tag : 'Patterns'
}

{ #category : 'initialization' }
JSONataPatternInstruction >> next: anInstruction [

	next := anInstruction
]

{ #category : 'running' }
JSONataPatternInstruction >> runIn: aMachine [

	^ self subclassResponsibility
]
