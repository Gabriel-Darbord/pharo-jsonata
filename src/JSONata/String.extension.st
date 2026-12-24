Extension { #name : 'String' }

{ #category : '*JSONata' }
String >> jsonataAccept: aVisitor [

	^ aVisitor visitString: self
]

{ #category : '*JSONata' }
String >> jsonataAddTo: aSequence [

	aSequence add: self
]

{ #category : '*JSONata' }
String >> jsonataTypeSymbol [

	^ $s
]
