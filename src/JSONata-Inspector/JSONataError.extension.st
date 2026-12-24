Extension { #name : 'JSONataError' }

{ #category : '*JSONata-Inspector' }
JSONataError >> inspectionPlace: aBuilder [

	<inspectorPresentationOrder: 0 title: 'Place'>
	^ aBuilder newText
		  text: self description;
		  beNotEditable;
		  yourself
]
