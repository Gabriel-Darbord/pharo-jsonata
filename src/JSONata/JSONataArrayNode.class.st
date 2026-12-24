"
I am an array constructor, `[1, 2, a.b]`. The arrays that my items answer are opened, except those of another array constructor: `[[1, 2]]` is an array in an array.
"
Class {
	#name : 'JSONataArrayNode',
	#superclass : 'JSONataNode',
	#instVars : [
		'items'
	],
	#category : 'JSONata-Nodes',
	#package : 'JSONata',
	#tag : 'Nodes'
}

{ #category : 'testing' }
JSONataArrayNode >> isArrayConstructor [

	^ true
]

{ #category : 'accessing' }
JSONataArrayNode >> items: anArray [

	items := anArray
]

{ #category : 'accessing' }
JSONataArrayNode >> typeName [

	^ 'unary'
]

{ #category : 'evaluating' }
JSONataArrayNode >> valueOn: anObject in: aFrame [

	| result evaluation |
	result := JSONataList new.
	evaluation := aFrame evaluation.
	items do: [ :item |
			| value |
			value := item evaluate: anObject in: aFrame.
			value == Undefined ifFalse: [
					(item isArrayConstructor not and: [ value jsonataTypeSymbol == $a ])
						ifTrue: [ result addAll: value ]
						ifFalse: [ result add: value ].
					evaluation check: result ] ].
	isConstructed ifTrue: [ result beConstructed ].
	^ result
]
