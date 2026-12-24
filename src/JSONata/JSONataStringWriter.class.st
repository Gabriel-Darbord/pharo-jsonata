"
I write the text that the functions of the language make from a value. A number that is not whole is rounded to 15 significant digits, and an infinite one is refused.
"
Class {
	#name : 'JSONataStringWriter',
	#superclass : 'JSONataWriter',
	#instVars : [
		'evaluation'
	],
	#category : 'JSONata-Values',
	#package : 'JSONata',
	#tag : 'Values'
}

{ #category : 'converting' }
JSONataStringWriter class >> textOf: anObject indent: anInteger in: anEvaluation [
	"Answer the value as a string: a string is not quoted, and a function gives an empty one."

	| symbol |
	symbol := anObject jsonataTypeSymbol.
	symbol == $s ifTrue: [ ^ anObject asString ].
	symbol == $f ifTrue: [ ^ '' ].
	(symbol == $n and: [ (JSONataNumbers isFinite: anObject) not ]) ifTrue: [
			^ (JSONataError code: 'D3001')
				  value: anObject;
				  signal ].
	^ anEvaluation checkString: (self new
			   setEvaluation: anEvaluation;
			   maximumLevel: anEvaluation maximumDepth;
			   indent: anInteger;
			   write: anObject)
]

{ #category : 'initialization' }
JSONataStringWriter >> setEvaluation: anEvaluation [

	evaluation := anEvaluation
]

{ #category : 'visiting' }
JSONataStringWriter >> visitArray: aCollection [
	"The input is not an array of one array, it is that array."

	(aCollection isJSONataValue and: [ aCollection isJSONataSequence and: [ aCollection isWrapper ] ]) ifTrue: [
		^ self visit: aCollection first ].
	super visitArray: aCollection
]

{ #category : 'visiting' }
JSONataStringWriter >> visitNumber: aNumber [

	(JSONataNumbers isNumeric: aNumber) ifFalse: [ ^ stream << 'null' ].
	JSONataNumbers print: (JSONataNumbers roundToFifteenDigits: aNumber) on: stream
]

{ #category : 'visiting' }
JSONataStringWriter >> visitUndefined [

	stream << 'null'
]

{ #category : 'private' }
JSONataStringWriter >> writeItems: aCollection between: opening and: closing with: aBlock [
	"The same value can be at many places, so the text is measured while it grows."

	evaluation
		spend: aCollection size;
		checkStringSize: stream position.
	super
		writeItems: aCollection
		between: opening
		and: closing
		with: aBlock
]
