"
I write and read dates as a picture says. A picture is a text with markers between brackets, such as `[D01] [MNn] [Y]`.

	(JSONataDatePicture on: '[D1o] [MNn] [Y]') format: 1521801216617 offset: 0 ""'23rd March 2018'""

Each marker is a component letter, a presentation, and sometimes a width after a comma.
"
Class {
	#name : 'JSONataDatePicture',
	#superclass : 'Object',
	#instVars : [
		'parts'
	],
	#classVars : [
		'Default'
	],
	#category : 'JSONata-Dates',
	#package : 'JSONata',
	#tag : 'Dates'
}

{ #category : 'accessing' }
JSONataDatePicture class >> default [
	"The format of ISO 8601, with milliseconds."

	^ Default ifNil: [ Default := self on: '[Y0001]-[M01]-[D01]T[H01]:[m01]:[s01].[f001][Z01:01t]' ]
]

{ #category : 'instance creation' }
JSONataDatePicture class >> on: aString [

	^ self new setPicture: aString
]

{ #category : 'initialization' }
JSONataDatePicture >> addMarkerFrom: aString at: anInteger [
	"Answer the position after the marker."

	| end marker |
	end := aString indexOf: $] startingAt: anInteger ifAbsent: [ ^ (JSONataError code: 'D3135') signal ].
	marker := JSONataDateMarker on: ((aString copyFrom: anInteger + 1 to: end - 1) reject: [ :character | character isSeparator ]).
	(marker isNumeric and: [ parts isNotEmpty ]) ifTrue: [ parts last beFollowedByNumber ].
	parts add: marker.
	^ end + 1
]

{ #category : 'initialization' }
JSONataDatePicture >> addText: aString [

	aString ifNotEmpty: [ parts add: (JSONataDateLiteral new text: (aString copyReplaceAll: ']]' with: ']')) ]
]

{ #category : 'private' }
JSONataDatePicture >> canFit: aString [
	"A long text with a long picture would take too much memory: such a text does not fit, as in the reference."

	^ (parts inject: 0 into: [ :sum :part | sum + part minimumSize ]) <= aString size and: [
		  aString size + 1 * parts size <= 1000000 ]
]

{ #category : 'formatting' }
JSONataDatePicture >> format: aNumber offset: anOffset [
	"The offset is a number such as -0530, for five hours and a half to the west of UTC."

	| minutes moment |
	minutes := (JSONataNumbers isFinite: anOffset)
		           ifTrue: [ (anOffset quo: 100) * 60 + (anOffset rem: 100) ]
		           ifFalse: [ anOffset ].
	moment := JSONataMoment at: aNumber + (minutes * 60000).
	^ String streamContents: [ :stream | parts do: [ :part | part format: moment offset: anOffset on: stream ] ]
]

{ #category : 'reading' }
JSONataDatePicture >> parse: aString in: anEvaluation [
	"Answer the milliseconds since the beginning of 1970, or nil if the text does not fit. Components that miss are taken from the time of the evaluation."

	| texts components |
	(self canFit: aString) ifFalse: [ ^ nil ].
	parts do: [ :part | part checkReadable ].
	texts := (JSONataDateReader parts: parts text: aString evaluation: anEvaluation) read.
	texts ifNil: [ ^ nil ].
	components := JSONataDateComponents now: (JSONataMoment at: anEvaluation timestamp).
	parts with: texts do: [ :part :text | part read: text into: components ].
	^ components isEmpty ifFalse: [ components milliseconds ]
]

{ #category : 'initialization' }
JSONataDatePicture >> setPicture: aString [
	"Two opening brackets stand for one that belongs to the text, and so do two closing brackets."

	| start position |
	parts := OrderedCollection new.
	start := 1.
	[ (position := aString indexOf: $[ startingAt: start) > 0 ] whileTrue: [
			self addText: (aString copyFrom: start to: position - 1).
			start := (aString at: position + 1 ifAbsent: [ nil ]) == $[
				         ifTrue: [
						         self addText: '['.
						         position + 2 ]
				         ifFalse: [ self addMarkerFrom: aString at: position ] ].
	self addText: (aString allButFirst: start - 1)
]
