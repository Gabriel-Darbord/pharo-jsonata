"
I am a regular expression of an expression, such as `/ab+/i`. I follow JavaScript without its `u` flag: a string is a list of UTF-16 units, `i` ignores the case and `m` makes `^` and `$` stop at each line.

	((JSONataRegex pattern: '(\w)(\d)?' flags: '') matchIn: 'xy7' from: 1) text >>> 'y7'

I am compiled once, and I hold nothing about a search: JSONataPatternMachine does.
"
Class {
	#name : 'JSONataRegex',
	#superclass : 'Object',
	#instVars : [
		'pattern',
		'flags',
		'first',
		'slotCount',
		'groupCount'
	],
	#category : 'JSONata-Patterns',
	#package : 'JSONata',
	#tag : 'Patterns'
}

{ #category : 'instance creation' }
JSONataRegex class >> pattern: aString flags: anotherString [

	^ self new setPattern: aString flags: anotherString
]

{ #category : 'accessing' }
JSONataRegex >> flags [

	^ flags
]

{ #category : 'matching' }
JSONataRegex >> matchIn: aString from: anInteger [
	"Answer the first match as the usual limits allow it. For one evaluation, use the message that takes it."

	^ self matchIn: (JSONataStrings unitsOf: aString) from: anInteger evaluation: (JSONataEvaluation new
			   limits: JSONataLimits new;
			   yourself)
]

{ #category : 'matching' }
JSONataRegex >> matchIn: units from: anInteger evaluation: anEvaluation [
	"Answer the first match that starts at the offset or after it, or nil. The string is a list of UTF-16 units."

	| slots |
	slots := (JSONataPatternMachine units: units slotCount: slotCount evaluation: anEvaluation) search: first from: anInteger.
	^ slots ifNotNil: [
			  JSONataMatch new
				  units: units offsets: (slots first: 2 * (groupCount + 1));
				  yourself ]
]

{ #category : 'accessing' }
JSONataRegex >> pattern [

	^ pattern
]

{ #category : 'initialization' }
JSONataRegex >> setPattern: aString flags: anotherString [

	| parser |
	pattern := aString.
	flags := anotherString.
	flags asSet size = flags size ifFalse: [
			^ (JSONataError code: 'P3001')
				  insertAt: 'message' put: 'a flag is given twice';
				  signal ].
	parser := JSONataPatternParser new
		          source: aString ignoresCase: (flags includes: $i) isMultiline: (flags includes: $m);
		          yourself.
	first := parser parse.
	slotCount := parser slotCount.
	groupCount := parser groupCount
]
