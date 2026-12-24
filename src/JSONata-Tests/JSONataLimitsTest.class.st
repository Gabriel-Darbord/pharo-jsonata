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
