"
I am `*`.
"
Class {
	#name : 'JSONataMultiplicationNode',
	#superclass : 'JSONataArithmeticNode',
	#category : 'JSONata-Nodes',
	#package : 'JSONata',
	#tag : 'Nodes'
}

{ #category : 'accessing' }
JSONataMultiplicationNode class >> operator [

	^ '*'
]

{ #category : 'private - evaluating' }
JSONataMultiplicationNode >> calculate: aNumber with: anotherNumber [

	^ JSONataNumbers multiply: aNumber by: anotherNumber
]
