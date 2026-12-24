"
I check the panes that the inspector shows for an expression, a trace, its stages and an error.
"
Class {
	#name : 'JSONataInspectorTest',
	#superclass : 'JSONataTestCase',
	#category : 'JSONata-Tests-Unit',
	#package : 'JSONata-Tests',
	#tag : 'Unit'
}

{ #category : 'tests' }
JSONataInspectorTest >> testError [

	| error |
	error := self errorOf: [ JSONata compile: 'a.b[' ].
	self assert: (error inspectionPlace: SpPresenter new) text equals: error description
]

{ #category : 'tests' }
JSONataInspectorTest >> testExpression [

	self assert: ((JSONata compile: 'a.b') inspectionSource: SpPresenter new) text equals: 'a.b'
]

{ #category : 'tests' }
JSONataInspectorTest >> testItems [

	| table |
	table := (self trace: 'orders.lines#$i') stages last inspectionItems: SpPresenter new.
	self
		assert: (table items collect: [ :each | self textsOf: table in: each ] as: Array)
		equals: #( #( '0' '10' '{"i":0}' ) #( '1' '5' '{"i":1}' ) #( '2' '7' '{"i":0}' ) )
]

{ #category : 'tests' }
JSONataInspectorTest >> testResult [

	self assert: ((self trace: 'orders.id') inspectionResult: SpPresenter new) text equals: '[1,2]'.
	self assert: ((self trace: 'nothing') inspectionResult: SpPresenter new) text equals: 'undefined'.
	self assert: ((self trace: '1/0') inspectionResult: SpPresenter new) text equals: Float infinity printString.
	self assert: (((self trace: '-"a"') inspectionResult: SpPresenter new) text beginsWith: 'D1002')
]

{ #category : 'tests' }
JSONataInspectorTest >> testStages [

	| tree path stages |
	tree := (self trace: 'orders.lines[0]') inspectionStages: SpPresenter new.
	path := tree roots first.
	self assert: (self textsOf: tree in: path) equals: #( 'orders.lines[0]' '' '[10,7]' ).
	stages := tree children value: path.
	self assert: (self textsOf: tree in: stages second) equals: #( 'lines' '3' '[10,5,7]' ).
	self assert: (self textsOf: tree in: stages third) equals: #( 'lines[0]' '2' '[10,7]' ).
	self assertEmpty: (tree children value: stages third)
]

{ #category : 'tests' }
JSONataInspectorTest >> testStagesOfAPath [

	| path table |
	path := (self trace: 'orders.id') paths first.
	table := path inspectionStages: SpPresenter new.
	self assert: (self textsOf: table in: table items second) equals: #( 'id' '2' '[1,2]' )
]

{ #category : 'support' }
JSONataInspectorTest >> textsOf: aTable in: anItem [

	^ aTable columns collect: [ :column | column evaluation value: anItem ] as: Array
]

{ #category : 'support' }
JSONataInspectorTest >> trace: aString [

	^ (JSONata compile: aString) trace: (self read: '{"orders": [{"id": 1, "lines": [10, 5]}, {"id": 2, "lines": [7]}]}')
]
