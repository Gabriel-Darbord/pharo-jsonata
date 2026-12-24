"
I am a node of the tree that the parser builds: an operator with its operands, exactly as they are written. JSONataResolver makes from me the nodes that can be evaluated.

`resolver` is the message of JSONataResolver that handles my kind of node. `token` is the token I come from, `left`, `right` and `parts` are my operands, and `start` and `stop` say which characters of the source I cover.
"
Class {
	#name : 'JSONataSyntaxNode',
	#superclass : 'Object',
	#instVars : [
		'resolver',
		'token',
		'start',
		'stop',
		'left',
		'right',
		'parts',
		'keepsArray'
	],
	#category : 'JSONata-Parsing',
	#package : 'JSONata',
	#tag : 'Parsing'
}

{ #category : 'instance creation' }
JSONataSyntaxNode class >> resolver: aSelector token: aToken [

	^ self new setResolver: aSelector token: aToken
]

{ #category : 'initialization' }
JSONataSyntaxNode >> beKeepingArray [

	keepsArray := true
]

{ #category : 'accessing' }
JSONataSyntaxNode >> from: aStart to: aStop [

	start := aStart.
	stop := aStop
]

{ #category : 'testing' }
JSONataSyntaxNode >> isLambdaKeyword [
	"Answer whether I am the word that starts the definition of a function."

	^ token type == #name and: [
		  resolver == #resolveName: and: [ token value = 'function' or: [ token value = (Character value: 16r3BB) asString ] ] ]
]

{ #category : 'testing' }
JSONataSyntaxNode >> isPlaceholder [

	^ resolver == #resolvePlaceholder:
]

{ #category : 'testing' }
JSONataSyntaxNode >> isVariable [

	^ resolver == #resolveVariable:
]

{ #category : 'initialization' }
JSONataSyntaxNode >> keepArray [
	"Empty brackets follow me, or my predicates: what I select stays an array, whatever its size. The mark goes to the expression that the predicates filter."

	| target |
	target := self.
	[ target resolver == #resolveFilter: ] whileTrue: [ target := target left ].
	target beKeepingArray
]

{ #category : 'testing' }
JSONataSyntaxNode >> keepsArray [

	^ keepsArray
]

{ #category : 'accessing' }
JSONataSyntaxNode >> left [

	^ left
]

{ #category : 'accessing' }
JSONataSyntaxNode >> left: aNode [

	left := aNode
]

{ #category : 'accessing' }
JSONataSyntaxNode >> parts [

	^ parts
]

{ #category : 'accessing' }
JSONataSyntaxNode >> parts: aCollection [

	parts := aCollection
]

{ #category : 'accessing' }
JSONataSyntaxNode >> position [

	^ token position
]

{ #category : 'printing' }
JSONataSyntaxNode >> printOn: aStream [

	super printOn: aStream.
	(aStream << '(' << (resolver allButFirst: 'resolve' size))
		<< ' ';
		print: token value;
		<< ')'
]

{ #category : 'accessing' }
JSONataSyntaxNode >> resolver [

	^ resolver
]

{ #category : 'accessing' }
JSONataSyntaxNode >> resolver: aSelector [

	resolver := aSelector
]

{ #category : 'accessing' }
JSONataSyntaxNode >> right [

	^ right
]

{ #category : 'accessing' }
JSONataSyntaxNode >> right: aNode [

	right := aNode
]

{ #category : 'initialization' }
JSONataSyntaxNode >> setResolver: aSelector token: aToken [

	resolver := aSelector.
	token := aToken.
	start := aToken start.
	stop := aToken position.
	keepsArray := false
]

{ #category : 'accessing' }
JSONataSyntaxNode >> start [

	^ start
]

{ #category : 'accessing' }
JSONataSyntaxNode >> stop [

	^ stop
]

{ #category : 'accessing' }
JSONataSyntaxNode >> token [

	^ token
]

{ #category : 'evaluating' }
JSONataSyntaxNode >> value [

	^ token value
]
