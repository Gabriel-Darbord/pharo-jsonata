"
I am the values that a path selects when it also binds variables, with `@`, `#` or `%`. My items are JSONataTuple: each one holds a value with the variables bound on the way to it.
"
Class {
	#name : 'JSONataTupleStream',
	#superclass : 'JSONataSequence',
	#category : 'JSONata-Values',
	#package : 'JSONata',
	#tag : 'Values'
}

{ #category : 'accessing' }
JSONataTupleStream >> contexts [
	"Answer the values without their variables."

	^ self collect: [ :tuple | tuple context ] as: JSONataSequence
]

{ #category : 'testing' }
JSONataTupleStream >> isJSONataTupleStream [

	^ true
]

{ #category : 'converting' }
JSONataTupleStream >> jsonataCollapsed [
	"The path that made me still needs my variables."

	^ self
]

{ #category : 'converting' }
JSONataTupleStream >> jsonataCollapsedKeepingArray [

	^ self
]
