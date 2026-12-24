"
I check functions: closures, recursion, tail calls, partial application, composition and signatures.
"
Class {
	#name : 'JSONataFunctionTest',
	#superclass : 'JSONataTestCase',
	#category : 'JSONata-Tests-Unit',
	#package : 'JSONata-Tests',
	#tag : 'Unit'
}

{ #category : 'tests' }
JSONataFunctionTest >> testCallbacks [

	self assertAll: #( '$map([5, 6], function($v, $i, $a){$v + $i + $count($a)})'
		   '[7,9]' '$map([1, 2], function($v){$v = 1 ? $v})' '1' '$filter([1..5], function($v, $i){$i % 2 = 0})'
		   '[1,3,5]' '$single([1, 2, 3], function($v){$v = 2})' '2' '$single([1, 2], function($v){$v > 0})'
		   'D3138 8' '$single([1], function($v){$v > 1})' 'D3139 8' '$each({"a": 1, "b": 2}, function($v, $k){$k & $v})'
		   '["a1","b2"]' '$sift({"a": 1, "b": 2}, function($v){$v > 1})' '{"b":2}' '$map(["a", "b"], $uppercase)'
		   '["A","B"]' )
]

{ #category : 'tests' }
JSONataFunctionTest >> testClosureKeepsInput [

	self on: '{"a": {"b": 1}, "b": 2}' assertAll: #( '($f := function(){b}; a.$f())' '2' 'a.(function(){b})()' '1' )
]

{ #category : 'tests' }
JSONataFunctionTest >> testClosures [

	self assertAll:
		#( '($a := 1; $f := function(){$a}; $a := 2; $f())' '2' '($add := function($x){function($y){$x + $y}}; $two := $add(2); $three := $add(3); [$two(1), $three(1)])'
		   '[3,4]' '($f := function($x){($x := $x + 1; $x)}; $x := 5; [$f(1), $x])'
		   '[2,5]' '($f := function($a, $b){$b}; $f(1))' 'undefined' '($f := function($a){$a}; $f(1, 2))'
		   '1' )
]

{ #category : 'tests' }
JSONataFunctionTest >> testComposition [

	self assertAll: #( '($f := $uppercase ~> $trim ~> $length; $f(" ab "))' '2' '(($uppercase ~> function($s){$s & "!"})("a"))'
		   '"A!"' )
]

{ #category : 'tests' }
JSONataFunctionTest >> testEval [

	self
		on: '{"a": 3}'
		assertAll:
			#( '$eval("a + 1")' '4' '$eval("$sum($)", [1, 2])' '3' '$eval("1+")' 'D3120 6' '$eval("1 + \"a\"")' 'D3121 6' '($x := 1; $eval("$x"))'
			   '1' )
]

{ #category : 'tests' }
JSONataFunctionTest >> testFunctionsAsValues [

	self assertAll:
		#( '$type($sum)' '"function"' '[$sum, 1] ~> $string()' '"[\"\",1]"' '$string($sum)' '""' '$exists($sum)' 'true' '$boolean($sum)'
		   'false' )
]

{ #category : 'tests' }
JSONataFunctionTest >> testOnlyDeclaredNames [
	"A name that nobody declared is no value: no message of Pharo, class or global can be reached."

	self assertAll:
		#( '$Smalltalk' 'undefined' '$inspect' 'undefined' '$halt()' 'T1006 6' '"a".size' 'undefined' '$evaluate("1")' 'T1006 10'
		   '{}.class' 'undefined' )
]

{ #category : 'tests' }
JSONataFunctionTest >> testPartialApplication [

	self assertAll: #( '($f := $substring(?, 0, ?); $f("hello", 2))' '"he"' '($add := function($a, $b){$a + $b}; $add(?, 1)(2))'
		   '3' '$map([1, 2], function($a, $b, $c){$a + $b}(?, 10))' '[11,12]' '$x(?)' 'T1008 3' 'sum(?)' 'T1007 4' )
]

{ #category : 'tests' }
JSONataFunctionTest >> testRecursion [

	self assertAll:
		#( '($f := function($n){$n <= 1 ? 1 : $n * $f($n - 1)}; $f(10))' '3628800' '($e := function($n){$n = 0 ? true : $o($n - 1)}; $o := function($n){$n = 0 ? false : $e($n - 1)}; $e(7))'
		   'false' '($y := function($f){function($x){$x($x)}(function($g){$f(function($a){($g($g))($a)})})}; $y(function($f){function($n){$n < 2 ? $n : $f($n - 1) + $f($n - 2)}})(10))'
		   '55' )
]

{ #category : 'tests' }
JSONataFunctionTest >> testTailCalls [
	"A call at the end of a function takes no room: the depth does not grow."

	| expression |
	expression := JSONata compile: '($f := function($n, $s){$n = 0 ? $s : $f($n - 1, $s + $n)}; $f(20000, 0))'.
	expression limits: (JSONataLimits new
			 depth: 50;
			 yourself).
	self assert: (expression evaluate: nil) equals: 200010000
]
