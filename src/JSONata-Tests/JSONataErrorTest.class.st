"
I check the code and the place of the errors, and what the error object says about them.
"
Class {
	#name : 'JSONataErrorTest',
	#superclass : 'JSONataTestCase',
	#category : 'JSONata-Tests-Unit',
	#package : 'JSONata-Tests',
	#tag : 'Unit'
}

{ #category : 'tests' }
JSONataErrorTest >> testCalls [
	"The place is that of the innermost expression. The position is that of the outermost call, as in the reference."

	| error |
	error := self errorOf: [ JSONata evaluate: '($f := function($x){ 1 + $uppercase($x) }; $f(2))' on: nil ].
	self assert: error code equals: 'T0410'.
	self assert: error token equals: 'uppercase'.
	self assert: (error source copyFrom: error start to: error stop) equals: '$uppercase($x)'.
	self assert: error position equals: 46.
	self assert: error calls equals: #( 46 36 )
]

{ #category : 'tests' }
JSONataErrorTest >> testDescription [

	| error |
	error := self errorOf: [ JSONata evaluate: '1 + "a"' on: nil ].
	self assert: (error description beginsWith: 'T2002: ').
	self assert: (error description includesSubstring: '(line 1, column 1)').
	self assert: error description lines last equals: '^^^^^^^'
]

{ #category : 'tests' }
JSONataErrorTest >> testErrorOfReading [

	| error |
	error := self errorOf: [ JSONata compile: 'a.b[1' ].
	self assert: error code equals: 'S0203'.
	self assert: error position equals: 5.
	self deny: error isLimit
]

{ #category : 'tests' }
JSONataErrorTest >> testErrorsOfTheParser [

	self assertAll:
		#( '"a' 'S0101 2' '1e999' 'S0102 0' '"\x"' 'S0103 2' '"\u12"' 'S0104 2' '`a' 'S0105 2' '1 2' 'S0201 3' '(1' 'S0203 2' '[1 2]'
		   'S0202 4' '#' 'S0211 1' '1 := 2' 'S0212 1' 'a.1' 'S0213 3' 'a@b' 'S0214 3' 'a[0]@$x' 'S0215 5' 'a^(b)@$x' 'S0216 6' '%' 'S0217 1' )
]

{ #category : 'tests' }
JSONataErrorTest >> testErrorsOfTheProgram [

	self assertAll: #( '$error("no")' 'D3137 7' '$assert(false, "no")' 'D3141 8' '$assert(1)' 'T0410 8' )
]

{ #category : 'tests' }
JSONataErrorTest >> testExcerpt [

	| error |
	error := self errorOf: [ JSONata compile: (String lf join: #( 'a +' '  b $ (]' )) ].
	self assert: error excerpt lines size equals: 2.
	self assert: error excerpt lines first equals: '  b $ (]'.
	self assert: (error excerpt lines second occurrencesOf: $^) > 0
]

{ #category : 'tests' }
JSONataErrorTest >> testMessageOfALargeValue [
	"The first value would have a text of 2 raisedTo: 43 characters, and the second one is deeper than what can be written."

	#( '($f := function($s, $n){$n = 0 ? $s : $f({"a": $s, "b": $s}, $n - 1)}; $x := $f(0, 40); -$x)'
	   '($f := function($s, $n){$n = 0 ? $s : $f({"a": $s}, $n - 1)}; $x := $f(0, 20000); -$x)' ) do: [ :source |
			| expression error |
			expression := JSONata compile: source.
			expression limits: JSONataLimits strict.
			error := self errorOf: [ expression evaluate: nil ].
			self assert: error code equals: 'D1002'.
			self assert: error messageText size < 1100.
			self assert: (error messageText endsWith: '...').
			self assert: (error description includesSubstring: error messageText).
			self assert: (error value includesKey: 'a') ]
]

{ #category : 'tests' }
JSONataErrorTest >> testMessageOfALongText [

	| error |
	error := self errorOf: [ JSONata evaluate: '-$' on: (String new: 998 withAll: $a) ].
	self assert: (error messageText endsWith: 'a"').
	error := self errorOf: [ JSONata evaluate: '-$' on: (String new: 999 withAll: $a) ].
	self assert: (error messageText endsWith: 'a...').
	self assert: error value size equals: 999
]

{ #category : 'tests' }
JSONataErrorTest >> testMessageOfTheProgram [

	self assert: (self errorOf: [ JSONata evaluate: '$error("Too low")' on: nil ]) messageText equals: 'Too low'
]

{ #category : 'tests' }
JSONataErrorTest >> testMissingDollar [

	self on: '{"a": 1}' assertAll: #( 'sum(a)' 'T1005 4' 'foo(a)' 'T1006 4' '$foo(a)' 'T1006 5' '1 ~> 2' 'T2006 4' )
]

{ #category : 'tests' }
JSONataErrorTest >> testPlaceOfError [

	| error |
	error := self errorOf: [ JSONata evaluate: 'a + ("x" * 2)' on: { ('a' -> 1) } asDictionary ].
	self assert: error code equals: 'T2001'.
	self assert: error position equals: 10.
	self assert: (error source copyFrom: error start to: error stop) equals: '"x" * 2'.
	self assert: error token equals: '*'.
	self assert: error value equals: 'x'
]

{ #category : 'tests' }
JSONataErrorTest >> testTailCallPosition [

	self assertAll:
		#( '($f := function() { $contains([""], "") }; $f())' 'T0410 29' '($f := function() { 1 + $contains([""], "") }; $f())'
		   'T0410 50' )
]
