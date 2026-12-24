"
I am `<=`.
"
Class {
	#name : 'JSONataLessOrEqualNode',
	#superclass : 'JSONataComparisonNode',
	#category : 'JSONata-Nodes',
	#package : 'JSONata',
	#tag : 'Nodes'
}

{ #category : 'accessing' }
JSONataLessOrEqualNode class >> operator [

	^ '<='
]

{ #category : 'private - evaluating' }
JSONataLessOrEqualNode >> accepts: first before: second [

	^ first <= second
]
