Extension { #name : 'UndefinedObject' }

{ #category : '*JSONata' }
UndefinedObject >> jsonataAccept: aVisitor [

	^ aVisitor visitNull
]

{ #category : '*JSONata' }
UndefinedObject >> jsonataTypeSymbol [

	^ $l
]
