"
I am `>=`.
"
Class {
	#name : 'JSONataGreaterOrEqualNode',
	#superclass : 'JSONataComparisonNode',
	#category : 'JSONata-Nodes',
	#package : 'JSONata',
	#tag : 'Nodes'
}

{ #category : 'accessing' }
JSONataGreaterOrEqualNode class >> operator [

	^ '>='
]

{ #category : 'private - evaluating' }
JSONataGreaterOrEqualNode >> accepts: first before: second [

	^ first >= second
]
