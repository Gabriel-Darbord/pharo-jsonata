"
I am one case of the test suite of the reference: an expression, an input, bindings, and what is expected. The input is my `data`, or one of the named datasets of the suite.

I expect one of four things: a `result`, an `undefinedResult`, a `code` of an error, which can come from reading or from evaluating the expression, or an `error`, which tells more about the error of an evaluation.

A case with a time limit and a depth limit runs with both. In the reference, a hook of the test runner then stops the evaluation, with an error of its own, U1001. Here the limits of the library do it: such a case accepts D1011 and D1012 in place of U1001.
"
Class {
	#name : 'JSONataSuiteCase',
	#superclass : 'Object',
	#instVars : [
		'suite',
		'group',
		'fileName',
		'index',
		'json'
	],
	#category : 'JSONata-Tests-Suite',
	#package : 'JSONata-Tests',
	#tag : 'Suite'
}

{ #category : 'instance creation' }
JSONataSuiteCase class >> suite: aSuite group: aString file: aFileName index: anInteger json: aDictionary [

	^ self new
		  setSuite: aSuite
		  group: aString
		  file: aFileName
		  index: anInteger
		  json: aDictionary
]

{ #category : 'accessing' }
JSONataSuiteCase >> bindings [

	^ json at: 'bindings' ifAbsent: [ Dictionary new ]
]

{ #category : 'private' }
JSONataSuiteCase >> codeOf: anError [
	"U1001 is an error of the runner of the reference, and not of the language."

	^ (self isTimeboxed and: [ (json at: 'code' ifAbsent: [ '' ]) = 'U1001' and: [ #( 'D1011' 'D1012' ) includes: anError code ] ])
		  ifTrue: [ 'U1001' ]
		  ifFalse: [ anError code ]
]

{ #category : 'running' }
JSONataSuiteCase >> evaluate: aString on: anObject [

	^ (JSONata compile: aString)
		  limits: self limits;
		  evaluate: anObject with: self bindings
]

{ #category : 'private' }
JSONataSuiteCase >> expectedFields [
	"Answer associations. The runner of the reference looks at the token only when the error comes from reading the expression. I always do."

	self kind = 'error' ifTrue: [ ^ (json at: 'error') associations ].
	^ json associations select: [ :field | #( 'code' 'token' ) includes: field key ]
]

{ #category : 'testing' }
JSONataSuiteCase >> expectsError [

	^ #( 'error' 'code' ) includes: self kind
]

{ #category : 'accessing' }
JSONataSuiteCase >> expression [

	^ json at: 'expr' ifAbsent: [
			  | file |
			  file := json at: 'expr-file' ifAbsent: [ ^ JSONataSuiteError signal: self name , ' has no expression' ].
			  suite textOf: file inGroup: group ]
]

{ #category : 'accessing' }
JSONataSuiteCase >> group [

	^ group
]

{ #category : 'testing' }
JSONataSuiteCase >> hasSeparateExpression [

	^ json includesKey: 'expr-file'
]

{ #category : 'accessing' }
JSONataSuiteCase >> input [

	^ json at: 'data' ifAbsent: [
			  | dataset |
			  dataset := json at: 'dataset' ifAbsent: [ ^ JSONataSuiteError signal: self name , ' has no input' ].
			  dataset ifNil: [ JSONata undefined ] ifNotNil: [ suite datasetNamed: dataset ] ]
]

{ #category : 'testing' }
JSONataSuiteCase >> isTimeboxed [

	^ (json includesKey: 'timelimit') and: [ json includesKey: 'depth' ]
]

{ #category : 'accessing' }
JSONataSuiteCase >> kind [
	"Answer the first of the keys that the runner of the reference looks for."

	^ #( 'undefinedResult' 'result' 'error' 'code' )
		  detect: [ :key | json includesKey: key ]
		  ifNone: [ JSONataSuiteError signal: self name , ' expects nothing' ]
]

{ #category : 'accessing' }
JSONataSuiteCase >> limits [

	^ self isTimeboxed
		  ifTrue: [
				  JSONataLimits new
					  depth: (json at: 'depth');
					  milliseconds: (json at: 'timelimit');
					  yourself ]
		  ifFalse: [ JSONataLimits new ]
]

{ #category : 'accessing' }
JSONataSuiteCase >> name [
	"Answer where I stand: the group, the file and my index in it."

	^ '{1}/{2}#{3}' format: {
			  group.
			  fileName.
			  index }
]

{ #category : 'printing' }
JSONataSuiteCase >> printOn: aStream [

	aStream
		nextPutAll: self name;
		space;
		nextPutAll: self expression
]

{ #category : 'running' }
JSONataSuiteCase >> problem [
	"Answer a text that tells what is wrong, or nil. An error that is not one of the language is always a problem, and so is one that nobody expects."

	| expression input |
	expression := self expression.
	input := self input.
	self kind.
	^ [ self problemOfResult: (self evaluate: expression on: input) ]
		  on: Error
		  do: [ :error |
				  error class == JSONataError
					  ifTrue: [ self problemOfError: error ]
					  ifFalse: [
							  String streamContents: [ :stream |
								  stream << 'Failure of the library or of the runner: ' << error class name << ', ' << error messageText asString ] ] ]
]

{ #category : 'private' }
JSONataSuiteCase >> problemOfError: anError [

	self expectsError ifFalse: [
		^ String streamContents: [ :stream | stream << 'Error ' << anError code << ': ' << anError messageText ] ].
	self expectedFields do: [ :field |
			| actual |
			actual := self valueOf: field key in: anError.
			actual = field value ifFalse: [
					^ '{1} {2} instead of {3}' format: {
							  field key.
							  actual printString.
							  field value printString } ] ].
	^ nil
]

{ #category : 'private' }
JSONataSuiteCase >> problemOfResult: anObject [

	| expected actual |
	self expectsError ifTrue: [ ^ 'No error, but ' , (JSONataCanonicalText of: anObject) ].
	expected := JSONataCanonicalText sortedTextOf: (json at: 'result' ifAbsent: [ JSONata undefined ]).
	actual := JSONataCanonicalText sortedTextOf: anObject.
	^ actual = expected ifFalse: [ String streamContents: [ :stream | stream << actual << ' instead of ' << expected ] ]
]

{ #category : 'initialization' }
JSONataSuiteCase >> setSuite: aSuite group: aString file: aFileName index: anInteger json: aDictionary [

	suite := aSuite.
	group := aString.
	fileName := aFileName.
	index := anInteger.
	json := aDictionary
]

{ #category : 'accessing' }
JSONataSuiteCase >> text [
	"Answer all that the case says, as JSON. The name of its file is not part of it."

	^ JSONataWriter write: json
]

{ #category : 'running' }
JSONataSuiteCase >> tracedProblem [
	"I expect a result. Answer what is wrong when a trace remembers the evaluation, or nil."

	| trace |
	trace := (JSONata compile: self expression)
		         limits: self limits;
		         trace: self input with: self bindings.
	trace stages do: [ :stage | stage items ].
	^ trace hasFailed
		  ifTrue: [ trace error description ]
		  ifFalse: [ self problemOfResult: trace result ]
]

{ #category : 'private' }
JSONataSuiteCase >> valueOf: aString in: anError [

	aString = 'code' ifTrue: [ ^ self codeOf: anError ].
	aString = 'message' ifTrue: [ ^ anError messageText ].
	aString = 'functionName' ifTrue: [ ^ anError token ].
	^ (Dictionary newFromPairs: {
			   'position'.
			   anError position.
			   'token'.
			   anError token.
			   'index'.
			   anError index.
			   'value'.
			   anError value }) at: aString ifAbsent: [
			  JSONataSuiteError signal:
				  (String streamContents: [ :stream | stream << self name << ' expects an unknown property: ' << aString ]) ]
]
