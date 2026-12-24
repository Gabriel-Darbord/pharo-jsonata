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

{ #category : 'private' }
JSONataRegistrationTest >> inProcesses: aBlock [
	"Answer what the block gives for 1 to 8, ten times each, in 8 processes. An error is one of the answers."

	| answers lock done |
	answers := Bag new.
	lock := Mutex new.
	done := Semaphore new.
	1 to: 8 do: [ :number |
			[
				[
					10 timesRepeat: [
							| answer |
							answer := [ aBlock value: number ]
								          on: Error
								          do: [ :error | error messageText ].
							lock critical: [ answers add: answer ] ] ] ensure: [ done signal ] ] fork ].
	8 timesRepeat: [ done wait ].
	^ answers
]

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
JSONataRegistrationTest >> testFunctionInOtherProcessesDuringTheEvaluation [
	"A block starts processes that call the function it received. They do not disturb the evaluation, nor each other."

	| expression |
	expression := JSONata compile:
		              '($count := function($n){($pause(); $n = 0 ? 0 : 1 + $count($n - 1))}; $total($count) + $count(3))'.
	expression define: 'pause' as: [
			1 milliSecond wait.
			true ].
	expression
		define: 'total'
		as: [ :function | (self inProcesses: [ :number | function value: number ]) inject: 0 into: [ :sum :each | sum + each ] ].
	self assert: (expression evaluate: nil) equals: 363
]

{ #category : 'tests' }
JSONataRegistrationTest >> testFunctionInSeveralProcesses [
	"The function comes from one evaluation. Each process that calls it, through an expression or not, counts for itself."

	| maker count expression expected |
	maker := JSONata compile: '($count := function($n){($pause(); $n = 0 ? 0 : 1 + $count($n - 1))}; $count)'.
	maker define: 'pause' as: [
			1 milliSecond wait.
			true ].
	count := maker evaluate: nil.
	expression := JSONata compile: '$count(n)'.
	expression bind: 'count' to: count.
	expected := Bag new.
	1 to: 8 do: [ :number | expected add: number withOccurrences: 10 ].
	self assert: (self inProcesses: [ :number | expression evaluate: { ('n' -> number) } asDictionary ]) equals: expected.
	self assert: (self inProcesses: [ :number | count value: number ]) equals: expected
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
JSONataRegistrationTest >> testFunctionOfAnotherExpressionCopiesNothing [
	"The values of one expression go to the function of another one as they are. A copy of the array would pass the limit."

	| third expression |
	third := JSONata evaluate: 'function($value, $index, $all){$value}' on: nil.
	expression := JSONata compile: '$count($map([1..60].{"v": $}, $third))'.
	expression
		bind: 'third' to: third;
		limits: (JSONataLimits new
				 length: 100;
				 yourself).
	self assert: (expression evaluate: nil) equals: 60
]

{ #category : 'tests' }
JSONataRegistrationTest >> testFunctionOfAnotherExpressionKeepsItsVariables [
	"Its variables and its `$clone` are those of the expression that made it."

	| maker transform expression result |
	maker := JSONata compile: '($price := 5; |$|{"price": $price}|)'.
	maker define: 'clone' as: [ :object | { ('cloned' -> true) } asDictionary ].
	transform := maker evaluate: nil.
	expression := JSONata compile: '($price := 7; $ ~> $change)'.
	expression bind: 'change' to: transform.
	result := expression evaluate: { ('a' -> 1) } asDictionary.
	self assert: (result at: 'price') equals: 5.
	self assertCollection: result keys hasSameElements: #( 'cloned' 'price' )
]

{ #category : 'tests' }
JSONataRegistrationTest >> testFunctionPartlyApplied [
	"A function that the program gives back still checks its arguments."

	| upper expression |
	upper := JSONata evaluate: '$uppercase' on: nil.
	expression := JSONata compile: '$upper(?)(value)'.
	expression bind: 'upper' to: upper.
	self assert: (expression evaluate: { ('value' -> 'a') } asDictionary) equals: 'A'.
	self assert: (self errorOf: [ expression evaluate: { ('value' -> 1) } asDictionary ]) code equals: 'T0410'
]

{ #category : 'tests' }
JSONataRegistrationTest >> testFunctionReturnsToTheProgram [
	"The program gets back the function that it gave, not one around it."

	| function |
	function := JSONata evaluate: 'function($x){$x}' on: nil.
	self assert: (JSONata evaluate: '$f' on: nil with: { ('f' -> function) } asDictionary) identicalTo: function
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

{ #category : 'tests' }
JSONataRegistrationTest >> testTimeOfAFunction [
	"Called by the program, a function keeps the time of the evaluation that made it. Called by an expression, it sees the time of that one."

	| millis first expression |
	millis := JSONata evaluate: 'function(){$millis()}' on: nil.
	5 milliSeconds wait.
	first := millis value.
	5 milliSeconds wait.
	self assert: millis value equals: first.
	expression := JSONata compile: '[$f(), $millis()]'.
	expression
		bind: 'f' to: millis;
		timestamp: DateAndTime unixEpoch + 7 milliSeconds.
	self assert: (expression evaluate: nil) equals: #( 7 7 )
]

{ #category : 'tests' }
JSONataRegistrationTest >> testWholeArrayIsPreparedOnce [
	"A block that takes the whole array gets the same copy at each call."

	#( '$map($a, $see)' '$filter($a, $see)' '$single($a, $see)' '$each({"x": $a, "y": 1, "z": 2}, $see)'
	   '$sift({"x": $a, "y": 1, "z": 2}, $see)' '$map($a, $see(?, ?, ?))' ) do: [ :call |
			| expression seen |
			seen := OrderedCollection new.
			expression := JSONata compile: ('($a := [1..3].{"v": $}; CALL; $count($a))' copyReplaceAll: 'CALL' with: call).
			expression define: 'see' as: [ :value :index :whole |
					seen add: whole.
					seen size = 1 ].
			self assert: (expression evaluate: nil) equals: 3.
			self assert: seen size equals: 3.
			self assert: seen first size equals: 3.
			self assert: seen asIdentitySet size equals: 1 ]
]

{ #category : 'tests' }
JSONataRegistrationTest >> testWholeArrayOfReduceIsPreparedOnce [

	| expression seen |
	seen := OrderedCollection new.
	expression := JSONata compile: '$reduce([1..4].{"v": $}, $see, 0)'.
	expression define: 'see' as: [ :sum :item :index :whole |
			seen add: whole.
			sum + (item at: 'v') ].
	self assert: (expression evaluate: nil) equals: 10.
	self assert: seen size equals: 4.
	self assert: seen first size equals: 4.
	self assert: seen asIdentitySet size equals: 1
]
