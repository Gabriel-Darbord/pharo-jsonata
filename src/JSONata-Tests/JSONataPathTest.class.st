"
I check how a path goes through a value: no value, null, one value, several values and an array stay distinct at every step.
"
Class {
	#name : 'JSONataPathTest',
	#superclass : 'JSONataTestCase',
	#category : 'JSONata-Tests-Unit',
	#package : 'JSONata-Tests',
	#tag : 'Unit'
}

{ #category : 'tests' }
JSONataPathTest >> orders [

	^ '{"orders": [{"id": 1, "lines": [{"p": 1}, {"p": 2}]}, {"id": 2, "lines": [{"p": 3}]}, {"id": 3}]}'
]

{ #category : 'tests' }
JSONataPathTest >> testAbsentAndNull [

	self
		on: '{"n": null, "e": [], "o": {"n": null}}'
		assertAll:
			#( 'n' 'null' 'x' 'undefined' 'n.a' 'undefined' 'e' '[]' 'e.a' 'undefined' 'o.n' 'null' '[n]' '[null]' '[x]' '[]' '$exists(n)'
			   'true' '$exists(x)' 'false' 'n = null' 'true' 'x = null' 'false' 'x = x' 'false' '{"a": x, "b": n}' '{"b":null}'
			   '$type(n)' '"null"' '$type(x)' 'undefined' )
]

{ #category : 'tests' }
JSONataPathTest >> testArraysInArrays [

	self
		on: '[[1, 2], [3], []]'
		assertAll:
			#( '$' '[[1,2],[3],[]]' '$[0]' '[1,2]' '$.$' '[1,2,3]' '$[0][1]' '2' '$.$[0]' '[1,3]' '($.$)[0]' '1' '[$.$, 4]' '[1,2,3,4]'
			   '[$, 4]' '[[1,2],[3],[],4]' )
]

{ #category : 'tests' }
JSONataPathTest >> testFirstOfEachAndFirstOfAll [
	"An index applies to the step before it, so to each order. Parentheses make one value of the path."

	self
		on: self orders
		assertAll: #( 'orders.lines[0].p' '[1,3]' '(orders.lines)[0].p' '1' 'orders.lines[-1].p' '[2,3]' '(orders.lines)[-1].p'
			   '3' 'orders[0].lines.p' '[1,2]' )
]

{ #category : 'tests' }
JSONataPathTest >> testInputIsAnArray [

	self on: '[{"a": 1}, {"a": 2}, 3]' assertAll: #( 'a' '[1,2]' '$[0]' '{"a":1}' '$[a = 2]' '{"a":2}' '$count($)' '3' '$$[2]'
	   '3' )
]

{ #category : 'tests' }
JSONataPathTest >> testKeptArrayInPath [

	self
		on: self orders
		assertAll:
			#( 'orders[id = 1].id' '1' 'orders[id = 1][].id' '[1]' 'orders[id = 9][].id' 'undefined' 'orders[id = 1].lines[0].p[]'
			   '[1]' )
]

{ #category : 'tests' }
JSONataPathTest >> testOneValueAndArrayOfOne [

	self
		on: '{"a": [{"b": 1}], "c": [{"b": [1]}], "d": [[1]], "e": [{"b": [1, 2]}, {"b": [3]}]}'
		assertAll:
			#( 'a.b' '1' 'a.b[]' '[1]' 'a[].b' '[1]' 'c.b' '[1]' 'c[].b' '[1]' '[a.b]' '[1]' '[c.b]' '[1]' 'd' '[[1]]' 'd[0]' '[1]' 'e.b'
			   '[1,2,3]' 'e.[b]' '[[1,2],[3]]' '$count(a.b)' '1' '$count(x)' '0' 'a' '[{"b":1}]' 'a.$' '{"b":1}' )
]

{ #category : 'tests' }
JSONataPathTest >> testParent [

	self on: self orders assertAll: #( 'orders.lines.{"p": p, "id": %.id}' '[{"p":1,"id":1},{"p":2,"id":1},{"p":3,"id":2}]'
		   'orders.lines[%.id = 2].p' '3' 'orders.lines.p.(%.%.id)' '[1,1,2]' 'orders.lines.%[%.orders[0].id = 1].id'
		   '[1,1,2]' )
]

{ #category : 'tests' }
JSONataPathTest >> testParentInPredicateOfParent [

	self
		on: '{"o": [{"id": 1, "p": [{"n": 5, "q": {"a": 1}}]}, {"id": 2, "p": [{"n": 6, "q": {"a": 1}}]}]}'
		assertAll: #( 'o.p.q.%[%.id = 1].n' '5' 'o.p.q.%[n = 6].%.id' '2' )
]

{ #category : 'tests' }
JSONataPathTest >> testRanges [

	self assertAll:
		#( '[1..3]' '[1,2,3]' '[3..1]' '[]' '[1..2, 5..6]' '[1,2,5,6]' '[-1..1].($ * 2)' '[-2,0,2]' '[1..2.5]' 'T2004 4' '["a"..2]'
		   'T2003 6' )
]

{ #category : 'tests' }
JSONataPathTest >> testRootAndCurrentValue [

	self
		on: self orders
		assertAll:
			#( 'orders.lines.($$.orders[0].id + p)' '[2,3,4]' 'orders.lines.p.$' '[1,2,3]' '$.orders.id' '[1,2,3]' 'orders[$.id > 1].id'
			   '[2,3]' )
]

{ #category : 'tests' }
JSONataPathTest >> testWildcards [

	self
		on: '{"a": {"x": 1, "y": [2, 3]}, "b": {"x": 4}}'
		assertAll:
		#( '*.x' '[1,4]' 'a.*' '[1,2,3]' '**.x' '[1,4]' '**[$type($) = "number"]' '[1,2,3,4]' '$count(**)' '7' 'x.*' 'undefined' )
]
