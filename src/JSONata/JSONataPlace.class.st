"
I am something that stands at a place of the source of an expression. I tell an error where it happened.

`position` counts the characters read when the token that made me ended, as the errors of the reference do. `start` and `stop` are the first and the last character I cover, counted from 1.
"
Class {
	#name : 'JSONataPlace',
	#superclass : 'Object',
	#instVars : [
		'source',
		'position',
		'start',
		'stop'
	],
	#pools : [
		'JSONataConstants'
	],
	#category : 'JSONata-Nodes',
	#package : 'JSONata',
	#tag : 'Nodes'
}

{ #category : 'errors' }
JSONataPlace >> error: aCode [
	"Answer an error at my place, not signalled yet."

	| error |
	error := JSONataError code: aCode.
	self locate: error.
	^ error
]

{ #category : 'accessing' }
JSONataPlace >> excerpt [
	"Answer the piece of the source that I stand for."

	^ source copyFrom: start to: stop
]

{ #category : 'initialization' }
JSONataPlace >> from: aStart to: aStop [

	start := aStart.
	stop := aStop
]

{ #category : 'errors' }
JSONataPlace >> locate: anError [
	"The error happened while my value was made."

	anError
		source: source;
		position: position;
		from: start to: stop
]

{ #category : 'errors' }
JSONataPlace >> locating: aBlock [
	"Evaluate the block. An error that does not know its place happened here."

	^ aBlock
		  on: JSONataError
		  do: [ :error |
				  error source ifNil: [ self locate: error ].
				  error pass ]
]

{ #category : 'accessing' }
JSONataPlace >> position [
	"Answer how many characters were read when the token that made me ended."

	^ position
]

{ #category : 'printing' }
JSONataPlace >> printOn: aStream [

	super printOn: aStream.
	start ifNotNil: [ aStream << '(' << self excerpt << ')' ]
]

{ #category : 'accessing' }
JSONataPlace >> source [

	^ source
]

{ #category : 'initialization' }
JSONataPlace >> source: aString position: anInteger from: aStart to: aStop [

	source := aString.
	position := anInteger.
	start := aStart.
	stop := aStop
]

{ #category : 'accessing' }
JSONataPlace >> start [
	"Answer the first character of the source that I cover."

	^ start
]

{ #category : 'accessing' }
JSONataPlace >> stop [

	^ stop
]
