"
I run the workloads of `conformance/large/workloads.json` on large inputs: 100,000 rows, a large group, a deep document, and lines that know their order or not. `tools/benchmark.js` runs the same with the reference. The page docs/speed.md has the results.

```
JSONataBenchmark new report	""""a line for each workload""""
```

`problems` compares each result with the one of the reference, by its hash. JSONataBenchmarkTest runs it.
"
Class {
	#name : 'JSONataBenchmark',
	#superclass : 'Object',
	#instVars : [
		'inputs',
		'workloads'
	],
	#category : 'JSONata-Tests-Large',
	#package : 'JSONata-Tests',
	#tag : 'Large'
}

{ #category : 'inputs' }
JSONataBenchmark >> deep [
	"A thousand levels, with fifty items on each."

	| document |
	1000 to: 1 by: -1 do: [ :level |
		| node |
		node := self object: { 'value'. level. 'items'. ((1 to: 50) collect: [ :value | self object: { 'value'. value } ]) }.
		document ifNotNil: [ node at: 'child' put: document ].
		document := node ].
	^ document
]

{ #category : 'initialization' }
JSONataBenchmark >> initialize [

	super initialize.
	inputs := {
		          ('rows' -> self rows).
		          ('orders' -> self orders).
		          ('join' -> self join).
		          ('deep' -> self deep) } asDictionary.
	workloads := JSONataTestReader fromString: (JSONataRepository directory / 'conformance' / 'large' / 'workloads.json') contents
]

{ #category : 'inputs' }
JSONataBenchmark >> join [

	^ self object: {
			  'orders'.
			  ((1 to: 500) collect: [ :index |
					   self object: {
							   'id'.
							   index.
							   'customer'.
							   (index \\ 200) } ]).
			  'customers'.
			  ((1 to: 200) collect: [ :index |
					   self object: {
							   'id'.
							   index.
							   'name'.
							   ('c' , index printString) } ]) }
]

{ #category : 'inputs' }
JSONataBenchmark >> object: pairs [

	^ OrderedDictionary newFromPairs: pairs
]

{ #category : 'inputs' }
JSONataBenchmark >> orders [

	^ self object: {
			  'orders'.
			  ((1 to: 1000) collect: [ :order |
					   self object: {
							   'id'.
							   order.
							   'lines'.
							   ((1 to: 100) collect: [ :line |
									    self object: {
											    'id'.
											    (order * 1000 + line).
											    'quantity'.
											    (line \\ 7 + 1) } ]) } ]) }
]

{ #category : 'running' }
JSONataBenchmark >> problems [
	"Answer the names of the workloads that do not give what the reference gives."

	^ workloads
		  reject: [ :workload | (SHA256 hashMessage: (JSONataCanonicalText of: (self run: workload))) hex = (workload at: 'sha256') ]
		  thenCollect: [ :workload | workload at: 'name' ]
]

{ #category : 'running' }
JSONataBenchmark >> report [

	^ String streamContents: [ :stream |
			  workloads do: [ :workload |
					  stream << '| ' << (workload at: 'name') << ' | '.
					  stream print: (self timeOf: workload) rounded.
					  stream
						  << ' ms |';
						  lf ] ]
]

{ #category : 'inputs' }
JSONataBenchmark >> rows [

	^ self object: {
			  'rows'.
			  ((1 to: 100000) collect: [ :index |
					   self object: {
							   'id'.
							   index.
							   'customer'.
							   ('c' , (index \\ 1000) printString).
							   'region'.
							   ('r' , (index \\ 10) printString).
							   'quantity'.
							   (index \\ 7 + 1).
							   'price'.
							   (index \\ 100 + 0.5) } ]) }
]

{ #category : 'running' }
JSONataBenchmark >> run: aWorkload [

	| input expression |
	input := inputs at: (aWorkload at: 'data').
	expression := JSONata compile: (aWorkload at: 'expression').
	^ (aWorkload includesKey: 'each')
		  ifTrue: [ (input at: 'rows') collect: [ :row | expression evaluate: row ] ]
		  ifFalse: [ expression evaluate: input ]
]

{ #category : 'running' }
JSONataBenchmark >> timeOf: aWorkload [
	"Answer the milliseconds of the fastest of five runs."

	^ ((1 to: 5) collect: [ :run |
			   Smalltalk garbageCollectMost.
			   [ self run: aWorkload ] timeToRun asMilliSeconds ]) min
]

{ #category : 'accessing' }
JSONataBenchmark >> workloads [

	^ workloads
]
