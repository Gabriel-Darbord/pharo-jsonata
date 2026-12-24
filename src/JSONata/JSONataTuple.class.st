"
I am one value of a JSONataTupleStream, my `context`, with the variables that the steps of the path have bound on the way: `names` and `values` go together.

Nobody changes me. A step that binds one more variable makes a copy, so two tuples that come from the same one do not disturb each other.
"
Class {
	#name : 'JSONataTuple',
	#superclass : 'Object',
	#instVars : [
		'context',
		'names',
		'values'
	],
	#category : 'JSONata-Values',
	#package : 'JSONata',
	#tag : 'Values'
}

{ #category : 'instance creation' }
JSONataTuple class >> context: anObject [

	^ self context: anObject names: #(  ) values: #(  )
]

{ #category : 'instance creation' }
JSONataTuple class >> context: anObject names: anArray values: anotherArray [

	^ self new setContext: anObject names: anArray values: anotherArray
]

{ #category : 'instance creation' }
JSONataTuple class >> merging: aCollection in: anEvaluation [
	"Answer one tuple for the tuples of a group: each variable, and the context, puts its values together."

	| contexts variables accumulators |
	aCollection size = 1 ifTrue: [ ^ aCollection first ].
	contexts := JSONataAccumulator in: anEvaluation.
	variables := aCollection first names.
	accumulators := variables collect: [ :variable | JSONataAccumulator in: anEvaluation ].
	aCollection do: [ :tuple |
			contexts add: tuple context.
			variables with: accumulators do: [ :variable :accumulator | accumulator add: (tuple at: variable) ] ].
	^ self context: contexts value names: variables values: (accumulators collect: [ :accumulator | accumulator value ])
]

{ #category : 'accessing' }
JSONataTuple >> at: aName [

	^ values at: (names identityIndexOf: aName)
]

{ #category : 'accessing' }
JSONataTuple >> context [

	^ context
]

{ #category : 'copying' }
JSONataTuple >> mergedWith: aTuple [
	"Answer a tuple with the context of the other one, and the variables of both. Its variables win."

	| merged |
	names ifEmpty: [ ^ aTuple ].
	merged := self withContext: aTuple context.
	aTuple names with: aTuple values do: [ :name :value | merged := merged with: name bound: value ].
	^ merged
]

{ #category : 'accessing' }
JSONataTuple >> names [

	^ names
]

{ #category : 'initialization' }
JSONataTuple >> setContext: anObject names: anArray values: anotherArray [

	context := anObject.
	names := anArray.
	values := anotherArray
]

{ #category : 'accessing' }
JSONataTuple >> values [

	^ values
]

{ #category : 'copying' }
JSONataTuple >> with: aName bound: anObject [

	| index |
	index := names identityIndexOf: aName.
	^ index = 0
		  ifTrue: [ self class context: context names: (names copyWith: aName) values: (values copyWith: anObject) ]
		  ifFalse: [
				  self class context: context names: names values: (values copy
						   at: index put: anObject;
						   yourself) ]
]

{ #category : 'copying' }
JSONataTuple >> withContext: anObject [

	^ self class context: anObject names: names values: values
]
