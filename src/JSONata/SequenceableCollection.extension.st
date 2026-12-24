Extension { #name : 'SequenceableCollection' }

{ #category : '*JSONata' }
SequenceableCollection >> jsonataAccept: aVisitor [

	^ aVisitor visitArray: self
]

{ #category : '*JSONata' }
SequenceableCollection >> jsonataAddTo: aSequence [

	aSequence addAll: self
]

{ #category : '*JSONata' }
SequenceableCollection >> jsonataTypeSymbol [

	^ $a
]
