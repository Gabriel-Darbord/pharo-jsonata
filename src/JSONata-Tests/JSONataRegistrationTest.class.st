"
I check how a program gives a block to an expression, and that an expression reaches nothing else.
"
Class {
	#name : 'JSONataRegistrationTest',
	#superclass : 'JSONataTestCase',
	#category : 'JSONata-Tests-Unit',
	#package : 'JSONata-Tests',
	#tag : 'Unit'
}

{ #category : 'tests' }
JSONataRegistrationTest >> testArrayAsContext [
	"When the input is an array, it stands for the argument that misses."

	| expression |
	expression := JSONata compile: '$size()'.
	expression define: 'size' as: [ :array | array size ] signature: '<a-:n>'.
	self assert: (expression evaluate: #( 1 2 3 )) equals: 3
]

{ #category : 'tests' }
JSONataRegistrationTest >> testBlockAsCallback [

	| expression |
	expression := JSONata compile: '$map([1, 2], $next) ~> $sum'.
	expression define: 'next' as: [ :number | number + 1 ].
	self assert: (expression evaluate: nil) equals: 5
]

{ #category : 'tests' }
JSONataRegistrationTest >> testBlockInAVariable [
	"Only `define:as:` makes a function of a block."

	self should: [ JSONata evaluate: '$f(1)' on: nil with: { ('f' -> [ :x | x ]) } asDictionary ] raise: JSONataError
]

{ #category : 'tests' }
JSONataRegistrationTest >> testBuiltinCanBeReplaced [

	| expression |
	expression := JSONata compile: '$sum([1, 2])'.
	expression define: 'sum' as: [ :numbers | 'mine' ].
	self assert: (expression evaluate: nil) equals: 'mine'.
	self assert: (JSONata evaluate: '$sum([1, 2])' on: nil) equals: 3
]

{ #category : 'tests' }
JSONataRegistrationTest >> testErrorOfTheBlock [
	"The error of a block goes through: the evaluation does not hide it."

	| expression |
	expression := JSONata compile: '$divide(1)'.
	expression define: 'divide' as: [ :number | number / 0 ].
	self should: [ expression evaluate: nil ] raise: ZeroDivide
]

{ #category : 'tests' }
JSONataRegistrationTest >> testFunctionOfAnotherExpression [
	"The functions go in both directions, and calls in tail position are made where they belong."

	| call |
	call := JSONata evaluate: '($call := function($n, $f){$f($n)}; function($n, $f){$call($n, $f)})' on: nil.
	self
		assert: (JSONata
				 evaluate: '($next := function($n){$n + 1}; $call(4, function($n){$next($n)}))'
				 on: nil
				 with: { ('call' -> call) } asDictionary)
		equals: 5.
	call := JSONata evaluate: 'function($array)<a-:n>{$count($array)}' on: nil.
	self assert: (JSONata evaluate: '$call()' on: #( 1 2 3 ) with: { ('call' -> call) } asDictionary) equals: 3
]

{ #category : 'tests' }
JSONataRegistrationTest >> testMissingArguments [
	"The block gets as many arguments as it has. What the call does not give is no value."

	| expression |
	expression := JSONata compile: '[$given(1), $given(1, 2, 3)]'.
	expression define: 'given' as: [ :first :second | second == JSONata undefined ].
	self assert: (expression evaluate: nil) equals: #( true false )
]

{ #category : 'tests' }
JSONataRegistrationTest >> testPlainValues [
	"The block gets the collections of the program, and can answer them."

	| expression seen |
	expression := JSONata compile: '$keep({"a": [1, 2]}).b.c'.
	expression define: 'keep' as: [ :object |
			seen := object.
			{ ('b' -> { { ('c' -> 3) } asDictionary }) } asDictionary ].
	self assert: (expression evaluate: nil) equals: 3.
	self assert: (seen at: 'a') asArray equals: #( 1 2 )
]

{ #category : 'tests' }
JSONataRegistrationTest >> testRegisteredBlock [

	| expression |
	expression := JSONata compile: '$twice(a) + $twice(1)'.
	expression define: 'twice' as: [ :number | number * 2 ].
	self assert: (expression evaluate: { ('a' -> 5) } asDictionary) equals: 12
]

{ #category : 'tests' }
JSONataRegistrationTest >> testSignature [

	| expression error |
	expression := JSONata compile: '$shout(a)'.
	expression define: 'shout' as: [ :name | name asUppercase ] signature: '<s-:s>'.
	self assert: (expression evaluate: { ('a' -> 'x') } asDictionary) equals: 'X'.
	error := self errorOf: [ expression evaluate: { ('a' -> 1) } asDictionary ].
	self assert: error code equals: 'T0410'.
	self assert: error position equals: 7.
	self assert: error index equals: 1
]
