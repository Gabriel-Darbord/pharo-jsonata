"
I am what `| pattern | update, deletion |` answers. I copy my argument, look for the pattern in the copy, and change the objects that it selects there. The argument is never changed.
"
Class {
	#name : 'JSONataTransformer',
	#superclass : 'JSONataFunction',
	#instVars : [
		'node',
		'frame'
	],
	#category : 'JSONata-Functions',
	#package : 'JSONata',
	#tag : 'Functions'
}

{ #category : 'instance creation' }
JSONataTransformer class >> node: aNode frame: aFrame [

	^ self new setNode: aNode frame: aFrame
]

{ #category : 'private - applying' }
JSONataTransformer >> copyOf: anObject in: aFrame [
	"The program can replace `$clone` in the expression that made me. What its function answers may be a part of the input, so it is copied again."

	| clone |
	clone := frame base lookup: #clone.
	clone jsonataTypeSymbol == $f ifFalse: [ ^ (node error: 'T2013') signal ].
	^ (JSONataCopier in: aFrame evaluation) visit: (clone isBuiltin
			   ifTrue: [ anObject ]
			   ifFalse: [ clone applyInsideTo: { anObject } context: nil in: aFrame ])
]

{ #category : 'accessing' }
JSONataTransformer >> parameterCount [

	^ 1
]

{ #category : 'applying' }
JSONataTransformer >> run: aCollection context: anObject in: aFrame [

	| subject copy |
	subject := (self fit: aCollection to: 1) first.
	subject == Undefined ifTrue: [ ^ Undefined ].
	copy := self copyOf: subject in: aFrame.
	node transform: copy in: (JSONataFrame in: frame evaluation: aFrame evaluation).
	^ copy
]

{ #category : 'initialization' }
JSONataTransformer >> setNode: aNode frame: aFrame [

	node := aNode.
	frame := aFrame.
	signature := JSONataSignature parse: '<(oa):o>'
]
