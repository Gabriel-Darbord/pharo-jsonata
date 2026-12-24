Extension { #name : 'Dictionary' }

{ #category : '*JSONata' }
Dictionary >> jsonataAccept: aVisitor [

	^ aVisitor visitObject: self
]

{ #category : '*JSONata' }
Dictionary >> jsonataTypeSymbol [

	^ $o
]
