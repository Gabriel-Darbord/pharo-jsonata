"
I am a marker of a date picture, such as `[MNn,3-3]`.

- `component` is the letter that tells what is shown: `M`.
- `presentation` tells how: `Nn`.
- `modifier` is a last letter among a, t, c and o, if there is one.
- `minimum` and `maximum` are the width after the comma, if there is one.
"
Class {
	#name : 'JSONataDateMarker',
	#superclass : 'JSONataDatePart',
	#instVars : [
		'component',
		'presentation',
		'modifier',
		'minimum',
		'maximum',
		'hasWidth'
	],
	#category : 'JSONata-Dates',
	#package : 'JSONata',
	#tag : 'Dates'
}

{ #category : 'private' }
JSONataDateMarker class >> classFor: aCharacter presentation: aString [

	aCharacter == $f ifTrue: [ ^ JSONataDateFractionMarker ].
	('Zz' includes: aCharacter) ifTrue: [ ^ JSONataDateZoneMarker ].
	^ (('Nn' includes: aString first) not and: [ 'YMDdFWwXxHhms' includes: aCharacter ])
		  ifTrue: [ JSONataDateNumberMarker ]
		  ifFalse: [ JSONataDateNameMarker ]
]

{ #category : 'instance creation' }
JSONataDateMarker class >> on: aString [
	"The string is what stands between the brackets, without spaces."

	| comma component presentation modifier widths |
	comma := aString lastIndexOf: $,.
	presentation := aString.
	comma = 0 ifFalse: [
			widths := self widthsFrom: (aString allButFirst: comma).
			presentation := aString first: comma - 1 ].
	component := aString ifNotEmpty: [ aString first ].
	presentation := presentation ifNotEmpty: [ presentation allButFirst ].
	(presentation size > 1 and: [ 'atco' includes: presentation last ]) ifTrue: [
			modifier := presentation last.
			presentation := presentation allButLast ].
	presentation ifEmpty: [ presentation := self presentationFor: component ].
	^ (self classFor: component presentation: presentation) new
		  setComponent: component
		  presentation: presentation
		  modifier: modifier
		  widths: widths
]

{ #category : 'private' }
JSONataDateMarker class >> presentationFor: aCharacter [
	"Answer how a component is shown when the picture does not tell."

	(aCharacter isCharacter and: [ 'YMDdFWwXxHhPmsfZzCE' includes: aCharacter ]) ifFalse: [
			^ (JSONataError code: 'D3132')
				  value: aCharacter asString;
				  signal ].
	('FPCE' includes: aCharacter) ifTrue: [ ^ 'n' ].
	('ms' includes: aCharacter) ifTrue: [ ^ '01' ].
	('Zz' includes: aCharacter) ifTrue: [ ^ '01:01' ].
	^ '1'
]

{ #category : 'private' }
JSONataDateMarker class >> widthFrom: aString [
	"A star, or a text that is no number, leaves the width free."

	| width |
	width := JSONataNumbers leadingIntegerOf: aString.
	(JSONataNumbers isNaN: width) ifTrue: [ ^ nil ].
	width > 100 ifTrue: [
			^ (JSONataError code: 'D3142')
				  value: aString;
				  signal ].
	^ width
]

{ #category : 'private' }
JSONataDateMarker class >> widthsFrom: aString [

	| dash |
	dash := aString indexOf: $-.
	^ dash = 0
		  ifTrue: [
				  {
					  (self widthFrom: aString).
					  nil } ]
		  ifFalse: [
				  {
					  (self widthFrom: (aString first: dash - 1)).
					  (self widthFrom: (aString allButFirst: dash)) } ]
]

{ #category : 'private' }
JSONataDateMarker >> refuseName [

	^ (JSONataError code: 'D3133')
		  value: component asString;
		  signal
]

{ #category : 'initialization' }
JSONataDateMarker >> setComponent: aCharacter presentation: aString modifier: anotherCharacter widths: anArrayOrNil [
	"The widths are nil when the picture gives none: this differs from the widths `*-*`, which are free."

	component := aCharacter.
	presentation := aString.
	modifier := anotherCharacter.
	hasWidth := anArrayOrNil isNotNil.
	anArrayOrNil ifNotNil: [ :widths |
			minimum := widths first.
			maximum := widths last ].
	self setPicture
]

{ #category : 'initialization' }
JSONataDateMarker >> setPicture [
	"Read the presentation."

	
]
