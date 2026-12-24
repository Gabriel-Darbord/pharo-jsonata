"
I run the whole test suite of the reference, one test for each kind of expectation. The names and the numbers of the cases that must be there are written in my tests, so a file that disappears makes me fail.

The tests about a small suite in memory check the runner itself: a dataset that misses, a wrong result, a wrong error and a case that stands twice must all be seen.
"
Class {
	#name : 'JSONataSuiteTest',
	#superclass : 'JSONataTestCase',
	#category : 'JSONata-Tests-Suite',
	#package : 'JSONata-Tests',
	#tag : 'Suite'
}

{ #category : 'accessing' }
JSONataSuiteTest class >> resources [

	^ { JSONataSuiteResource }
]

{ #category : 'support' }
JSONataSuiteTest >> assertNoProblemIn: aCollection [
	"A failure shows the cases with their problems."

	self assertEmpty: (self pinnedSuite problemsOf: aCollection)
]

{ #category : 'support' }
JSONataSuiteTest >> casesOfKind: aString [

	^ self pinnedSuite cases select: [ :case | case kind = aString ]
]

{ #category : 'accessing' }
JSONataSuiteTest >> defaultTimeLimit [

	^ 5 minutes
]

{ #category : 'accessing' }
JSONataSuiteTest >> pinnedSuite [

	^ JSONataSuiteResource current suite
]

{ #category : 'support' }
JSONataSuiteTest >> problemIn: aString [

	^ (self smallSuite: aString) cases first problem
]

{ #category : 'support' }
JSONataSuiteTest >> smallDirectory: aString [
	"Answer a directory in memory with one dataset and one group with one file, that has the given text."

	| directory |
	directory := FileSystem memory root.
	(directory / 'datasets') ensureCreateDirectory.
	(directory / 'groups' / 'small') ensureCreateDirectory.
	directory / 'datasets' / 'known.json' writeStreamDo: [ :stream | stream nextPutAll: '{"a": [1, 2]}' ].
	directory / 'groups' / 'small' / 'case000.json' writeStreamDo: [ :stream | stream nextPutAll: aString ].
	^ directory
]

{ #category : 'support' }
JSONataSuiteTest >> smallSuite: aString [

	^ JSONataSuite on: (self smallDirectory: aString)
]

{ #category : 'tests - pinned suite' }
JSONataSuiteTest >> testCodes [

	self assertNoProblemIn: (self casesOfKind: 'code')
]

{ #category : 'tests - pinned suite' }
JSONataSuiteTest >> testCount [

	self assert: self pinnedSuite groupDirectories size equals: 103.
	self assert: self pinnedSuite files size equals: 1414.
	self assert: self pinnedSuite cases size equals: 2020.
	self assert: self pinnedSuite datasets size equals: 28
]

{ #category : 'tests - pinned suite' }
JSONataSuiteTest >> testCountOfKinds [

	self assert: (self casesOfKind: 'result') size equals: 1553.
	self assert: (self casesOfKind: 'undefinedResult') size equals: 139.
	self assert: (self casesOfKind: 'code') size equals: 296.
	self assert: (self casesOfKind: 'error') size equals: 32.
	self assert: (self pinnedSuite cases count: [ :case | case hasSeparateExpression ]) equals: 28.
	self assert: (self pinnedSuite cases count: [ :case | case isTimeboxed ]) equals: 11
]

{ #category : 'tests - runner' }
JSONataSuiteTest >> testDuplicate [

	self assertEmpty: (self smallSuite: '[{"expr": "a"}, {"expr": "b"}]') duplicates.
	self assert: (self smallSuite: '[{"expr": "a"}, {"expr": "b"}, {"expr": "a"}]') duplicates equals: #( 'small/case000.json#3' )
]

{ #category : 'tests - pinned suite' }
JSONataSuiteTest >> testErrors [

	self assertNoProblemIn: (self casesOfKind: 'error')
]

{ #category : 'tests - runner' }
JSONataSuiteTest >> testGoodCases [

	self assert: (self problemIn: '{"expr": "a", "dataset": "known", "bindings": {}, "result": [1, 2]}') isNil.
	self assert: (self problemIn: '{"expr": "b", "dataset": "known", "bindings": {}, "undefinedResult": true}') isNil.
	self assert: (self problemIn: '{"expr": "-a", "dataset": "known", "bindings": {}, "code": "D1002"}') isNil
]

{ #category : 'tests - runner' }
JSONataSuiteTest >> testLimitIsNoExpectedError [
	"The errors of the limits stand for the error of the runner of the reference in a timeboxed case only."

	| case |
	case := '{"expr": "($f := function(){1 + $f()}; $f())", "dataset": null, "code": "U1001"'.
	self assert: (self problemIn: case , ', "timelimit": 1000, "depth": 50}') isNil.
	self assert: (self problemIn: case , '}') equals: 'code ''D1011'' instead of ''U1001'''
]

{ #category : 'tests - runner' }
JSONataSuiteTest >> testMissingDataset [

	self
		should: [ self problemIn: '{"expr": "a", "dataset": "unknown", "bindings": {}, "undefinedResult": true}' ]
		raise: JSONataSuiteError
]

{ #category : 'tests - runner' }
JSONataSuiteTest >> testMissingDirectory [

	self should: [ JSONataSuite on: FileSystem memory root ] raise: JSONataSuiteError
]

{ #category : 'tests - runner' }
JSONataSuiteTest >> testMissingExpectation [

	self should: [ self problemIn: '{"expr": "a", "dataset": "known"}' ] raise: JSONataSuiteError
]

{ #category : 'tests - runner' }
JSONataSuiteTest >> testMissingExpression [

	self should: [ self problemIn: '{"expr-file": "unknown.jsonata", "dataset": "known", "result": 1}' ] raise: JSONataSuiteError
]

{ #category : 'tests - pinned suite' }
JSONataSuiteTest >> testNoDuplicate [
	"The reference itself has these cases twice. A case that comes to this list was copied over another one."

	self
		assert: self pinnedSuite duplicates
		equals: #( 'default-operator/case013.json#1' 'function-max/case002.json#1' 'function-substring/case008.json#1'
			   'hof-reduce/case004.json#1' 'transforms/case011.json#1' 'variables/case001.json#1' 'wildcards/case004.json#1'
			   'wildcards/case005.json#1' )
]

{ #category : 'tests - pinned suite' }
JSONataSuiteTest >> testNoFileChanged [
	"A file that is changed, replaced by another one, lost or added is in this list."

	self assertEmpty: (self pinnedSuite filesDifferentFrom: self pinnedSuite storedHashes)
]

{ #category : 'tests - runner' }
JSONataSuiteTest >> testReplacedFile [

	| directory suite hashes |
	directory := self smallDirectory: '{"expr": "a"}'.
	directory / 'groups' / 'small' / 'case000.json' copyTo: directory / 'groups' / 'small' / 'case002.json'.
	directory / 'groups' / 'small' / 'case001.json' writeStreamDo: [ :stream | stream nextPutAll: '{"expr": "b"}' ].
	suite := JSONataSuite on: directory.
	hashes := suite hashes.
	self assertEmpty: (suite filesDifferentFrom: hashes).
	(directory / 'groups' / 'small' / 'case001.json') delete.
	directory / 'groups' / 'small' / 'case000.json' copyTo: directory / 'groups' / 'small' / 'case001.json'.
	directory / 'groups' / 'small' / 'case002.json' renameTo: 'case003.json'.
	self
		assert: (suite filesDifferentFrom: hashes)
		equals: #( 'groups/small/case001.json' 'groups/small/case002.json' 'groups/small/case003.json' )
]

{ #category : 'tests - pinned suite' }
JSONataSuiteTest >> testResults [

	self assertNoProblemIn: (self casesOfKind: 'result')
]

{ #category : 'tests - pinned suite' }
JSONataSuiteTest >> testUndefinedResults [

	self assertNoProblemIn: (self casesOfKind: 'undefinedResult')
]

{ #category : 'tests - runner' }
JSONataSuiteTest >> testWrongError [

	self
		assert: (self problemIn: '{"expr": "-a", "dataset": "known", "code": "T2001"}')
		equals: 'code ''D1002'' instead of ''T2001'''.
	self assert: (self problemIn: '{"expr": "a", "dataset": "known", "code": "T2001"}') equals: 'No error, but [1,2]'.
	self assert: ((self problemIn: '{"expr": "-a", "dataset": "known", "result": 1}') beginsWith: 'Error D1002')
]

{ #category : 'tests - runner' }
JSONataSuiteTest >> testWrongResult [

	self assert: (self problemIn: '{"expr": "a", "dataset": "known", "result": [1, 3]}') equals: '[1,2] instead of [1,3]'.
	self assert: (self problemIn: '{"expr": "a[0]", "dataset": "known", "result": [1]}') equals: '1 instead of [1]'.
	self assert: (self problemIn: '{"expr": "a[0]", "dataset": "known", "undefinedResult": true}') equals: '1 instead of undefined'.
	self assert: (self problemIn: '{"expr": "b", "dataset": "known", "result": null}') equals: 'undefined instead of null'
]
