"
I am a condition, `test ? yes : no`. Only one of the branches is evaluated. Without the second one, I may answer no value.
"
Class {
	#name : 'JSONataConditionNode',
	#superclass : 'JSONataNode',
	#instVars : [
		'condition',
		'consequence',
		'alternative'
	],
	#category : 'JSONata-Nodes',
	#package : 'JSONata',
	#tag : 'Nodes'
}

{ #category : 'initialization' }
JSONataConditionNode >> if: aNode then: anotherNode else: aNodeOrNil [

	condition := aNode.
	consequence := anotherNode.
	alternative := aNodeOrNil
]

{ #category : 'accessing' }
JSONataConditionNode >> typeName [

	^ 'condition'
]

{ #category : 'evaluating' }
JSONataConditionNode >> valueOn: anObject in: aFrame [

	(self truthOf: (condition evaluate: anObject in: aFrame)) ifTrue: [ ^ consequence evaluate: anObject in: aFrame ].
	^ alternative ifNil: [ Undefined ] ifNotNil: [ alternative evaluate: anObject in: aFrame ]
]

{ #category : 'resolving' }
JSONataConditionNode >> withTailCalls [

	consequence := consequence inTailPosition.
	alternative ifNotNil: [ alternative := alternative inTailPosition ]
]
