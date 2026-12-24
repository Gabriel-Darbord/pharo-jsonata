"
I check what each message of JSONataExamples answers, and that no example changes the orders.
"
Class {
	#name : 'JSONataExamplesTest',
	#superclass : 'JSONataTestCase',
	#instVars : [
		'examples'
	],
	#category : 'JSONata-Tests-Unit',
	#package : 'JSONata-Tests',
	#tag : 'Unit'
}

{ #category : 'support' }
JSONataExamplesTest >> assert: aSelector gives: aString [

	self assert: (JSONataCanonicalText of: (examples perform: aSelector)) equals: aString.
	self assert: examples orders equals: (STONJSON fromString: examples ordersText)
]

{ #category : 'running' }
JSONataExamplesTest >> setUp [

	super setUp.
	examples := JSONataExamples new
]

{ #category : 'tests' }
JSONataExamplesTest >> testEveryExampleHasATest [

	| tested |
	tested := self class testSelectors collect: [ :selector | (selector allButFirst: 4) uncapitalized asSymbol ].
	self assertCollection: tested includesAll: (JSONataExamples selectorsInProtocol: 'examples')
]

{ #category : 'tests' }
JSONataExamplesTest >> testFirstLineOfEachOrder [

	self assert: #firstLineOfEachOrder gives: '["pen","book","eraser"]'
]

{ #category : 'tests' }
JSONataExamplesTest >> testFirstLineOverall [

	self assert: #firstLineOverall gives: '"pen"'
]

{ #category : 'tests' }
JSONataExamplesTest >> testGroupedReport [

	self
		assert: #groupedReport
		gives: '{"Ada":{"orders":2,"total":29,"products":["pen","ink","eraser"]},"Bob":{"orders":1,"total":21,"products":["book"]}}'
]

{ #category : 'tests' }
JSONataExamplesTest >> testJoinWithCustomers [

	self assert: #joinWithCustomers gives: '["A1 goes to Lyon","A2 goes to Lille","A3 goes to Lyon"]'
]

{ #category : 'tests' }
JSONataExamplesTest >> testOrderTotals [

	self assert: #orderTotals gives: '[{"id":"A1","total":25},{"id":"A2","total":21},{"id":"A3","total":4}]'
]

{ #category : 'tests' }
JSONataExamplesTest >> testOrderedLines [

	self assert: #orderedLines gives: '["pen of A1","book of A2","ink of A1","eraser of A3"]'
]

{ #category : 'tests' }
JSONataExamplesTest >> testRaisedPrices [

	| lines before |
	lines := (examples raisedPrices at: 'orders') first at: 'lines'.
	before := (examples orders at: 'orders') first at: 'lines'.
	self assert: (JSONataCanonicalText sortedTextOf: lines first) equals: '{"isNew":true,"price":11,"product":"pen"}'.
	self assert: (JSONataCanonicalText sortedTextOf: lines second) equals: '{"price":5,"product":"ink","quantity":1}'.
	self assert: (before first at: 'price') equals: 10.
	self assert: examples orders equals: (STONJSON fromString: examples ordersText)
]

{ #category : 'tests' }
JSONataExamplesTest >> testTraceOfFirstLines [

	| trace |
	trace := examples traceOfFirstLines.
	self assert: trace result equals: #( 'pen' 'book' 'eraser' ).
	self assert: (trace stages collect: [ :stage | stage count ] as: Array) equals: #( 3 4 3 3 )
]

{ #category : 'tests' }
JSONataExamplesTest >> testWithDiscounts [

	self assert: #withDiscounts gives: '[22.5,21,3.6]'
]
