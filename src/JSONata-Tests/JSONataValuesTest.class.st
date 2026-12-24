"
I check what goes in and out of an evaluation: values of STONJSON, dictionaries, no value and null, and that the input stays as it was.
"
Class {
	#name : 'JSONataValuesTest',
	#superclass : 'JSONataTestCase',
	#category : 'JSONata-Tests-Unit',
	#package : 'JSONata-Tests',
	#tag : 'Unit'
}

{ #category : 'tests' }
JSONataValuesTest >> testInputIsNotChanged [

	| input text |
	input := self read: '{"a": [3, 1, 2], "o": {"b": [{"c": 1}, {"c": 1}]}}'.
	text := JSONataCanonicalText of: input.
	#( '$sort(a)' '$reverse(a)' '$append(a, 4)' '$merge([o, {"b": 1}])' 'a[]' 'o.b[]' '$distinct(o.b)' '[a, a]' 'o{"x": b}'
	   '$shuffle(a)' 'o.b.c[]' '$spread(o)' ) do: [ :source |
			JSONata evaluate: source on: input.
			self assert: source -> (JSONataCanonicalText of: input) equals: source -> text ]
]

{ #category : 'tests' }
JSONataValuesTest >> testKindsOfCollections [

	{
		Dictionary new.
		OrderedDictionary new.
		SmallDictionary new } do: [ :object |
			object at: 'a' put: 1.
			self assert: (JSONata evaluate: 'a + 1' on: object) equals: 2 ].
	{
		#( 1 2 ).
		(OrderedCollection with: 1 with: 2).
		(1 to: 2) } do: [ :array |
			self assert: (JSONata evaluate: '$sum($)' on: array) equals: 3.
			self assert: (JSONata evaluate: '$[1]' on: array) equals: 2 ]
]

{ #category : 'tests' }
JSONataValuesTest >> testNoInput [

	self deny: (JSONata evaluate: '$exists($)' on: JSONata undefined).
	self assert: (JSONata evaluate: '$ = null' on: nil)
]

{ #category : 'tests' }
JSONataValuesTest >> testOtherObject [

	| error |
	error := self errorOf: [ JSONata evaluate: 'x + 1' on: { ('x' -> Object new) } asDictionary ].
	self assert: error code equals: 'P2001'
]

{ #category : 'tests' }
JSONataValuesTest >> testResultIsOrdinary [
	"A writer of JSON accepts the result, whatever the expression made."

	| result |
	result := JSONata evaluate: '{"b": [1..2].($ * 2), "a": {"c": [x]}, "n": null, "q": 1/4}' on: nil.
	self assert: result class equals: OrderedDictionary.
	self assert: (result at: 'b') class equals: Array.
	self assert: (STONJSON toString: result) equals: '{"b":[2,4],"a":{"c":[]},"n":null,"q":0.25}'
]

{ #category : 'tests' }
JSONataValuesTest >> testSymbols [

	self assert: (JSONata evaluate: 'name & "!"' on: { (#name -> #ada) } asDictionary) equals: 'ada!'
]

{ #category : 'tests' }
JSONataValuesTest >> testUndefinedIsNotNull [

	self assert: (JSONata evaluate: 'x' on: Dictionary new) identicalTo: JSONata undefined.
	self assert: (JSONata evaluate: 'x' on: { ('x' -> nil) } asDictionary) isNil.
	self assert: JSONata undefined printString equals: 'undefined'
]

{ #category : 'tests' }
JSONataValuesTest >> testValuesOfSTONJSON [

	| input |
	input := STONJSON fromString: '{"a": [1, 2.5, null, true, {"b": "c"}]}'.
	self assert: (JSONata evaluate: 'a' on: input) equals: (input at: 'a').
	self assert: (JSONata evaluate: 'a[4].b' on: input) equals: 'c'.
	self assert: (JSONata evaluate: 'a[2]' on: input) equals: nil
]
