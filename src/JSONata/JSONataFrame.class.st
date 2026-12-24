"
I hold the variables that a block, a call of a function, or the item of a path binds, and I know the frame around me.

The arrays of names and values can belong to someone else, such as a JSONataTuple: I replace them when I bind a variable, I do not change them.
"
Class {
	#name : 'JSONataFrame',
	#superclass : 'Object',
	#instVars : [
		'parent',
		'evaluation',
		'names',
		'values'
	],
	#pools : [
		'JSONataConstants'
	],
	#category : 'JSONata-Evaluation',
	#package : 'JSONata',
	#tag : 'Evaluation'
}

{ #category : 'instance creation' }
JSONataFrame class >> in: aFrame [

	^ self in: aFrame names: #(  ) values: #(  )
]

{ #category : 'instance creation' }
JSONataFrame class >> in: aFrame evaluation: anEvaluation [

	^ self
		  in: aFrame
		  evaluation: anEvaluation
		  names: #(  )
		  values: #(  )
]

{ #category : 'instance creation' }
JSONataFrame class >> in: aFrame evaluation: anEvaluation names: anArray values: anotherArray [
	"A function can be called by another evaluation than the one that made the frame around it."

	^ self new
		  setParent: aFrame
		  evaluation: anEvaluation
		  names: anArray
		  values: anotherArray
]

{ #category : 'instance creation' }
JSONataFrame class >> in: aFrame names: anArray values: anotherArray [

	^ self
		  in: aFrame
		  evaluation: aFrame evaluation
		  names: anArray
		  values: anotherArray
]

{ #category : 'instance creation' }
JSONataFrame class >> in: aFrame tuple: aTuple [

	^ self in: aFrame names: aTuple names values: aTuple values
]

{ #category : 'accessing' }
JSONataFrame >> base [
	"Answer the outermost frame around me."

	^ parent base
]

{ #category : 'accessing' }
JSONataFrame >> bind: aSymbol to: anObject [

	| index |
	index := names identityIndexOf: aSymbol.
	index = 0
		ifTrue: [
				names := names copyWith: aSymbol.
				values := values copyWith: anObject ]
		ifFalse: [
				values := values copy.
				values at: index put: anObject ]
]

{ #category : 'accessing' }
JSONataFrame >> evaluation [

	^ evaluation
]

{ #category : 'accessing' }
JSONataFrame >> lookup: aSymbol [
	"Answer the value of the variable, or Undefined. The last one of a name counts."

	names size to: 1 by: -1 do: [ :index | (names at: index) == aSymbol ifTrue: [ ^ values at: index ] ].
	^ parent lookup: aSymbol
]

{ #category : 'initialization' }
JSONataFrame >> setParent: aFrame evaluation: anEvaluation names: anArray values: anotherArray [

	parent := aFrame.
	evaluation := anEvaluation.
	names := anArray.
	values := anotherArray
]
