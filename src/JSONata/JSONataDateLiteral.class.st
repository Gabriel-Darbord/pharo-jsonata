"
I am text between the markers of a date picture. When a date is read, the case of my letters does not matter.
"
Class {
	#name : 'JSONataDateLiteral',
	#superclass : 'JSONataDatePart',
	#instVars : [
		'text',
		'folded'
	],
	#category : 'JSONata-Dates',
	#package : 'JSONata',
	#tag : 'Dates'
}

{ #category : 'reading' }
JSONataDateLiteral >> endsIn: aReader from: anInteger [

	^ (aReader has: folded at: anInteger)
		  ifTrue: [ { (anInteger + folded size) } ]
		  ifFalse: [ #(  ) ]
]

{ #category : 'formatting' }
JSONataDateLiteral >> format: aMoment offset: anObject on: aStream [

	aStream nextPutAll: text
]

{ #category : 'accessing' }
JSONataDateLiteral >> minimumSize [

	^ text size
]

{ #category : 'initialization' }
JSONataDateLiteral >> text: aString [

	text := aString.
	folded := JSONataDateReader fold: aString
]
