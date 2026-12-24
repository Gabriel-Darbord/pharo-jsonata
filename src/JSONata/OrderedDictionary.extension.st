Extension { #name : 'OrderedDictionary' }

{ #category : '*JSONata' }
OrderedDictionary >> jsonataAccept: aVisitor [

	^ aVisitor visitObject: self
]

{ #category : '*JSONata' }
OrderedDictionary >> jsonataTypeSymbol [

	^ $o
]
