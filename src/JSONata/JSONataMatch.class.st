"
I am what a regular expression matched. My offsets count UTF-16 units from 0. They come from the slots of the machine: a start and an end for the whole match, then for each group.
"
Class {
	#name : 'JSONataMatch',
	#superclass : 'Object',
	#instVars : [
		'units',
		'offsets'
	],
	#pools : [
		'JSONataConstants'
	],
	#category : 'JSONata-Patterns',
	#package : 'JSONata',
	#tag : 'Patterns'
}

{ #category : 'accessing' }
JSONataMatch >> end [

	^ offsets second
]

{ #category : 'accessing' }
JSONataMatch >> groups [
	"Answer the text of each group. The one that took no part is no value."

	^ (3 to: offsets size by: 2) collect: [ :slot | self textAt: slot ] as: JSONataList
]

{ #category : 'accessing' }
JSONataMatch >> start [

	^ offsets first
]

{ #category : 'accessing' }
JSONataMatch >> text [

	^ self textAt: 1
]

{ #category : 'private' }
JSONataMatch >> textAt: aSlot [

	| start stop |
	start := (offsets at: aSlot) ifNil: [ ^ Undefined ].
	stop := (offsets at: aSlot + 1) ifNil: [ ^ Undefined ].
	^ JSONataStrings joinSurrogates: (units copyFrom: start + 1 to: stop)
]

{ #category : 'initialization' }
JSONataMatch >> units: aString offsets: anArray [

	units := aString.
	offsets := anArray
]
