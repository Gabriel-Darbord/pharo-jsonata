Extension { #name : 'JSONataTracedStage' }

{ #category : '*JSONata-Inspector' }
JSONataTracedStage >> inspectionChildren [

	^ paths
]

{ #category : '*JSONata-Inspector' }
JSONataTracedStage >> inspectionCount [
	"When the trace was full, some items were counted and not kept."

	^ values size = count
		  ifTrue: [ count printString ]
		  ifFalse: [
				  '{1}, {2} kept' format: {
						  count.
						  values size } ]
]

{ #category : '*JSONata-Inspector' }
JSONataTracedStage >> inspectionItems: aBuilder [

	<inspectorPresentationOrder: 0 title: 'Items'>
	| variables |
	variables := self variables.
	^ aBuilder newTable
		  beResizable;
		  addColumn: (SpStringTableColumn title: 'Index' evaluated: [ :each | each key printString ]);
		  addColumn: (SpStringTableColumn title: 'Value' evaluated: [ :each | trace inspectionTextOf: each value ]);
		  addColumn: (SpStringTableColumn
				   title: 'Variables'
				   evaluated: [ :each | trace inspectionTextOf: (variables at: each key + 1 ifAbsent: [ '' ]) ]);
		  items: (self items withIndexCollect: [ :each :index | index - 1 -> each ]);
		  yourself
]

{ #category : '*JSONata-Inspector' }
JSONataTracedStage >> inspectionValue [

	^ (trace inspectionTextOf: self items) contractTo: 200
]
