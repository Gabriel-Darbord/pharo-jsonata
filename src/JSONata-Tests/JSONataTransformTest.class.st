"
I check the transform operator: it changes a copy, and neither the input nor what the copy shares with it.
"
Class {
	#name : 'JSONataTransformTest',
	#superclass : 'JSONataTestCase',
	#category : 'JSONata-Tests-Unit',
	#package : 'JSONata-Tests',
	#tag : 'Unit'
}

{ #category : 'tests' }
JSONataTransformTest >> testAliasedInput [
	"The same object can be at two places of the input. Only the place that the pattern selects changes."

	| shared input result |
	shared := self read: '{"b": 1}'.
	input := OrderedDictionary new
		         at: 'a' put: shared;
		         at: 'd' put: shared;
		         yourself.
	result := JSONata evaluate: '$ ~> |a|{"b": 2}|' on: input.
	self assert: (JSONataCanonicalText of: result) equals: '{"a":{"b":2},"d":{"b":1}}'.
	self assert: (shared at: 'b') equals: 1
]

{ #category : 'tests' }
JSONataTransformTest >> testInputStaysTheSame [

	| input before result |
	input := self read: '{"a": [{"b": 1}], "d": {"e": [1, {"f": 2}]}}'.
	before := JSONataCanonicalText of: input.
	result := JSONata evaluate: '$ ~> |a|{"b": 2}, "x"| ~> |d.e|{"f": 3}|' on: input.
	self assert: (JSONataCanonicalText of: input) equals: before.
	self assert: (JSONataCanonicalText of: result) equals: '{"a":[{"b":2}],"d":{"e":[1,{"f":3}]}}'
]

{ #category : 'tests' }
JSONataTransformTest >> testTwoUpdatesOfOneInput [

	self
		on: '{"a": {"b": 1}}'
		assertAll: #( '($f := |a|{"b": b + 1}|; [$f($).a.b, $f($).a.b, a.b])' '[2,2,1]' '($f := |a|{"b": b + 1}|; ($f ~> $f)($).a.b)'
			   '3' )
]

{ #category : 'tests' }
JSONataTransformTest >> testUnchangedSiblings [
	"What is not updated is equal to the input. It is a copy, so that a later change of the result does not reach the input."

	| input result |
	input := self read: '{"a": {"b": 1}, "d": {"e": [1, 2]}}'.
	result := JSONata evaluate: '$ ~> |a|{"b": 2}|' on: input.
	self assert: (JSONataCanonicalText of: (result at: 'd')) equals: '{"e":[1,2]}'.
	self deny: (result at: 'd') identicalTo: (input at: 'd').
	(result at: 'd') at: 'e' put: nil.
	self assert: (JSONataCanonicalText of: input) equals: '{"a":{"b":1},"d":{"e":[1,2]}}'
]

{ #category : 'tests' }
JSONataTransformTest >> testUpdate [

	self
		on: '{"a": [{"b": 1, "c": 2}, {"b": 3}], "d": {"b": 9}}'
		assertAll:
			#( '$ ~> |a|{"b": b * 10}|' '{"a":[{"b":10,"c":2},{"b":30}],"d":{"b":9}}' '$ ~> |a|{}, "c"|' '{"a":[{"b":1},{"b":3}],"d":{"b":9}}'
			   '$ ~> |a[0]|{"n": 1}, ["b", "c"]|' '{"a":[{"n":1},{"b":3}],"d":{"b":9}}' '$ ~> |**[b]|{"b": 0}|' '{"a":[{"b":0,"c":2},{"b":3}],"d":{"b":9}}'
			   '$ ~> |x|{"b": 0}|' '{"a":[{"b":1,"c":2},{"b":3}],"d":{"b":9}}' 'x ~> |a|{}|' 'undefined' 'd ~> |$|5|' 'T2011 9' 'd ~> |$|{}, 5|'
			   'T2012 13' )
]
