"
I check how an expression is read: literals, names, precedence, blocks, signatures, templates, and the difference between a division and a pattern.
"
Class {
	#name : 'JSONataParsingTest',
	#superclass : 'JSONataTestCase',
	#category : 'JSONata-Tests-Unit',
	#package : 'JSONata-Tests',
	#tag : 'Unit'
}

{ #category : 'tests' }
JSONataParsingTest >> testComments [

	self assertAll: #( '/* a */ 1 /* b
 */ + 2' '3' '1 /* a' 'S0106 2' )
]

{ #category : 'tests' }
JSONataParsingTest >> testConditions [

	self
		on: '{"a": 0, "n": null}'
		assertAll: #( 'a ? 1 : 2' '2' 'b ? 1' 'undefined' 'a ?: 3' '3' 'a ?? 3' '0' 'b ?? 3' '3' 'n ?? 3' 'null' 'n ?: 3' '3' )
]

{ #category : 'tests' }
JSONataParsingTest >> testDivisionAndPattern [
	"A slash divides after a value, and starts a pattern elsewhere."

	self
		on: '{"a": 8, "b": 2, "g": 1, "s": "a/b"}'
		assertAll:
			#( 'a/b/g' '4' '(a)/b' '4' '[a][0]/2/g' '4' '$count([a])/1' '1' '$contains(s, /a\/b/)' 'true' '$split(s, /\//)'
			   '["a","b"]' '"4"/2' 'T2001 4' '$match(s, /[\/]/).index' '1' '$contains("A", /a/i)' 'true' '/a' 'S0302 2' '//' 'S0301 1' )
]

{ #category : 'tests' }
JSONataParsingTest >> testLiterals [

	self assertAll:
		#( '1' '1' '-1.50e2' '-150' '"a\"b"' '"a\"b"' '''it"s''' '"it\"s"' '"\u0041\n"' '"A\u000a"' 'true' 'true' 'null' 'null' '[]' '[]'
		   '{}' '{}' '[1, [2]]' '[1,[2]]' '{"a": {"b": null}}' '{"a":{"b":null}}' )
]

{ #category : 'tests' }
JSONataParsingTest >> testLongExpression [
	"A long chain of operators is no deep nesting for the parser."

	self assert: (JSONata evaluate: ('+' join: ((1 to: 2000) collect: [ :each | '1' ])) on: nil) equals: 2000
]

{ #category : 'tests' }
JSONataParsingTest >> testNames [

	self
		on: '{"a b": {"c.d": 1}, "and": {"or": 2, "in": {"and": 3}}, "$": 4}'
		assertAll: #( '`a b`.`c.d`' '1' '"a b"."c.d"' '1' 'and.or' '2' 'and.in.and' '3' '`$`' '4' )
]

{ #category : 'tests' }
JSONataParsingTest >> testPrecedence [

	self assertAll:
		#( '1 + 2 * 3' '7' '(1 + 2) * 3' '9' '10 - 2 - 3' '5' '2 * 3 % 4' '2' '"a" & 1 + 2' 'T2001 9' '"a" & (1 + 2)' '"a3"' '1 < 2 and 3 < 2 or true'
		   'true' 'false and false or true' 'true' '1 + 1 = 2' 'true' '1 in [1, 2] and true' 'true' 'true ? 1 : false ? 2 : 3'
		   '1' '$x := $y := 3' '3' '-2 - -2' '0' '[1..2 + 1]' '[1,2,3]' )
]

{ #category : 'tests' }
JSONataParsingTest >> testPredicates [

	self
		on: '{"a": [{"b": 1, "c": 5}, {"b": 2, "c": 6}, {"b": 2, "c": 7}]}'
		assertAll:
			#( 'a[b = 2].c' '[6,7]' 'a[b = 2][0].c' '6' 'a[-1].c' '7' 'a[[0, 2]].c' '[5,7]' 'a[b = 2 and c > 6].c' '7' 'a[9]' 'undefined'
			   'a[1.9].c' '6' 'a[$x := 1].c' '6' )
]

{ #category : 'tests' }
JSONataParsingTest >> testPreparedExpression [
	"One expression, many inputs and variables: nothing stays from one evaluation to the next."

	| expression |
	expression := JSONata compile: '($seen := $exists($last); $last := x * $rate; [$seen, $last])'.
	self assert: (expression evaluate: { ('x' -> 2) } asDictionary with: { ('rate' -> 3) } asDictionary) equals: #( false 6 ).
	self assert: (expression evaluate: { ('x' -> 5) } asDictionary with: { ('rate' -> 10) } asDictionary) equals: #( false 50 ).
	self assert: (expression evaluate: { ('x' -> 2) } asDictionary with: { ('rate' -> 3) } asDictionary) equals: #( false 6 )
]

{ #category : 'tests' }
JSONataParsingTest >> testSignatures [

	self assertAll:
		#( 'function($a, $b)<nn:n>{$a + $b}(1, 2)' '3' 'function($a)<n:n>{$a}("x")' 'T0410 22' 'function($a)<a<n>:n>{$sum($a)}(4)'
		   '4' 'function($a)<a<n>>{$a}(["x"])' 'T0412 23' 'function($a)<s-:s>{$a}()' 'undefined' 'function($a)<n<n>>{$a}'
		   'S0401 15' 'function($a)<(sa<n>)>{$a}' 'S0402 14' 'function($a, $b)<n?s:s>{$b}("x")' 'undefined' )
]

{ #category : 'tests' }
JSONataParsingTest >> testTemplates [

	self
		on: '{"a": {"b": [1, 2]}, "n": null}'
		assertAll:
			#( '<<{a.b[0]} and {<<({$sum(a.b)})>>}>>' '"1 and (3)"' '<<{n}{x}{a}>>' '"null{\"b\":[1,2]}"' '<<a \{ {"}"}>>' '"a { }"'
			   '<<a' 'S0107 3' '<<a}>>' 'S0108 4' )
]

{ #category : 'tests' }
JSONataParsingTest >> testVariablesAndBlocks [

	self assertAll:
		#( '($a := 1; $b := $a + 1; $b)' '2' '($a := 1; ($a := 2); $a)' '1' '()' 'undefined' '(1; 2;)' '2' '$nothing' 'undefined'
		   '$a := 5' '5' )
]

{ #category : 'tests' }
JSONataParsingTest >> testVariablesOfTheProgram [

	| expression |
	expression := JSONata compile: '$a + $b'.
	expression
		bind: 'a' to: 1;
		bind: 'b' to: 2.
	self assert: (expression evaluate: nil) equals: 3.
	self assert: (expression evaluate: nil with: { ('b' -> 10) } asDictionary) equals: 11.
	self assert: (expression evaluate: nil) equals: 3
]
