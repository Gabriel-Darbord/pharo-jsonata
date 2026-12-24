Extension { #name : 'JSONataTracedPath' }

{ #category : '*JSONata-Inspector' }
JSONataTracedPath >> inspectionChildren [

	^ stages
]

{ #category : '*JSONata-Inspector' }
JSONataTracedPath >> inspectionCount [
	"The number of items is that of a stage."

	^ ''
]

{ #category : '*JSONata-Inspector' }
JSONataTracedPath >> inspectionStages: aBuilder [

	<inspectorPresentationOrder: 0 title: 'Stages'>
	^ aBuilder newTable
		  beResizable;
		  addColumn: (SpStringTableColumn title: 'Stage' evaluated: [ :each | each label ]);
		  addColumn: (SpStringTableColumn title: 'Items' evaluated: [ :each | each inspectionCount ]);
		  addColumn: (SpStringTableColumn title: 'Value' evaluated: [ :each | each inspectionValue ]);
		  items: stages;
		  yourself
]

{ #category : '*JSONata-Inspector' }
JSONataTracedPath >> inspectionValue [

	^ (trace inspectionTextOf: self result) contractTo: 200
]
