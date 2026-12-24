"
I am `<`.
"
Class {
	#name : 'JSONataLessNode',
	#superclass : 'JSONataComparisonNode',
	#category : 'JSONata-Nodes',
	#package : 'JSONata',
	#tag : 'Nodes'
}

{ #category : 'accessing' }
JSONataLessNode class >> operator [

	^ '<'
]

{ #category : 'private - evaluating' }
JSONataLessNode >> accepts: first before: second [

	^ first < second
]
