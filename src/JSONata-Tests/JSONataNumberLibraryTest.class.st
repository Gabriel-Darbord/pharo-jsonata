"
I check the functions on numbers, the pictures that format them, and the numbers that a double does not hold.
"
Class {
	#name : 'JSONataNumberLibraryTest',
	#superclass : 'JSONataTestCase',
	#category : 'JSONata-Tests-Unit',
	#package : 'JSONata-Tests',
	#tag : 'Unit'
}

{ #category : 'private' }
JSONataNumberLibraryTest >> inverseOf: aString [

	^ JSONata evaluate: ('1 / ({1})' format: { aString }) on: (self read: '{"a": 0}')
]

{ #category : 'tests' }
JSONataNumberLibraryTest >> testExactPower [
	"The exact power is 11398895185373143, between two doubles: the even one is right. The text shows the double, whose last digit is 4."

	self assertAll: #( '$power(7, 19)' '11398895185373144' '$power(9, 17)' '16677181699666568' )
]

{ #category : 'tests' }
JSONataNumberLibraryTest >> testFormatBase [
	"The text of a number that is larger than 2 raisedTo: 53 ends with zeros, and JavaScript decides how many."

	self assertAll:
		#( '$formatBase(100, 2)' '"1100100"' '$formatBase(255, 16)' '"ff"' '$formatBase(1, 1)' 'D3100 12' '$formatBase(2.5)'
		   '"2"' '$formatBase(1e21, 36)' '"5v1j4f4ds7c000"' '$formatBase(-1e17, 3)' '"-122222200201121122011121220002021100"'
		   '$formatBase(1663670057154798600, 6)' '"203501054521131400215400"' )
]

{ #category : 'tests' }
JSONataNumberLibraryTest >> testFormatInteger [

	self assertAll: #( '$formatInteger(2789, "w")' '"two thousand, seven hundred and eighty-nine"'
		   '$formatInteger(1999, "I")' '"MCMXCIX"' '$formatInteger(28, "A")' '"AB"' '$formatInteger(1234567, "#,##0")'
		   '"1,234,567"' '$formatInteger(3, "1;o")' '"3rd"' '$formatInteger(22, "Ww;o")' '"Twenty-Second"' )
]

{ #category : 'tests' }
JSONataNumberLibraryTest >> testFormatNumber [

	self assertAll:
		#( '$formatNumber(1234.5, "#,##0.00")' '"1,234.50"' '$formatNumber(-3, "0;(0)")' '"(3)"' '$formatNumber(0.14, "01%")'
		   '"14%"' '$formatNumber(1234, "0.0e0")' '"1.2e3"' '$formatNumber(1234.5, "#.##0,00", {"decimal-separator": ",", "grouping-separator": "."})'
		   '"1.234,50"' '$formatNumber(0.14, "###pm", {"per-mille": "pm"})' '"140pm"' '$formatNumber(1, "0.0.0")'
		   'D3081 14' '$formatNumber(1, "a")' 'D3086 14' )
]

{ #category : 'tests' }
JSONataNumberLibraryTest >> testFractionOfTheProgram [
	"A program can hold numbers that JSON does not have."

	self assert: (JSONata evaluate: '$ * 3' on: 1 / 4) equals: 0.75.
	self assert: (JSONata evaluate: '$ + 1' on: 1.5s2) equals: 2.5
]

{ #category : 'tests' }
JSONataNumberLibraryTest >> testMinusZero [
	"Only a division tells minus zero from zero. The result of an expression has none, because its text is 0 in JavaScript."

	#( '-0' '-a' '0 * -5' '-5 % 5' '0 / -5' '-0 - 0' '$ceil(-0.4)' '$floor(-0)' '$number("-0")' '$number("-1e-400")'
	   '$sqrt(-0)' '$power(-0, 3)' '$min([0, -0])' ) do: [ :source |
			self assert: source -> (self inverseOf: source) equals: source -> Float negativeInfinity.
			self assert: (JSONata evaluate: source on: (self read: '{"a": 0}')) printString equals: '0' ].
	#( '0' '--0' '-0 + 0' '0 * 5' '5 % 5' '$abs(-0)' '$round(-0.4)' '$sum([-0])' '$power(-0, 2)' '$max([-0, 0])' ) do: [ :source |
		self assert: source -> (self inverseOf: source) equals: source -> Float infinity ].
	self
		assert: (JSONata evaluate: '[-0 = 0, 0 in [-0], $count($distinct([0, -0])), $string(-0)]' on: nil)
		equals: #( true true 1 '0' )
]

{ #category : 'tests' }
JSONataNumberLibraryTest >> testNumber [

	self assertAll:
		#( '$number("1.5")' '1.5' '$number("0x1F")' '31' '$number("0b11")' '3' '$number(true)' '1' '$number("a")' 'D3030 8' '$number(null)'
		   'T0410 8' '$number("")' 'D3030 8' )
]

{ #category : 'tests' }
JSONataNumberLibraryTest >> testNumbersOutsideTheExactRange [
	"A number is a double. An integer that no double holds is rounded when the expression computes with it, but it goes through unchanged."

	self assert: (JSONata evaluate: '$ = 9007199254740993' on: 9007199254740992).
	self assert: (JSONata evaluate: '$ + 1' on: 9007199254740992) equals: 9007199254740992.
	self assert: (JSONata evaluate: 'a' on: { ('a' -> 9007199254740993) } asDictionary) equals: 9007199254740993.
	self assert: (JSONata evaluate: 'a + 0' on: { ('a' -> 9007199254740993) } asDictionary) equals: 9007199254740992
]

{ #category : 'tests' }
JSONataNumberLibraryTest >> testOverflow [
	"An operation may give an infinite number, but no operation and no function takes one."

	self assertAll: #( '1e308 * 10' 'Infinity' '1e308 * 10 + 1' 'D1001 12' '$string(1/0)' 'D3001 8' '$power(10, 400)'
	   'D3061 7' )
]

{ #category : 'tests' }
JSONataNumberLibraryTest >> testParseInteger [

	self assertAll: #( '$parseInteger("MCMXCIX", "I")' '1999' '$parseInteger("twelve thousand, four hundred and seventy-six", "w")'
		   '12476' '$parseInteger("1,234,567", "#,##0")' '1234567' '$parseInteger("AB", "A")' '28' )
]

{ #category : 'tests' }
JSONataNumberLibraryTest >> testPowersAndRoots [

	self assertAll:
		#( '$power(2, 10)' '1024' '$power(2, 0.5)' '1.4142135623730951' '$sqrt(16)' '4' '$sqrt(-1)' 'D3060 6' '$power(-8, 1/3)'
		   'D3061 7' '7 % 3' '1' '-7 % 3' '-1' '5.5 % 2' '1.5' )
]

{ #category : 'tests' }
JSONataNumberLibraryTest >> testRounding [

	self assertAll:
		#( '$round(2.5)' '2' '$round(3.5)' '4' '$round(-1.5)' '-2' '$round(1.005, 2)' '1' '$round(12345, -2)' '12300' '$floor(-1.5)'
		   '-2' '$ceil(1.2)' '2' '$abs(-3)' '3' )
]

{ #category : 'tests' }
JSONataNumberLibraryTest >> testTextBetweenTwoNumbers [
	"Each of these doubles is exactly between two shortest texts. JavaScript takes the even one, unless it names another double."

	#( 1864280433514165.25 '1864280433514165.2' 1864280433514165.75 '1864280433514165.8' 138327147350373.125 '138327147350373.12'
	   5.9604644775390625e-8 '5.960464477539063e-8' ) pairsDo: [ :number :text |
		self assert: (JSONataWriter write: number) equals: text ]
]
