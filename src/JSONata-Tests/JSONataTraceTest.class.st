"
I check what a trace remembers of an evaluation, and that looking at it evaluates nothing again.
"
Class {
	#name : 'JSONataTraceTest',
	#superclass : 'JSONataTestCase',
	#category : 'JSONata-Tests-Unit',
	#package : 'JSONata-Tests',
	#tag : 'Unit'
}

{ #category : 'accessing' }
JSONataTraceTest class >> resources [

	^ { JSONataSuiteResource }
]

{ #category : 'support' }
JSONataTraceTest >> assertStagesOf: aTrace equal: aTable [
	"The table holds the label of a stage and the text of its items by turns."

	self
		assert: (aTrace stages
				 flatCollect: [ :stage |
						 {
							 stage label.
							 (JSONataCanonicalText of: stage items) } ]
				 as: Array)
		equals: aTable
]

{ #category : 'support' }
JSONataTraceTest >> orders [

	^ self read: '{"orders": [{"id": 1, "lines": [{"price": 10}, {"price": 5}]}, {"id": 2, "lines": [{"price": 7}]}]}'
]

{ #category : 'tests' }
JSONataTraceTest >> testCallbackRunsOnce [

	| expression count trace |
	count := 0.
	expression := JSONata compile: 'orders.$rate(id)[$ > 10]'.
	expression define: 'rate' as: [ :id |
			count := count + 1.
			id * 10 ].
	trace := expression trace: self orders.
	self assert: count equals: 2.
	self assert: (trace paths first stages at: 2) items equals: #( 10 20 ).
	self assert: (trace paths first stages at: 3) items equals: #( 20 ).
	self assert: trace result equals: 20.
	self assert: count equals: 2
]

{ #category : 'tests' }
JSONataTraceTest >> testError [

	| trace |
	trace := self trace: 'orders.lines[0].(price + "a")'.
	self assert: trace hasFailed.
	self assert: trace error code equals: 'T2002'.
	self assert: trace result equals: JSONata undefined.
	self assert: trace paths first stages size equals: 4.
	self assert: (trace paths first stages at: 3) count equals: 2
]

{ #category : 'tests' }
JSONataTraceTest >> testFirstOfEachAndFirstOfAll [

	| trace |
	trace := self trace: 'orders.lines[0].price'.
	self assert: trace result equals: #( 10 7 ).
	self assert: (trace stages collect: [ :stage | stage label ] as: Array) equals: #( 'orders' 'lines' 'lines[0]' 'price' ).
	self assert: (trace stages collect: [ :stage | stage count ] as: Array) equals: #( 2 3 2 2 ).
	trace := self trace: '(orders.lines)[0].price'.
	self assert: trace result equals: 10.
	self assert: trace paths first stages first count equals: 1
]

{ #category : 'tests' }
JSONataTraceTest >> testInnerPaths [

	| trace |
	trace := self trace: 'orders[id = 2].id'.
	self assertStagesOf: trace equal: {
			'orders'.
			(JSONataCanonicalText of: (self orders at: 'orders')).
			'orders[id = 2]'.
			(JSONataCanonicalText of: { (self orders at: 'orders') second }).
			'id'.
			'[1]'.
			'id'.
			'[2]'.
			'id'.
			'[2]' }.
	self assert: trace paths size equals: 1.
	self assert: trace paths first stages second paths size equals: 2
]

{ #category : 'tests' }
JSONataTraceTest >> testOneItem [
	"A stage holds items, and the value of the path tells what they become."

	| path |
	path := (self trace: 'orders[id = 2].id') paths first.
	self assert: path stages last items equals: #( 2 ).
	self assert: path result equals: 2.
	path := (self trace: 'orders[id = 3].id') paths first.
	self assertEmpty: path stages second items.
	self assert: path result equals: JSONata undefined
]

{ #category : 'tests' }
JSONataTraceTest >> testRoom [
	"The items that do not fit are counted."

	| trace stage |
	trace := (JSONata compile: '$.(a)') trace: ((1 to: 20000) collect: [ :each | { ('a' -> each) } asDictionary ]).
	self deny: trace isComplete.
	self assert: trace result size equals: 20000.
	stage := trace paths first stages last.
	self assert: stage count equals: 20000.
	self assert: stage items size < 20000
]

{ #category : 'tests' }
JSONataTraceTest >> testSameValueAsEvaluation [
	"A trace changes nothing in what the pinned suite gives."

	JSONataSuiteResource current suite cases do: [ :case |
		case kind = 'result' ifTrue: [ self assert: case tracedProblem isNil description: case name ] ]
]

{ #category : 'tests' }
JSONataTraceTest >> testSortAndGroup [

	| stages |
	stages := (self trace: 'orders.lines^(price){$string(price): price * 2}') paths first stages.
	self
		assert: (stages collect: [ :stage | stage label ] as: Array)
		equals: #( 'orders' 'lines' 'orders.lines^(price)' 'orders.lines^(price){$string(price): price * 2}' ).
	self assert: (JSONataCanonicalText of: stages third items) equals: '[{"price":5},{"price":7},{"price":10}]'.
	self assert: (stages last items first at: '5') equals: 10
]

{ #category : 'tests' }
JSONataTraceTest >> testVariables [

	| trace stage |
	trace := self trace: 'orders.lines#$i.{"i": $i, "id": %.id}'.
	stage := trace paths first stages second.
	self assert: (stage variables collect: [ :each | each at: 'i' ]) equals: #( 0 1 0 ).
	self assert: (stage variables collect: [ :each | each size ]) equals: #( 1 1 1 ).
	self assertEmpty: (self trace: 'orders.lines') stages last variables
]

{ #category : 'support' }
JSONataTraceTest >> trace: aString [

	^ (JSONata compile: aString) trace: self orders
]
