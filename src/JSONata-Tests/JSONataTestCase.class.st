"
I compare what expressions give with JSON texts. JSONataCanonicalText writes the values, so `null`, `undefined`, an array of one item and the item alone all differ.

A table holds an expression and its expected text by turns:

```smalltalk
self on: '{""a"": [1]}' assertAll: #( 'a' '1' 'a[]' '[1]' 'b' 'undefined' )
```
"
Class {
	#name : 'JSONataTestCase',
	#superclass : 'TestCase',
	#category : 'JSONata-Tests-Support',
	#package : 'JSONata-Tests',
	#tag : 'Support'
}

{ #category : 'support' }
JSONataTestCase >> assertAll: aTable [

	self on: nil assertAll: aTable
]

{ #category : 'support' }
JSONataTestCase >> errorOf: aBlock [
	"Answer the error of the library that the block signals."

	aBlock
		on: JSONataError
		do: [ :error | ^ error ].
	^ self fail: 'No error was signalled'
]

{ #category : 'support' }
JSONataTestCase >> on: aString assertAll: aTable [
	"Each comparison holds the expression too, so a failure shows it."

	aTable pairsDo: [ :expression :expected |
		self assert: expression -> (self textOf: expression on: aString) equals: expression -> expected ]
]

{ #category : 'support' }
JSONataTestCase >> read: aString [
	"Answer the value of a JSON text, whose keys keep their order. Nil stands for no input."

	^ aString ifNil: [ JSONata undefined ] ifNotNil: [ JSONataTestReader fromString: aString ]
]

{ #category : 'support' }
JSONataTestCase >> textOf: anExpression on: aString [
	"Answer the value as a text, or the code and the position of the error."

	^ [ JSONataCanonicalText of: (JSONata evaluate: anExpression on: (self read: aString)) ]
		  on: JSONataError
		  do: [ :error | String streamContents: [ :stream | stream << error code << ' ' << error position asString ] ]
]
