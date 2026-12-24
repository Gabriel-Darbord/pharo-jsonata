"
I run the generated expressions, and check that a broken evaluator would be found.

The sample in the repository needs nothing else. The environment variable JSONATA_DIFFERENTIAL names a larger file, which `tools/generate.js` writes. When it is not set, the test of that file is reported as skipped.
"
Class {
	#name : 'JSONataDifferentialTest',
	#superclass : 'JSONataTestCase',
	#category : 'JSONata-Tests-Differential',
	#package : 'JSONata-Tests',
	#tag : 'Differential'
}

{ #category : 'accessing' }
JSONataDifferentialTest >> defaultTimeLimit [

	^ 5 minutes
]

{ #category : 'private' }
JSONataDifferentialTest >> problemsWith: aMethod replacedBy: aString [
	"Answer the problems of the sample while a method has another source. The method is not logged as changed, and it always comes back."

	| class |
	class := aMethod methodClass.
	^ [
		  class addSelectorSilently: aMethod selector withMethod: (class compiler compile: aString).
		  self sample problems ] ensure: [ class addSelectorSilently: aMethod selector withMethod: aMethod ]
]

{ #category : 'accessing' }
JSONataDifferentialTest >> sample [

	^ JSONataDifferential on: JSONataDifferential sampleFile
]

{ #category : 'tests' }
JSONataDifferentialTest >> testBrokenSingletonIsFound [
	"A sequence of one value must become the value."

	| problems |
	problems := self problemsWith: JSONataSequence >> #jsonataCollapsed replacedBy: 'jsonataCollapsed
	^ self isEmpty ifTrue: [ JSONata undefined ] ifFalse: [ self ]'.
	self assert: (problems anySatisfy: [ :each | each value = ('[{1}] instead of {1}' format: { each key expected }) ]).
	self assertEmpty: self sample problems
]

{ #category : 'tests' }
JSONataDifferentialTest >> testCounterexamples [

	self assertEmpty: (JSONataDifferential on: JSONataDifferential counterexamplesFile) problems
]

{ #category : 'tests' }
JSONataDifferentialTest >> testCutFile [

	self
		should: [ JSONataDifferential new readLines: #( '{"seed": 0, "count": 2}' '{"number": 1}' ) ]
		raise: JSONataSuiteError
		whoseDescriptionIncludes: '1 cases instead of 2'
		description: 'The file has one case less than it says'
]

{ #category : 'tests' }
JSONataDifferentialTest >> testDifferencesHaveReasons [
	"A counterexample on which the two libraries agree must not say that they differ."

	| differences |
	differences := (JSONataDifferential on: JSONataDifferential counterexamplesFile) cases select: [ :case | case isDifference ].
	self denyEmpty: differences.
	differences do: [ :case |
			self deny: case expected equals: case referenceText.
			self denyEmpty: case reason ]
]

{ #category : 'tests' }
JSONataDifferentialTest >> testFailureIsNoExpectedError [
	"An error of Pharo is a problem, even where the reference gives an error."

	| case |
	case := JSONataDifferentialCase from: {
			        ('expression' -> '1').
			        ('input' -> 'no JSON').
			        ('code' -> 'T2001').
			        ('position' -> nil) } asDictionary.
	self assert: (case problem beginsWith: 'Failure: ')
]

{ #category : 'tests' }
JSONataDifferentialTest >> testLargeFile [

	| file |
	file := OSEnvironment current at: 'JSONATA_DIFFERENTIAL' ifAbsent: [ ^ self skip: 'JSONATA_DIFFERENTIAL names no file' ].
	self assertEmpty: (JSONataDifferential on: file asFileReference) problems
]

{ #category : 'tests' }
JSONataDifferentialTest >> testMissingBindingIsFound [

	self denyEmpty: (self problemsWith: JSONataFrame >> #lookup: replacedBy: 'lookup: aSymbol
	^ parent lookup: aSymbol').
	self denyEmpty: (self problemsWith: JSONataTuple >> #with:bound: replacedBy: 'with: aName bound: anObject
	^ self').
	self assertEmpty: self sample problems
]

{ #category : 'tests' }
JSONataDifferentialTest >> testSample [

	self assert: self sample cases size equals: 1000.
	self assertEmpty: self sample problems
]

{ #category : 'tests' }
JSONataDifferentialTest >> testWrongResultIsFound [

	| case |
	case := JSONataDifferentialCase from: {
			        ('expression' -> '[1]').
			        ('input' -> nil).
			        ('value' -> '1') } asDictionary.
	self assert: case problem equals: '[1] instead of 1'.
	case := JSONataDifferentialCase from: {
			        ('expression' -> '1 + "a"').
			        ('input' -> nil).
			        ('code' -> 'T2001').
			        ('position' -> 3) } asDictionary.
	self assert: case problem equals: 'T2002 at 3 instead of T2001 at 3'
]
