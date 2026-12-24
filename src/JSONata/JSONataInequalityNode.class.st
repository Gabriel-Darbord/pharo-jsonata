"
I am `!=`. When one side is no value, I answer false, as `=` does.
"
Class {
	#name : 'JSONataInequalityNode',
	#superclass : 'JSONataEqualityNode',
	#category : 'JSONata-Nodes',
	#package : 'JSONata',
	#tag : 'Nodes'
}

{ #category : 'accessing' }
JSONataInequalityNode class >> operator [

	^ '!='
]

{ #category : 'private - evaluating' }
JSONataInequalityNode >> accepts: aBoolean [

	^ aBoolean not
]
