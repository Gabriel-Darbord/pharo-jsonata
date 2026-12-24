"
I collect the arrays and the objects that a value is made of, itself included. A transform uses me to refuse to change what is not in its copy.
"
Class {
	#name : 'JSONataContainersVisitor',
	#superclass : 'JSONataVisitor',
	#instVars : [
		'containers'
	],
	#category : 'JSONata-Values',
	#package : 'JSONata',
	#tag : 'Values'
}

{ #category : 'visiting' }
JSONataContainersVisitor class >> containersIn: anObject [

	| visitor |
	visitor := self new.
	visitor visit: anObject.
	^ visitor containers
]

{ #category : 'accessing' }
JSONataContainersVisitor >> containers [

	^ containers
]

{ #category : 'initialization' }
JSONataContainersVisitor >> initialize [

	super initialize.
	containers := IdentitySet new
]

{ #category : 'visiting' }
JSONataContainersVisitor >> visitArray: aCollection [

	self visitItems: aCollection of: aCollection
]

{ #category : 'private - visiting' }
JSONataContainersVisitor >> visitItems: aCollection of: anObject [

	(containers includes: anObject) ifTrue: [ ^ self ].
	containers add: anObject.
	self nest: [ aCollection do: [ :item | self visit: item ] ]
]

{ #category : 'visiting' }
JSONataContainersVisitor >> visitObject: aDictionary [

	self visitItems: aDictionary values of: aDictionary
]

{ #category : 'visiting' }
JSONataContainersVisitor >> visitScalar: anObject [
	"It contains nothing."

	
]
