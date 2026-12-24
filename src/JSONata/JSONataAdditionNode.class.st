"
I am `+`.
"
Class {
	#name : 'JSONataAdditionNode',
	#superclass : 'JSONataArithmeticNode',
	#category : 'JSONata-Nodes',
	#package : 'JSONata',
	#tag : 'Nodes'
}

{ #category : 'accessing' }
JSONataAdditionNode class >> operator [

	^ '+'
]

{ #category : 'private - evaluating' }
JSONataAdditionNode >> calculate: aNumber with: anotherNumber [

	^ aNumber + anotherNumber
]
