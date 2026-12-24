"
I check that each limit stops an evaluation, and with which code.
"
Class {
	#name : 'JSONataLimitsTest',
	#superclass : 'JSONataTestCase',
	#category : 'JSONata-Tests-Unit',
	#package : 'JSONata-Tests',
	#tag : 'Unit'
}

{ #category : 'tests' }
JSONataLimitsTest >> codeOf: aString on: anObject limits: aBlock [

	| expression limits |
	limits := JSONataLimits new.
	aBlock value: limits.
	expression := JSONata compile: aString.
	expression limits: limits.
	^ (self errorOf: [ expression evaluate: anObject ]) in: [ :error |
			  self assert: error isLimit.
			  error code ]
]

{ #category : 'tests' }
JSONataLimitsTest >> testCyclicInput [
	"JSON has no cycles, but the collections of a program can."

	| input |
	input := OrderedDictionary new.
	input at: 'self' put: input.
	self assert: (JSONata evaluate: 'self.self.x' on: input) equals: JSONata undefined.
	self assert: (self codeOf: '**' on: input limits: [ :limits |  ]) equals: 'P1003'.
	self assert: (self codeOf: '$string($)' on: input limits: [ :limits |  ]) equals: 'P1003'
]

{ #category : 'tests' }
JSONataLimitsTest >> testDeepValue [

	| value |
	value := 1.
	200 timesRepeat: [ value := { value } ].
	self assert: (self codeOf: '$string($)' on: { value } limits: [ :limits | limits depth: 100 ]) equals: 'P1003'
]

{ #category : 'tests' }
JSONataLimitsTest >> testDefaultDepth [
	"A recursion without end finishes with an error of the language, and does not fill the memory."

	self assert: (self codeOf: '($f := function($n){1 + $f($n)}; $f(1))' on: nil limits: [ :limits |  ]) equals: 'D1011'
]

{ #category : 'tests' }
JSONataLimitsTest >> testDepth [

	self
		assert: (self codeOf: '($f := function($n){1 + $f($n)}; $f(1))' on: nil limits: [ :limits | limits depth: 100 ])
		equals: 'D1011'
]

{ #category : 'tests' }
JSONataLimitsTest >> testDepthOfFunctionsInFunctions [
	"A function that a function of the library applies is inside it, even when each call is in tail position. The steps end the test if the depth does not."

	#( '$map([1], $f)' '$filter([1], $f)' '$single([1], $f)' '$each({"a": 1}, $f)' '$sift({"a": 1}, $f)' '$sort([1, 2], $f)'
	   '$reduce([1, 2], function($a, $b){$f($a)})' '$replace("a", /a/, $f)' '$match("a", $f)' '$map([1], $f(?))' '($f ~> $string)(1)'
	   '$eval("$f(1)")' ) do: [ :call |
			self
				assert: (self codeOf: ('($f := function($n){CALL}; $f(1))' copyReplaceAll: 'CALL' with: call) on: nil limits: [ :limits |
							 limits
								 depth: 100;
								 steps: 20000 ])
				equals: 'D1011' ]
]

{ #category : 'tests' }
JSONataLimitsTest >> testDepthOfFunctionsInTurn [
	"What a function took of the depth is given back at its end."

	self
		assert: (self valueOf: '$sum($map([1..1000], ($string ~> $number)(?)))' limits: [ :limits | limits depth: 20 ])
		equals: 500500
]

{ #category : 'tests' }
JSONataLimitsTest >> testDepthOfFunctionsMadeOfFunctions [
	"Each partial application and each composition holds the one before it."

	#( '$f(?)' '$f ~> $string' '$string ~> $f' ) do: [ :made |
			self
				assert: (self
						 codeOf: ('($nest := function($f, $n){$n = 0 ? $f(1) : $nest(MADE, $n - 1)}; $nest($string, 200))' copyReplaceAll: 'MADE' with: made)
						 on: nil
						 limits: [ :limits | limits depth: 100 ])
				equals: 'D1011' ]
]

{ #category : 'tests' }
JSONataLimitsTest >> testDepthThroughTheProgram [
	"The block of the program calls the function that it received."

	| expression |
	expression := JSONata compile: '($f := function($n){$call($f)}; $f(1))'.
	expression define: 'call' as: [ :function | function value: 1 ].
	expression limits: (JSONataLimits new
			 depth: 100;
			 steps: 20000;
			 yourself).
	self assert: (self errorOf: [ expression evaluate: nil ]) code equals: 'D1011'
]

{ #category : 'tests' }
JSONataLimitsTest >> testFunctionAfterTheEvaluation [
	"Each call has the whole of the limits, and no more."

	| double loop |
	double := self valueOf: 'function($n){$n * 2}' limits: [ :limits | limits steps: 100 ].
	1 to: 200 do: [ :each | self assert: (double value: each) equals: each * 2 ].
	loop := self valueOf: '($f := function($n){$n = 0 ? "end" : $f($n - 1)}; $f)' limits: [ :limits | limits steps: 100 ].
	self assert: (loop value: 2) equals: 'end'.
	self assert: (self errorOf: [ loop value: 1000 ]) code equals: 'P1001'.
	self assert: (loop value: 2) equals: 'end'
]

{ #category : 'tests' }
JSONataLimitsTest >> testFunctionAfterTheTime [

	| loop |
	loop := self valueOf: '($f := function($n){$n = 0 ? "end" : $f($n - 1)}; $f)' limits: [ :limits | limits milliseconds: 100 ].
	150 milliSeconds wait.
	self assert: (loop value: 2) equals: 'end'.
	self assert: (self errorOf: [ loop value: -1 ]) code equals: 'D1012'
]

{ #category : 'tests' }
JSONataLimitsTest >> testFunctionDuringTheEvaluation [
	"What the program calls while the expression runs counts together with it."

	| expression |
	expression := JSONata compile: '$repeat(function($n){$n + 1})'.
	expression define: 'repeat' as: [ :function | (1 to: 200) inject: 0 into: [ :sum :each | function value: sum ] ].
	self assert: (expression evaluate: nil) equals: 200.
	expression limits: (JSONataLimits new
			 steps: 100;
			 yourself).
	self assert: (self errorOf: [ expression evaluate: nil ]) code equals: 'P1001'
]

{ #category : 'tests' }
JSONataLimitsTest >> testFunctionInAnotherExpression [
	"The function works for the expression that calls it, and takes from its limits."

	| loop expression |
	loop := self valueOf: '($f := function($n){$n = 0 ? "end" : $f($n - 1)}; $f)' limits: [ :limits | limits steps: 100 ].
	expression := JSONata compile: '$loop(1000)'.
	expression bind: 'loop' to: loop.
	self assert: (expression evaluate: nil) equals: 'end'.
	expression limits: (JSONataLimits new
			 steps: 100;
			 yourself).
	self assert: (self errorOf: [ expression evaluate: nil ]) code equals: 'P1001'
]

{ #category : 'tests' }
JSONataLimitsTest >> testFunctionInTheHandlerInsideAnotherEvaluation [
	"A block evaluates an expression that fails. What its handler calls counts for the evaluation around the block."

	| expression |
	expression := JSONata compile: '$default(function($n){$n = 0 ? "end" : $n})'.
	expression define: 'default' as: [ :function |
			[ JSONata evaluate: '1 + "a"' on: nil ]
				on: JSONataError
				do: [
						200 to: 1 by: -1 do: [ :each | function value: each ].
						function value: 0 ] ].
	self assert: (expression evaluate: nil) equals: 'end'.
	expression limits: (JSONataLimits new
			 steps: 100;
			 yourself).
	self assert: (self errorOf: [ expression evaluate: nil ]) code equals: 'P1001'
]

{ #category : 'tests' }
JSONataLimitsTest >> testFunctionInTheHandlerOfABlock [
	"The handler is in a block that the expression calls. It is as deep as the block, not as the call that failed, and the expression goes on."

	| expression |
	expression := JSONata compile: '($f := function($n){1 + $f($n)}; $try($f, function($n){$n * 2}) + 1)'.
	expression define: 'try' as: [ :function :other |
			[ function value: 1 ]
				on: JSONataError
				do: [ other value: 3 ] ].
	self assert: (expression evaluate: nil) equals: 7
]

{ #category : 'tests' }
JSONataLimitsTest >> testFunctionInTheHandlerOfALimit [
	"Pharo runs a handler before it leaves the evaluation that failed. The function does not take from the limits of that evaluation."

	| fallback |
	fallback := self valueOf: 'function($n){"default " & $n}' limits: [ :limits |  ].
	{
		('$f($n)' -> 'P1001' -> (JSONataLimits new
			  steps: 1000;
			  yourself)).
		('1 + $f($n)' -> 'D1011' -> (JSONataLimits new
			  depth: 100;
			  yourself)).
		('1 + $f($n)' -> 'D1011' -> JSONataLimits new).
		('$f($n)' -> 'D1012' -> (JSONataLimits new
			  milliseconds: 20;
			  yourself)) } do: [ :each |
			| risky answer |
			risky := JSONata compile: ('($f := function($n){CALL}; $f(1))' copyReplaceAll: 'CALL' with: each key key).
			risky limits: each value.
			answer := [ risky evaluate: nil ]
				          on: JSONataError
				          do: [ :error | error code -> (fallback value: 3) ].
			self assert: answer equals: each key value -> 'default 3' ]
]

{ #category : 'tests' }
JSONataLimitsTest >> testFunctionOfAFailedEvaluation [
	"The evaluation ended at its greatest depth, and the program kept a function of it."

	| expression kept |
	expression := JSONata compile: '($keep(function($n){$n + 1}); $f := function($n){1 + $f($n)}; $f(1))'.
	expression define: 'keep' as: [ :function |
			kept := function.
			nil ].
	self assert: (self errorOf: [ expression evaluate: nil ]) code equals: 'D1011'.
	self assert: (kept value: 1) equals: 2
]

{ #category : 'tests' }
JSONataLimitsTest >> testFunctionOfAnotherExpressionInABlock [
	"A block that calls a function of another expression goes on with the counts of the expression that runs."

	| double expression |
	double := self valueOf: 'function($n){$n * 2}' limits: [ :limits |  ].
	expression := JSONata compile: '$sum([1..200].$double($))'.
	expression define: 'double' as: [ :number | double value: number ].
	self assert: (expression evaluate: nil) equals: 40200.
	expression limits: (JSONataLimits new
			 steps: 700;
			 yourself).
	self assert: (self errorOf: [ expression evaluate: nil ]) code equals: 'P1001'
]

{ #category : 'tests' }
JSONataLimitsTest >> testLength [

	self assert: (self codeOf: '[1..101]' on: nil limits: [ :limits | limits length: 100 ]) equals: 'D2015'.
	self
		assert: (self codeOf: '$.$map([1..20], function($i){[1..20]})' on: 1 limits: [ :limits | limits length: 100 ])
		equals: 'P1002'.
	self assert: (self codeOf: '$pad("", 101)' on: nil limits: [ :limits | limits length: 100 ]) equals: 'P1002'.
	self
		assert: (self
				 codeOf: '($f := function($s, $n){$n = 0 ? $s : $f($s & $s, $n - 1)}; $f("ab", 30))'
				 on: nil
				 limits: [ :limits | limits length: 1000 ])
		equals: 'P1002'
]

{ #category : 'tests' }
JSONataLimitsTest >> testLimitsAreForEachEvaluation [

	| expression |
	expression := JSONata compile: '$sum([1..50])'.
	expression limits: (JSONataLimits new
			 steps: 200;
			 yourself).
	10 timesRepeat: [ self assert: (expression evaluate: nil) equals: 1275 ]
]

{ #category : 'tests' }
JSONataLimitsTest >> testLimitsReachTheProgramThroughEval [

	self assert: (self codeOf: '$eval("[1..101]")' on: nil limits: [ :limits | limits length: 100 ]) equals: 'D2015'
]

{ #category : 'tests' }
JSONataLimitsTest >> testMilliseconds [

	| time |
	time := [
		        self
			        assert: (self codeOf: '($f := function($n){$f($n + 1)}; $f(1))' on: nil limits: [ :limits | limits milliseconds: 100 ])
			        equals: 'D1012' ] timeToRun.
	self assert: time < 5 seconds
]

{ #category : 'tests' }
JSONataLimitsTest >> testResumedException [
	"The program answers a question that a block asks, and the evaluation goes on with its counts."

	| expression answer |
	expression := JSONata compile: '$repeat(function($n){1 + $ask($n)})'.
	expression define: 'repeat' as: [ :function | (1 to: 200) inject: 0 into: [ :sum :each | sum + (function value: each) ] ].
	expression define: 'ask' as: [ :number | Warning signal: 'How many?' ].
	answer := [
		          [ expression evaluate: nil ]
			          on: Warning
			          do: [ :warning | warning resume: 10 ] ].
	expression limits: (JSONataLimits new
			 depth: 20;
			 yourself).
	self assert: answer value equals: 2200.
	expression limits: (JSONataLimits new
			 steps: 300;
			 yourself).
	self assert: (self errorOf: answer) code equals: 'P1001'
]

{ #category : 'tests' }
JSONataLimitsTest >> testSharedValues [
	"Each array holds the one before it twice. The evaluation is short, but the text of the value would be huge."

	| build |
	build := '($f := function($v, $n){$n = 0 ? $v : $f([[$v], [$v]], $n - 1)}; $a := $f(0, 40); $b := $f(0, 40); '.
	self assert: (self codeOf: build , '$a)' on: nil limits: [ :limits | limits length: 100000 ]) equals: 'P1002'.
	self assert: (self codeOf: build , '$string($a))' on: nil limits: [ :limits | limits length: 100000 ]) equals: 'P1002'.
	self assert: (self codeOf: build , '$a = $b)' on: nil limits: [ :limits | limits steps: 100000 ]) equals: 'P1001'.
	self deny: (JSONata evaluate: build , '$boolean($a))' on: nil)
]

{ #category : 'tests' }
JSONataLimitsTest >> testSteps [

	#( '[1..1000].$' '($f := function($n){$n = 0 ? 0 : $f($n - 1)}; $f(1000))'
	   '$map([1..1000], function($x){$x})' '$eval("[1..1000].($)")' '$reduce([1..1000], function($a, $b){$a})'
	   '$sort([1..1000], function($a, $b){$a < $b})' '$sum([1..1000])' ) do: [ :source |
		self assert: (self codeOf: source on: nil limits: [ :limits | limits steps: 200 ]) equals: 'P1001' ]
]

{ #category : 'tests' }
JSONataLimitsTest >> testStrictLimits [

	| expression |
	expression := JSONata compile: '($f := function(){$f()}; $f())'.
	expression limits: JSONataLimits strict.
	self assert: (self errorOf: [ expression evaluate: nil ]) isLimit
]

{ #category : 'private' }
JSONataLimitsTest >> valueOf: aString limits: aBlock [

	| expression limits |
	limits := JSONataLimits new.
	aBlock value: limits.
	expression := JSONata compile: aString.
	expression limits: limits.
	^ expression evaluate: nil
]
