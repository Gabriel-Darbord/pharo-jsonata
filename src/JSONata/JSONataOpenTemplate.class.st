"
I am a template string that the scanner has not left yet. I know the delimiter that closes it, and how many braces are open in its current expression: with none, the scanner reads text.
"
Class {
	#name : 'JSONataOpenTemplate',
	#superclass : 'Object',
	#instVars : [
		'closing',
		'depth'
	],
	#category : 'JSONata-Parsing',
	#package : 'JSONata',
	#tag : 'Parsing'
}

{ #category : 'instance creation' }
JSONataOpenTemplate class >> closedBy: aString [

	^ self new setClosing: aString
]

{ #category : 'accessing' }
JSONataOpenTemplate >> closing [

	^ closing
]

{ #category : 'testing' }
JSONataOpenTemplate >> isInText [

	^ depth = 0
]

{ #category : 'accessing' }
JSONataOpenTemplate >> readOperator: aSymbol [
	"Count the braces: the one that brings the count back to zero closes the expression and gives the text back."

	aSymbol == #'{' ifTrue: [ depth := depth + 1 ].
	aSymbol == #'}' ifTrue: [ depth := depth - 1 ]
]

{ #category : 'initialization' }
JSONataOpenTemplate >> setClosing: aString [

	closing := aString.
	depth := 0
]
