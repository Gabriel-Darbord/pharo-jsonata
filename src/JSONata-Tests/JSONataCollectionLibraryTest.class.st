"
I check the functions on arrays and objects, the aggregates, and the functions that take a function.
"
Class {
	#name : 'JSONataCollectionLibraryTest',
	#superclass : 'JSONataTestCase',
	#category : 'JSONata-Tests-Unit',
	#package : 'JSONata-Tests',
	#tag : 'Unit'
}

{ #category : 'tests' }
JSONataCollectionLibraryTest >> testAggregates [

	self assertAll:
		#( '$sum([1, 2.5])' '3.5' '$sum(4)' '4' '$sum([])' '0' '$sum(x)' 'undefined' '$sum([1, "a"])' 'T0412 5' '$max([1, 3, 2])'
		   '3' '$min([])' 'undefined' '$average([1, 2])' '1.5' '$count([1, [2, 3]])' '2' )
]

{ #category : 'tests' }
JSONataCollectionLibraryTest >> testArrays [

	self assertAll:
		#( '$append([1], 2)' '[1,2]' '$append(1, x)' '1' '$append(x, [1])' '[1]' '$reverse([1, 2, 3])' '[3,2,1]' '$distinct([1, "1", 1, {"a": 1}, {"a": 1}])'
		   '[1,"1",{"a":1}]' '$zip([1, 2], [3, 4, 5])' '[[1,3],[2,4]]' '$reverse(1)' '[1]' )
]

{ #category : 'tests' }
JSONataCollectionLibraryTest >> testBooleans [

	self assertAll:
		#( '$boolean([])' 'false' '$boolean([0])' 'false' '$boolean([0, 1])' 'true' '$boolean({})' 'false' '$boolean("0")'
		   'true' '$boolean("")' 'false' '$boolean(null)' 'false' '$boolean(x)' 'undefined' '$not(0)' 'true' '$not(x)' 'undefined'
		   '$exists([])' 'true' )
]

{ #category : 'tests' }
JSONataCollectionLibraryTest >> testObjects [

	self assertAll:
		#( '$keys({"b": 1, "a": 2})' '["b","a"]' '$keys([{"a": 1}, {"b": 2}, {"a": 3}])' '["a","b"]' '$keys({"a": 1})' '"a"' '$lookup({"a": 1}, "a")'
		   '1' '$lookup([{"a": 1}, {"a": 2}], "a")' '[1,2]' '$spread({"a": 1, "b": 2})' '[{"a":1},{"b":2}]' '$merge([{"a": 1, "b": 1}, {"a": 2}])'
		   '{"a":2,"b":1}' )
]

{ #category : 'tests' }
JSONataCollectionLibraryTest >> testRandom [

	(JSONata evaluate: '[1..1000].$random()' on: nil) do: [ :number |
			self assert: (number between: 0 and: 1).
			self assert: number < 1 ]
]

{ #category : 'tests' }
JSONataCollectionLibraryTest >> testRandomIsNotConstant [

	self assert: (JSONata evaluate: '$distinct([1..100].$random()) ~> $count' on: nil) > 90
]

{ #category : 'tests' }
JSONataCollectionLibraryTest >> testShuffle [
	"The order is not defined: only the items are."

	| input |
	input := (1 to: 100) asArray.
	10 timesRepeat: [ self assertCollection: (JSONata evaluate: '$shuffle($)' on: input) hasSameElements: input ].
	self assert: input equals: (1 to: 100) asArray
]

{ #category : 'tests' }
JSONataCollectionLibraryTest >> testShuffleWithSeed [

	| expression |
	expression := JSONata compile: '$shuffle([1..20])'.
	self
		assert: (expression
				 random: (Random seed: 7);
				 evaluate: nil)
		equals: (expression
				 random: (Random seed: 7);
				 evaluate: nil)
]

{ #category : 'tests' }
JSONataCollectionLibraryTest >> testTypes [

	self assertAll:
		#( '$type(1)' '"number"' '$type("")' '"string"' '$type(null)' '"null"' '$type(true)' '"boolean"' '$type([])' '"array"' '$type({})'
		   '"object"' '$type($type)' '"function"' )
]
