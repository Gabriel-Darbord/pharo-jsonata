"
I check the functions on strings, and what they do with a character outside the first plane of Unicode.
"
Class {
	#name : 'JSONataStringLibraryTest',
	#superclass : 'JSONataTestCase',
	#category : 'JSONata-Tests-Unit',
	#package : 'JSONata-Tests',
	#tag : 'Unit'
}

{ #category : 'tests' }
JSONataStringLibraryTest >> testCaseAndSpaces [

	self assertAll:
		#( '$uppercase("aBc")' '"ABC"' '$lowercase("ABc")' '"abc"' '$trim("  a \n b  ")' '"a b"' '$pad("a", 3)' '"a  "' '$pad("a", -3, "#")'
		   '"##a"' '$pad("a", 5, "xy")' '"axyxy"' )
]

{ #category : 'tests' }
JSONataStringLibraryTest >> testCaseOfSpecialLetters [

	| sharpS |
	sharpS := String with: (Character value: 16rDF).
	self assert: (JSONata evaluate: '$uppercase($)' on: sharpS) equals: 'SS'.
	self
		assert: (JSONata evaluate: '$lowercase($)' on: (String with: (Character value: 16rC9)))
		equals: (String with: (Character value: 16rE9))
]

{ #category : 'tests' }
JSONataStringLibraryTest >> testEncodings [

	self assertAll: #( '$base64encode("hello")' '"aGVsbG8="' '$base64decode("aGVsbG8=")' '"hello"' '$encodeUrlComponent("?x=a b")'
		   '"%3Fx%3Da%20b"' '$encodeUrl("http://a.b/?x=a b")' '"http://a.b/?x=a%20b"' '$decodeUrlComponent("%3Fx%3D")'
		   '"?x="' '$decodeUrl("a%20b")' '"a b"' '$decodeUrl("%")' 'D3140 11' )
]

{ #category : 'tests' }
JSONataStringLibraryTest >> testParts [

	self assertAll:
		#( '$substring("hello", 1, 3)' '"ell"' '$substring("hello", -3, 2)' '"ll"' '$substring("hello", 9)' '""' '$substringBefore("a-b-c", "-")'
		   '"a"' '$substringAfter("a-b-c", "-")' '"b-c"' '$substringAfter("abc", "-")' '"abc"' '$length("abc")' '3' '$length(1)'
		   'T0410 8' )
]

{ #category : 'tests' }
JSONataStringLibraryTest >> testReplace [

	self assertAll: #( '$replace("a.b.c", ".", "-")' '"a-b-c"' '$replace("a.b.c", ".", "-", 1)' '"a-b.c"' '$replace("a", "", "b")'
		   'D3010 9' '$replace("a", "a", "b", -1)' 'D3011 9' '$contains("abc", "bc")' 'true' )
]

{ #category : 'tests' }
JSONataStringLibraryTest >> testSplitAndJoin [

	self assertAll:
		#( '$split("a,b,c", ",")' '["a","b","c"]' '$split("a,b,c", ",", 2)' '["a","b"]' '$split("ab", "")' '["a","b"]' '$split("a", ",", -1)'
		   'D3020 7' '$join(["a", "b"], "-")' '"a-b"' '$join("a")' '"a"' '$join([1])' 'T0412 6' )
]

{ #category : 'tests' }
JSONataStringLibraryTest >> testString [

	self assertAll:
		#( '$string(5)' '"5"' '$string({"a": [1, null]})' '"{\"a\":[1,null]}"' '$string([1, 2], true)' '"[\u000a  1,\u000a  2\u000a]"'
		   '$string("a")' '"a"' '$string(x)' 'undefined' '$string(1/0)' 'D3001 8' '1 & null & true & x' '"1nulltrue"' '$string(0.1 + 0.2)'
		   '"0.3"' '$string(1e21)' '"1e+21"' )
]

{ #category : 'tests' }
JSONataStringLibraryTest >> testStringOfNumbers [
	"Only a number that is not whole is rounded to 15 digits. The copy that a transform makes follows the same rule."

	self assertAll:
		#( '$string(0.1 + 0.2)' '"0.3"' '$string(1234567890.123456789)' '"1234567890.12346"' '$string(1e21)' '"1e+21"' '$string(123456789012345678)'
		   '"123456789012345680"' '"" & 12345678901234567890' '"12345678901234567000"' '$string([-1.2345678901234567e30])'
		   '"[-1.2345678901234567e+30]"' ).
	self on: '{"a": 123456789012345680}' assertAll: #( '$string($ ~> |$|{"b": 1}|)' '"{\"a\":123456789012345680,\"b\":1}"' )
]

{ #category : 'tests' }
JSONataStringLibraryTest >> testUnicode [
	"$length, $substring and $pad count characters. A character outside the first plane is one character."

	| smile |
	smile := String with: (Character value: 16r1F600).
	self assert: (JSONata evaluate: '$length($)' on: smile , 'a') equals: 2.
	self assert: (JSONata evaluate: '$substring($, 1)' on: smile , 'a') equals: 'a'.
	self assert: (JSONata evaluate: '$pad($, 4, "-")' on: smile , 'a') equals: smile , 'a--'.
	self assert: (JSONata evaluate: '$split($, "a")' on: smile , 'a') equals: {
			smile.
			'' }.
	self assert: (JSONata evaluate: '"\ud83d\ude00"' on: nil) equals: smile
]

{ #category : 'tests' }
JSONataStringLibraryTest >> testUnicodeAndPatterns [
	"The places that a pattern gives count such a character twice, as in the reference: a pattern works on the units of UTF-16. An empty separator cuts it in two."

	| smile |
	smile := String with: (Character value: 16r1F600).
	self assert: (JSONata evaluate: '$match($, /a/).index' on: smile , 'a') equals: 2.
	self assert: (JSONata evaluate: '$replace($, /a/, "b")' on: smile , 'a') equals: smile , 'b'.
	self assert: (JSONata evaluate: '$split($, "")' on: smile , 'a') size equals: 3
]
