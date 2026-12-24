"
I run the examples in the comments of the classes and on the pages of the documentation. An example is a block of code marked `smalltalk`. A comment after an expression is the text of its value, or the class and the message of the error that it signals. The blocks of a page follow each other, as if they were one.

```smalltalk
3 + 4.	""7""
1 / 0	""ZeroDivide: ""
```

A page can also have blocks marked `jsonata`. After each expression, a comment `/* */` holds its result as JSON, or the word `nothing`, or the code of its error. The input is the last block marked `json` above it.

"
Class {
	#name : 'JSONataCommentTest',
	#superclass : 'TestCase',
	#category : 'JSONata-Tests-Documentation',
	#package : 'JSONata-Tests',
	#tag : 'Documentation'
}

{ #category : 'support' }
JSONataCommentTest >> blocksIn: aString [

	| fence |
	fence := '```'.
	^ ((aString withLineEndings: String lf) splitOn: fence , 'smalltalk') allButFirst collect: [ :each | (each splitOn: fence) first ]
]

{ #category : 'support' }
JSONataCommentTest >> commentedClasses [

	^ #( 'JSONata' 'JSONata-Inspector' 'JSONata-Examples' 'JSONata-Tests' ) flatCollect: [ :name |
		  (PackageOrganizer default packageNamed: name) definedClasses ]
]

{ #category : 'support' }
JSONataCommentTest >> declarationsFor: aString [
	"The variables of an example are not declared in it, as in a playground. A name with a dollar belongs to an expression of the language."

	| names |
	(aString trimLeft beginsWith: '|') ifTrue: [ ^ '' ].
	names := (aString substrings: ' ' , String lf , String tab) overlappingPairsCollect: [ :first :second |
		         (second = ':=' and: [ first allSatisfy: #isAlphaNumeric ]) ifTrue: [ first ] ].
	^ '| {1} |' format: { (' ' join: (names copyWithout: nil) asSet) }
]

{ #category : 'support' }
JSONataCommentTest >> examplesIn: aString [
	"Answer associations between some code and the text of its value."

	^ (self blocksIn: aString) flatCollect: [ :each | self resultsIn: each ]
]

{ #category : 'support' }
JSONataCommentTest >> examplesOnPage: aString [
	"The blocks of a page are one example: the reader follows them from the top."

	^ self resultsIn: ('.' , String lf join: (self blocksIn: aString))
]

{ #category : 'support' }
JSONataCommentTest >> expectedValue: aString [
	"The comment is JSON, `nothing`, or the code of an error."

	aString = 'nothing' ifTrue: [ ^ JSONataCanonicalText of: JSONata undefined ].
	(JSONataError codes includes: aString) ifTrue: [ ^ aString ].
	^ JSONataCanonicalText of: (JSONataTestReader fromString: aString)
]

{ #category : 'support' }
JSONataCommentTest >> expressionFailuresOn: aString named: aName [
	"The input of the expressions is the last block of JSON above them."

	| input failures |
	input := JSONata undefined.
	failures := OrderedCollection new.
	((aString withLineEndings: String lf) splitOn: '```') withIndexDo: [ :part :index |
			index even ifTrue: [
					(part beginsWith: 'json' , String lf) ifTrue: [ input := JSONataTestReader fromString: (part allButFirst: 4) trimBoth ].
					(part beginsWith: 'jsonata' , String lf) ifTrue: [
							(self expressionsIn: (part allButFirst: 7)) do: [ :example |
									| actual |
									actual := self valueOf: example key on: input.
									actual = (self expectedValue: example value) ifFalse: [
											failures add: {
													aName.
													example key.
													example value.
													actual } ] ] ] ] ].
	^ failures
]

{ #category : 'support' }
JSONataCommentTest >> expressionsIn: aBlock [
	"Answer associations between an expression and the text of the comment after it."

	| source examples |
	source := aBlock readStream.
	examples := OrderedCollection new.
	[
		source
			skipSeparators;
			atEnd ] whileFalse: [
			| expression |
			expression := (source upToAll: '/*') trimBoth.
			examples add: expression -> (source upToAll: '*/') trimBoth ].
	^ examples
]

{ #category : 'support' }
JSONataCommentTest >> failuresOf: aCollection in: aName [
	"Answer the examples with another result than they say."

	^ aCollection
		  collect: [ :example |
				  {
					  aName.
					  example value.
					  (self resultOf: example key) } ]
		  thenReject: [ :each | each second = each third ]
]

{ #category : 'support' }
JSONataCommentTest >> isTextOfAnError: aString [

	^ Error allSubclasses anySatisfy: [ :class | aString beginsWith: class name , ':' ]
]

{ #category : 'support' }
JSONataCommentTest >> pages [

	| directory |
	directory := JSONataRepository directory.
	^ { (directory / 'README.md') } , (directory / 'docs' filesMatching: '*.md')
]

{ #category : 'support' }
JSONataCommentTest >> resultOf: aString [

	^ [ (OpalCompiler new evaluate: (self declarationsFor: aString) , aString) printString ]
		  on: Error
		  do: [ :error |
				  '{1}: {2}' format: {
						  error class name.
						  (error messageText ifNil: [ '' ]) } ]
]

{ #category : 'support' }
JSONataCommentTest >> resultsIn: aString [
	"The code for a result is all that was written before its comment, without the statements that signal an error."

	| source code results |
	source := aString readStream.
	results := OrderedCollection new.
	code := String new writeStream.
	[ source atEnd ] whileFalse: [
			| mark |
			mark := nil.
			code nextPutAll: (source upToAnyOf: '"''' do: [ :found | mark := found ]).
			mark = $" ifTrue: [
					| text |
					text := self textIn: source.
					results add: code contents -> text.
					(self isTextOfAnError: text) ifTrue: [
							| kept |
							kept := self withoutLastStatement: code contents.
							code := String new writeStream.
							code nextPutAll: kept ] ].
			mark = $' ifTrue: [
					code
						nextPut: mark;
						nextPutAll: (source upTo: mark);
						nextPut: mark ] ].
	^ results
]

{ #category : 'tests' }
JSONataCommentTest >> testExamplesOfTheClasses [

	self assertEmpty:
		(self commentedClasses flatCollect: [ :class | self failuresOf: (self examplesIn: class comment) in: class name ])
]

{ #category : 'tests' }
JSONataCommentTest >> testExamplesOfTheDocumentation [

	self assert: self pages size > 5.
	self assertEmpty: (self pages flatCollect: [ :page | self failuresOf: (self examplesOnPage: page contents) in: page basename ])
]

{ #category : 'tests' }
JSONataCommentTest >> testExpressionsOfTheDocumentation [

	self assertEmpty: (self pages flatCollect: [ :page | self expressionFailuresOn: page contents named: page basename ])
]

{ #category : 'tests' }
JSONataCommentTest >> testResultsAreFound [

	self assertCollection: (self examplesIn: 'Look: ```smalltalk x := ''a"b''. x size. "3" x "''a""b''" ``` ') asArray equals: {
			(' x := ''a"b''. x size. ' -> '3').
			(' x := ''a"b''. x size.  x ' -> '''a"b''') }
]

{ #category : 'tests' }
JSONataCommentTest >> testWrongExpressionsAreFound [

	| page |
	page := '```json
[1, 2]
```
```jsonata
$[0]   /* 1 */
$.x    /* nothing */
$ + 1  /* T2001 */
$[1]   /* 1 */
```'.
	self assert: (self expressionFailuresOn: page named: 'page') asArray equals: { { 'page'. '$[1]'. '1'. '2' } }
]

{ #category : 'support' }
JSONataCommentTest >> textIn: aStream [
	"Answer the rest of a comment. A quote in it is written twice."

	| text |
	text := aStream upTo: $".
	^ (aStream peekFor: $")
		  ifTrue: [
				  '{1}"{2}' format: {
						  text.
						  (self textIn: aStream) } ]
		  ifFalse: [ text ]
]

{ #category : 'support' }
JSONataCommentTest >> valueOf: anExpression on: anObject [

	^ [ JSONataCanonicalText of: (JSONata evaluate: anExpression on: anObject) ]
		  on: JSONataError
		  do: [ :error | error code ]
]

{ #category : 'support' }
JSONataCommentTest >> withoutLastStatement: aString [
	"In an example, a statement that fails begins on a new line."

	| lines start |
	lines := aString trimRight lines.
	start := lines size.
	[ start > 1 and: [ ((lines at: start - 1) trimRight endsWith: '.') not ] ] whileTrue: [ start := start - 1 ].
	^ String lf join: ((lines first: start - 1) copyWith: '')
]
