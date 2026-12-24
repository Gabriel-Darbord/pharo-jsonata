Extension { #name : 'Object' }

{ #category : '*JSONata' }
Object >> isJSONataSequence [

	^ false
]

{ #category : '*JSONata' }
Object >> isJSONataTupleStream [
	"Answer whether my items hold variables besides their value."

	^ false
]

{ #category : '*JSONata' }
Object >> isJSONataValue [
	"Answer whether an evaluation made me. The arrays and the objects of the input belong to the program."

	^ false
]

{ #category : '*JSONata' }
Object >> jsonataAccept: aVisitor [
	"Tell a visitor which kind of JSON value I am. An object that is none is an error."

	^ self jsonataTypeSymbol
]

{ #category : '*JSONata' }
Object >> jsonataAddTo: aSequence [
	"Add me to what a step of a path answers. An array gives its items."

	aSequence add: self
]

{ #category : '*JSONata' }
Object >> jsonataCollapsed [
	"Answer what I am once the expression that answered me ends. Only a JSONataSequence becomes something else."

	^ self
]

{ #category : '*JSONata' }
Object >> jsonataCollapsedKeepingArray [
	"Answer what an expression that `[]` follows answers when it evaluates to me: a sequence of one value stays an array."

	^ self
]

{ #category : '*JSONata' }
Object >> jsonataSingletonArray [
	"Answer me as what a path with `[]` selected."

	^ self
]

{ #category : '*JSONata' }
Object >> jsonataTypeSymbol [
	"Answer the character that names my type in a function signature: $s, $n, $b, $l for null, $a, $o, $f, or $m for no value. An object that is no JSON value is an error."

	^ (JSONataError code: 'P2001')
		  value: self class name;
		  signal
]
