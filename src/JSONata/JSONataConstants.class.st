"
I share the value `Undefined` with the classes that evaluate an expression: they compare with it at every step.
"
Class {
	#name : 'JSONataConstants',
	#superclass : 'SharedPool',
	#classVars : [
		'Undefined'
	],
	#category : 'JSONata-Values',
	#package : 'JSONata',
	#tag : 'Values'
}

{ #category : 'class initialization' }
JSONataConstants class >> initialize [

	Undefined := JSONataUndefined soleInstance
]
