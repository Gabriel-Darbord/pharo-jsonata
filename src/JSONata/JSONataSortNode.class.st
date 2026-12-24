"
I am the step of a path that orders its items, `^(>price, name)`. Each term is an association from whether the order is descending to the expression to compare. Items that are equal for all the terms keep their order.
"
Class {
	#name : 'JSONataSortNode',
	#superclass : 'JSONataNode',
	#instVars : [
		'terms'
	],
	#category : 'JSONata-Nodes',
	#package : 'JSONata',
	#tag : 'Nodes'
}

{ #category : 'evaluating as a step' }
JSONataSortNode >> bareTuplesFor: aTupleStream orValues: aCollection in: aFrame [
	"The position variable is bound only when no step before me binds one, as in the reference."

	^ aTupleStream ifNil: [ self tuplesOf: (self valuesFor: aCollection in: aFrame) ] ifNotNil: [
			  JSONataTupleStream withAll:
				  (self sortEntries: (aTupleStream collect: [ :tuple | JSONataSortEntry tuple: tuple in: aFrame ] as: Array)) ]
]

{ #category : 'private - evaluating' }
JSONataSortNode >> compare: anObject with: anotherObject [

	| first second |
	first := anObject jsonataTypeSymbol.
	second := anotherObject jsonataTypeSymbol.
	('ns' includes: first) ifFalse: [ ^ self refuse: anObject ].
	('ns' includes: second) ifFalse: [ ^ self refuse: anotherObject ].
	first == second ifFalse: [
			^ (self error: 'T2007')
				  value: anObject;
				  value2: anotherObject;
				  signal ].
	first == $s ifTrue: [ ^ JSONataStrings compare: anObject with: anotherObject ].
	^ JSONataNumbers compare: anObject with: anotherObject
]

{ #category : 'private - evaluating' }
JSONataSortNode >> is: anEntry after: anotherEntry [
	"What has no value for a term goes last, in both orders."

	terms doWithIndex: [ :term :number |
			| first second order |
			first := anEntry keyAt: number from: term value.
			second := anotherEntry keyAt: number from: term value.
			first == Undefined
				ifTrue: [ second == Undefined ifFalse: [ ^ true ] ]
				ifFalse: [
						second == Undefined ifTrue: [ ^ false ].
						order := self compare: first with: second.
						order = 0 ifFalse: [
								^ order = (term key
									   ifTrue: [ -1 ]
									   ifFalse: [ 1 ]) ] ] ].
	^ false
]

{ #category : 'testing' }
JSONataSortNode >> isSort [

	^ true
]

{ #category : 'private - evaluating' }
JSONataSortNode >> refuse: anObject [

	^ (self error: 'T2008')
		  value: anObject;
		  signal
]

{ #category : 'private - evaluating' }
JSONataSortNode >> sortEntries: anArray [

	^ (JSONataMergeSort sort: anArray by: [ :a :b | self is: a after: b ]) collect: [ :entry | entry value ]
]

{ #category : 'accessing' }
JSONataSortNode >> terms: anArray [

	terms := anArray
]

{ #category : 'evaluating as a step' }
JSONataSortNode >> tuplesOf: aCollection [

	| result |
	result := JSONataTupleStream new.
	aCollection doWithIndex: [ :each :number |
			| tuple |
			tuple := JSONataTuple context: each.
			result add: (index ifNil: [ tuple ] ifNotNil: [ tuple with: index bound: number - 1 ]) ].
	^ result
]

{ #category : 'accessing' }
JSONataSortNode >> typeName [

	^ 'sort'
]

{ #category : 'evaluating as a step' }
JSONataSortNode >> valuesFor: aCollection in: aFrame [
	"Sort without my stages."

	aCollection size <= 1 ifTrue: [ ^ aCollection ].
	^ JSONataList withAll: (self sortEntries: (aCollection collect: [ :each | JSONataSortEntry value: each in: aFrame ] as: Array))
]

{ #category : 'evaluating as a step' }
JSONataSortNode >> valuesFor: aCollection in: aFrame isLast: aBoolean [

	| sorted |
	sorted := aFrame evaluation trace
		          ifNil: [ self valuesFor: aCollection in: aFrame ]
		          ifNotNil: [ :trace | trace stage: self value: [ self valuesFor: aCollection in: aFrame ] ].
	^ stages ifNil: [ sorted ] ifNotNil: [ self evaluateStages: sorted in: aFrame ]
]
