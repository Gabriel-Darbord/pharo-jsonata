"
I am `-`.
"
Class {
	#name : 'JSONataSubtractionNode',
	#superclass : 'JSONataArithmeticNode',
	#category : 'JSONata-Nodes',
	#package : 'JSONata',
	#tag : 'Nodes'
}

{ #category : 'accessing' }
JSONataSubtractionNode class >> operator [

	^ '-'
]

{ #category : 'private - evaluating' }
JSONataSubtractionNode >> calculate: aNumber with: anotherNumber [

	^ aNumber - anotherNumber
]
