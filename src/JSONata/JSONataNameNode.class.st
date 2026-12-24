"
I am the name of a property. I answer its value in an object, and its values in all the objects of an array.
"
Class {
	#name : 'JSONataNameNode',
	#superclass : 'JSONataNode',
	#instVars : [
		'name'
	],
	#category : 'JSONata-Nodes',
	#package : 'JSONata',
	#tag : 'Nodes'
}

{ #category : 'evaluating' }
JSONataNameNode class >> value: aString of: anObject [
	"Answer the value of the property. `$lookup` uses me too."

	| symbol result |
	symbol := anObject jsonataTypeSymbol.
	symbol == $o ifTrue: [ ^ anObject at: aString ifAbsent: [ Undefined ] ].
	symbol == $a ifFalse: [ ^ Undefined ].
	result := JSONataSequence new.
	anObject do: [ :item |
			| value |
			value := self value: aString of: item.
			value == Undefined ifFalse: [
					value jsonataTypeSymbol == $a
						ifTrue: [ result addAll: value ]
						ifFalse: [ result add: value ] ] ].
	^ result
]

{ #category : 'accessing' }
JSONataNameNode >> name [

	^ name
]

{ #category : 'accessing' }
JSONataNameNode >> name: aString [

	name := aString
]

{ #category : 'resolving' }
JSONataNameNode >> seekParent: aSlot [

	self answerParent: aSlot
]

{ #category : 'accessing' }
JSONataNameNode >> typeName [

	^ 'name'
]

{ #category : 'evaluating' }
JSONataNameNode >> valueOn: anObject in: aFrame [

	^ self class value: name of: anObject
]
