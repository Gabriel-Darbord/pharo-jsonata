Extension { #name : 'SmallDictionary' }

{ #category : '*JSONata' }
SmallDictionary >> jsonataAccept: aVisitor [

	^ aVisitor visitObject: self
]

{ #category : '*JSONata' }
SmallDictionary >> jsonataTypeSymbol [

	^ $o
]
