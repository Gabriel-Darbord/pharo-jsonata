"
I bind a variable to the position of each item, counted from 0, when `#$name` stands after a predicate.
"
Class {
	#name : 'JSONataIndexStage',
	#superclass : 'Object',
	#instVars : [
		'name'
	],
	#category : 'JSONata-Nodes',
	#package : 'JSONata',
	#tag : 'Nodes'
}

{ #category : 'instance creation' }
JSONataIndexStage class >> name: aSymbol [

	^ self new
		  name: aSymbol;
		  yourself
]

{ #category : 'evaluating' }
JSONataIndexStage >> apply: aTupleStream in: aFrame chained: aBoolean [

	| result |
	result := JSONataTupleStream new.
	aTupleStream doWithIndex: [ :tuple :number | result add: (tuple with: name bound: number - 1) ].
	^ result
]

{ #category : 'accessing' }
JSONataIndexStage >> excerpt [

	^ '#$' , name
]

{ #category : 'testing' }
JSONataIndexStage >> isFilter [

	^ false
]

{ #category : 'accessing' }
JSONataIndexStage >> name [

	^ name
]

{ #category : 'accessing' }
JSONataIndexStage >> name: aSymbol [

	name := aSymbol
]
