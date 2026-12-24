"
I am one part of a date picture: a text or a marker. I write my part of a date, and I tell where I can end when a text is read.
"
Class {
	#name : 'JSONataDatePart',
	#superclass : 'Object',
	#category : 'JSONata-Dates',
	#package : 'JSONata',
	#tag : 'Dates'
}

{ #category : 'initialization' }
JSONataDatePart >> beFollowedByNumber [
	"Digits come right after mine: only my width can tell where I end."

	
]

{ #category : 'reading' }
JSONataDatePart >> checkReadable [
	"Refuse to read, if I cannot do it."

	
]

{ #category : 'reading' }
JSONataDatePart >> endsIn: aReader from: anInteger [
	"Answer where I can end if I start there, the first to try before the others."

	^ self subclassResponsibility
]

{ #category : 'formatting' }
JSONataDatePart >> format: aMoment offset: anObject on: aStream [
	"Write my part of the date. The offset counts the minutes from UTC."

	self subclassResponsibility
]

{ #category : 'testing' }
JSONataDatePart >> isNumeric [

	^ false
]

{ #category : 'accessing' }
JSONataDatePart >> minimumSize [

	^ 1
]

{ #category : 'reading' }
JSONataDatePart >> read: aString into: components [
	"Give the components what the text tells."

	
]
