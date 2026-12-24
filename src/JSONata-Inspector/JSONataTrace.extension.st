Extension { #name : 'JSONataTrace' }

{ #category : '*JSONata-Inspector' }
JSONataTrace >> inspectionResult: aBuilder [

	<inspectorPresentationOrder: 10 title: 'Result'>
	^ aBuilder newText
		  text: (error ifNil: [ self inspectionTextOf: result ] ifNotNil: [ error description ]);
		  beNotEditable;
		  yourself
]

{ #category : '*JSONata-Inspector' }
JSONataTrace >> inspectionStages: aBuilder [
	"Select a stage to see its items. Nothing is evaluated again."

	<inspectorPresentationOrder: 0 title: 'Stages'>
	^ aBuilder newTreeTable
		  beResizable;
		  addColumn: (SpStringTableColumn title: 'Path or stage' evaluated: [ :each | each label ]);
		  addColumn: (SpStringTableColumn title: 'Items' evaluated: [ :each | each inspectionCount ]);
		  addColumn: (SpStringTableColumn title: 'Value' evaluated: [ :each | each inspectionValue ]);
		  roots: paths;
		  children: [ :each | each inspectionChildren ];
		  expandRoots;
		  yourself
]

{ #category : '*JSONata-Inspector' }
JSONataTrace >> inspectionTextOf: anObject [
	"Answer the value as JSON. No value and an infinite number have no JSON text."

	| evaluation |
	anObject == JSONata undefined ifTrue: [ ^ 'undefined' ].
	evaluation := JSONataEvaluation new
		              limits: JSONataLimits new;
		              yourself.
	^ [ JSONataStringWriter textOf: anObject indent: 0 in: evaluation ]
		  on: JSONataError
		  do: [ anObject printString ]
]
