"
I am the outermost frame of an evaluation: the variables given to it, the root of the input as `$$`, and the functions. I have no frame around me.
"
Class {
	#name : 'JSONataBaseFrame',
	#superclass : 'JSONataFrame',
	#instVars : [
		'bindings'
	],
	#category : 'JSONata-Evaluation',
	#package : 'JSONata',
	#tag : 'Evaluation'
}

{ #category : 'instance creation' }
JSONataBaseFrame class >> evaluation: anEvaluation bindings: aDictionary [
	"The dictionary is mine from now on: a variable bound outside any block goes there."

	^ self new setEvaluation: anEvaluation bindings: aDictionary
]

{ #category : 'accessing' }
JSONataBaseFrame >> base [

	^ self
]

{ #category : 'accessing' }
JSONataBaseFrame >> bind: aSymbol to: anObject [

	bindings at: aSymbol put: anObject
]

{ #category : 'accessing' }
JSONataBaseFrame >> lookup: aSymbol [
	"A name that nothing binds can be a function of the language."

	^ bindings at: aSymbol ifAbsent: [ JSONataLibrary at: aSymbol ]
]

{ #category : 'initialization' }
JSONataBaseFrame >> setEvaluation: anEvaluation bindings: aDictionary [

	evaluation := anEvaluation.
	bindings := aDictionary
]
