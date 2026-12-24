"
I am `%`.
"
Class {
	#name : 'JSONataRemainderNode',
	#superclass : 'JSONataArithmeticNode',
	#category : 'JSONata-Nodes',
	#package : 'JSONata',
	#tag : 'Nodes'
}

{ #category : 'accessing' }
JSONataRemainderNode class >> operator [

	^ '%'
]

{ #category : 'private - evaluating' }
JSONataRemainderNode >> calculate: aNumber with: anotherNumber [

	^ JSONataNumbers remainderOf: aNumber by: anotherNumber
]
