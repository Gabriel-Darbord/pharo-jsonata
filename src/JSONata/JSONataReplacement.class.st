"
I am the replacement text of `$replace` with a regular expression. In me, `$0` stands for the whole match, `$1` for its first group, and `$$` for a dollar.

	(JSONata evaluate: '$replace(""John Smith"", /(\w+)\s(\w+)/, ""$2, $1"")' on: nil) >>> 'Smith, John'

`$12` is the twelfth group if there are so many groups, or else the first one and a 2. A group that does not exist, or that took no part in the match, is empty. A dollar before anything else is a dollar.
"
Class {
	#name : 'JSONataReplacement',
	#superclass : 'Object',
	#instVars : [
		'template'
	],
	#pools : [
		'JSONataConstants'
	],
	#category : 'JSONata-Patterns',
	#package : 'JSONata',
	#tag : 'Patterns'
}

{ #category : 'instance creation' }
JSONataReplacement class >> template: aString [

	^ self new template: aString
]

{ #category : 'private' }
JSONataReplacement >> numberFrom: input upTo: maximum [
	"Answer the number of a group, or nil if no digit comes next. Read as many digits as the last group has, or one less if the number is then too large."

	| size digits number |
	size := maximum printString size.
	digits := String streamContents: [ :stream |
			          | start |
			          start := input position.
			          [ stream position < size and: [ input atEnd not and: [ input peek between: $0 and: $9 ] ] ] whileTrue: [
				          stream nextPut: input next ].
			          input position: start ].
	digits ifEmpty: [ ^ nil ].
	number := digits asInteger.
	(size > 1 and: [ number > maximum ]) ifTrue: [ number := (digits first: (digits size min: size - 1)) asInteger ].
	input skip: number printString size.
	^ number
]

{ #category : 'initialization' }
JSONataReplacement >> template: aString [

	template := aString
]

{ #category : 'evaluating' }
JSONataReplacement >> textFor: aMatch [
	"The match is an object with `match` and `groups`."

	^ String streamContents: [ :output |
			  | input |
			  input := template readStream.
			  [ input atEnd ] whileFalse: [
					  (input peekFor: $$)
						  ifTrue: [ self writeReferenceFrom: input for: aMatch on: output ]
						  ifFalse: [ output nextPut: input next ] ] ]
]

{ #category : 'private' }
JSONataReplacement >> writeReferenceFrom: input for: aMatch on: output [
	"The dollar was read already."

	| groups number group |
	(input peekFor: $$) ifTrue: [ ^ output nextPut: $$ ].
	(input peekFor: $0) ifTrue: [ ^ output nextPutAll: (aMatch at: 'match') ].
	groups := aMatch at: 'groups'.
	number := (self numberFrom: input upTo: groups size) ifNil: [ ^ output nextPut: $$ ].
	group := groups at: number ifAbsent: [ Undefined ].
	group == Undefined ifFalse: [ output nextPutAll: group ]
]
