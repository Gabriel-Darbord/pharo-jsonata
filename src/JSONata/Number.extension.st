Extension { #name : 'Number' }

{ #category : '*JSONata' }
Number >> jsonataAccept: aVisitor [

	^ aVisitor visitNumber: self
]

{ #category : '*JSONata' }
Number >> jsonataTypeSymbol [

	^ $n
]
