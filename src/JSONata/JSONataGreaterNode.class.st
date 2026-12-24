"
I am `>`.
"
Class {
	#name : 'JSONataGreaterNode',
	#superclass : 'JSONataComparisonNode',
	#category : 'JSONata-Nodes',
	#package : 'JSONata',
	#tag : 'Nodes'
}

{ #category : 'accessing' }
JSONataGreaterNode class >> operator [

	^ '>'
]

{ #category : 'private - evaluating' }
JSONataGreaterNode >> accepts: first before: second [

	^ first > second
]
