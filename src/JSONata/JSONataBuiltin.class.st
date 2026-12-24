"
I am a function of the language, such as `$sum`. A method of a subclass of JSONataLibrary, marked with the pragma `jsonata:signature:`, does my work. Only these methods can be called from an expression.
"
Class {
	#name : 'JSONataBuiltin',
	#superclass : 'JSONataFunction',
	#instVars : [
		'name',
		'libraryClass',
		'selector',
		'arity'
	],
	#category : 'JSONata-Functions',
	#package : 'JSONata',
	#tag : 'Functions'
}

{ #category : 'instance creation' }
JSONataBuiltin class >> from: aPragma [
	"Answer the function that a method of a library implements."

	| arguments method |
	arguments := aPragma arguments.
	method := aPragma method.
	^ self new
		  setName: arguments first
		  library: method methodClass
		  selector: method selector
		  signature: (JSONataSignature parse: arguments second)
		  arity: (arguments at: 3 ifAbsent: [ method numArgs ]);
		  yourself
]

{ #category : 'accessing' }
JSONataBuiltin >> arity [
	"The reference does not count the arguments that have a default there."

	^ arity
]

{ #category : 'testing' }
JSONataBuiltin >> isBuiltin [

	^ true
]

{ #category : 'testing' }
JSONataBuiltin >> isVariadic [
	"Answer whether I take all the arguments as one array."

	^ signature parameters isNotEmpty and: [ signature parameters last isRepeated ]
]

{ #category : 'accessing' }
JSONataBuiltin >> name [

	^ name
]

{ #category : 'accessing' }
JSONataBuiltin >> parameterCount [

	^ selector numArgs
]

{ #category : 'printing' }
JSONataBuiltin >> printOn: aStream [

	super printOn: aStream.
	aStream << '($' << name << ')'
]

{ #category : 'applying' }
JSONataBuiltin >> run: aCollection context: anObject in: aFrame [
	"The selector comes from the pragma of a library, never from an expression."

	^ (libraryClass in: aFrame input: anObject) perform: selector withArguments: (self isVariadic
			   ifTrue: [ { aCollection } ]
			   ifFalse: [ self fit: aCollection to: selector numArgs ])
]

{ #category : 'accessing' }
JSONataBuiltin >> selector [

	^ selector
]

{ #category : 'initialization' }
JSONataBuiltin >> setName: aString library: aClass selector: aSelector signature: aSignature arity: anInteger [

	name := aString.
	libraryClass := aClass.
	selector := aSelector.
	signature := aSignature.
	arity := anInteger
]
