"
I am `/`.
"
Class {
	#name : 'JSONataDivisionNode',
	#superclass : 'JSONataArithmeticNode',
	#category : 'JSONata-Nodes',
	#package : 'JSONata',
	#tag : 'Nodes'
}

{ #category : 'accessing' }
JSONataDivisionNode class >> operator [

	^ '/'
]

{ #category : 'private - evaluating' }
JSONataDivisionNode >> calculate: aNumber with: anotherNumber [

	^ JSONataNumbers divide: aNumber by: anotherNumber
]
