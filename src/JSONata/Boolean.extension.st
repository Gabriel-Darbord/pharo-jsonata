Extension { #name : 'Boolean' }

{ #category : '*JSONata' }
Boolean >> jsonataAccept: aVisitor [

	^ aVisitor visitBoolean: self
]

{ #category : '*JSONata' }
Boolean >> jsonataTypeSymbol [

	^ $b
]
