"
I am the definition of a function, `function($x) { $x + 1 }`. My value is a JSONataClosure, which remembers the variables around me.
"
Class {
	#name : 'JSONataLambdaNode',
	#superclass : 'JSONataNode',
	#instVars : [
		'parameters',
		'signature',
		'body'
	],
	#category : 'JSONata-Nodes',
	#package : 'JSONata',
	#tag : 'Nodes'
}

{ #category : 'accessing' }
JSONataLambdaNode >> body [

	^ body
]

{ #category : 'accessing' }
JSONataLambdaNode >> parameters [

	^ parameters
]

{ #category : 'initialization' }
JSONataLambdaNode >> parameters: anArray signature: aSignature body: aNode [

	parameters := anArray.
	signature := aSignature.
	body := aNode
]

{ #category : 'accessing' }
JSONataLambdaNode >> signature [

	^ signature
]

{ #category : 'accessing' }
JSONataLambdaNode >> typeName [

	^ 'lambda'
]

{ #category : 'evaluating' }
JSONataLambdaNode >> valueOn: anObject in: aFrame [

	^ JSONataClosure node: self input: anObject frame: aFrame
]
