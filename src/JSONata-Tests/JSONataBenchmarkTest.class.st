"
I check that the results on large inputs are those of the reference. I measure no time: JSONataBenchmark does.
"
Class {
	#name : 'JSONataBenchmarkTest',
	#superclass : 'JSONataTestCase',
	#category : 'JSONata-Tests-Large',
	#package : 'JSONata-Tests',
	#tag : 'Large'
}

{ #category : 'accessing' }
JSONataBenchmarkTest >> defaultTimeLimit [

	^ 5 minutes
]

{ #category : 'tests' }
JSONataBenchmarkTest >> testResultsOnLargeInputs [

	self assertEmpty: JSONataBenchmark new problems
]
