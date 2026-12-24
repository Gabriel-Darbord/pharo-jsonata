Extension { #name : 'JSONata' }

{ #category : '*JSONata-Inspector' }
JSONata >> inspectionSource: aBuilder [

	<inspectorPresentationOrder: 0 title: 'Expression'>
	^ aBuilder newText
		  text: source;
		  beNotEditable;
		  yourself
]
