"
I read the files of the test suite of the reference once for all the tests that need them.
"
Class {
	#name : 'JSONataSuiteResource',
	#superclass : 'TestResource',
	#instVars : [
		'suite'
	],
	#category : 'JSONata-Tests-Suite',
	#package : 'JSONata-Tests',
	#tag : 'Suite'
}

{ #category : 'running' }
JSONataSuiteResource >> setUp [

	super setUp.
	suite := JSONataSuite new
]

{ #category : 'accessing' }
JSONataSuiteResource >> suite [

	^ suite
]
