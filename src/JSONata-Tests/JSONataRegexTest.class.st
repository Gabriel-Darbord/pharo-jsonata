"
I check the patterns, and the functions that take one.
"
Class {
	#name : 'JSONataRegexTest',
	#superclass : 'JSONataTestCase',
	#category : 'JSONata-Tests-Unit',
	#package : 'JSONata-Tests',
	#tag : 'Unit'
}

{ #category : 'tests' }
JSONataRegexTest >> testFlags [

	self assertAll:
		#( '$contains("ABC", /b/)' 'false' '$contains("ABC", /b/i)' 'true' '$match("a\nb", /^b/m).index' '2' '$contains("a\nb", /^b/)'
		   'false' )
]

{ #category : 'tests' }
JSONataRegexTest >> testInvalidPattern [

	| error |
	error := self errorOf: [ JSONata compile: '$contains(a, /(b/)' ].
	self assert: error code equals: 'S0302'.
	error := self errorOf: [ JSONata compile: '$contains(a, /b**/)' ].
	self assert: error code equals: 'P3001'
]

{ #category : 'tests' }
JSONataRegexTest >> testMatch [

	self assertAll:
		#( '$match("ab12c3", /[a-z](\d)(\d)?/)' '[{"match":"b12","index":1,"groups":["1","2"]},{"match":"c3","index":4,"groups":["3",null]}]'
		   '$match("aaa", /a/, 2).index' '[0,1]' '$match("abc", /x/)' 'undefined' '$match("a", /a/, -1)' 'D3040 7' )
]

{ #category : 'tests' }
JSONataRegexTest >> testPatternAsFunction [

	self assertAll:
		#( '/a/("banana").start' '1' '/a/("banana").next().start' '3' '/x/("banana")' 'undefined' '$filter(["a1", "b"], /\d/)'
		   '"a1"' )
]

{ #category : 'tests' }
JSONataRegexTest >> testReplacementGroups [

	self assertAll: #( '$replace("John Smith", /(\w+)\s(\w+)/, "$2, $1")' '"Smith, John"' '$replace("ab", /(a)(b)/, "$0-$3-$$-$x")'
		   '"ab--$-$x"' '$replace("ab", /(a)/, "$12")' '"a2b"' '$replace("a1b2", /\d/, function($m){$number($m.match) * 2 & ""})'
		   '"a2b4"' '$replace("a", /a/, function($m){1})' 'D3012 9' '$replace("abc", /x*/, "-")' 'D1004 9' )
]

{ #category : 'tests' }
JSONataRegexTest >> testSlowPattern [
	"A pattern that has too many ways to match spends the steps of the evaluation."

	| expression error |
	expression := JSONata compile: '$contains($, /^(a+)+$/)'.
	expression limits: (JSONataLimits new
			 steps: 100000;
			 yourself).
	error := self errorOf: [ expression evaluate: (String new: 40 withAll: $a) , 'b' ].
	self assert: error code equals: 'P1001'.
	self assert: error isLimit
]

{ #category : 'tests' }
JSONataRegexTest >> testSyntax [

	self assertAll:
		#( '$match("aXbXc", /a.*?X/).match' '"aX"' '$match("aXbXc", /a.*X/).match' '"aXbX"' '$contains("foobar", /foo(?=bar)/)'
		   'true' '$contains("foobar", /foo(?!bar)/)' 'false' '$match("price 12", /(?<=price )\d+/).match'
		   '"12"' '$contains("abab", /^(ab)\1$/)' 'true' '$match("2024-05", /(?<y>\d{4})-(?<m>\d\d)/).groups'
		   '["2024","05"]' '$split("a1b22c", /\d+/)' '["a","b","c"]' '$contains("a-b", /[\w-]+/)' 'true' '$contains("x", /[^]/)'
		   'true' )
]
