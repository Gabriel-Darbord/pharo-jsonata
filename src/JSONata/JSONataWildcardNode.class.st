"
I am `*`: the values of all the properties of an object. Arrays among them are opened, whatever their depth.
"
Class {
	#name : 'JSONataWildcardNode',
	#superclass : 'JSONataNode',
	#category : 'JSONata-Nodes',
	#package : 'JSONata',
	#tag : 'Nodes'
}

{ #category : 'private - evaluating' }
JSONataWildcardNode >> open: aCollection into: aSequence level: anInteger in: aFrame [

	anInteger > aFrame evaluation maximumDepth ifTrue: [
			^ (self error: 'P1003')
				  value: aFrame evaluation maximumDepth;
				  signal ].
	aCollection do: [ :item |
			item jsonataTypeSymbol == $a
				ifTrue: [
						self
							open: item
							into: aSequence
							level: anInteger + 1
							in: aFrame ]
				ifFalse: [ aSequence add: item ] ].
	aFrame evaluation check: aSequence
]

{ #category : 'resolving' }
JSONataWildcardNode >> seekParent: aSlot [

	self answerParent: aSlot
]

{ #category : 'accessing' }
JSONataWildcardNode >> typeName [

	^ 'wildcard'
]

{ #category : 'evaluating' }
JSONataWildcardNode >> valueOn: anObject in: aFrame [
	"Once an array was among the values, the answer is a plain array, which stays one with a single item."

	| input symbol result hasArray |
	input := (anObject isJSONataSequence and: [ anObject isWrapper ])
		         ifTrue: [ anObject first ]
		         ifFalse: [ anObject ].
	symbol := input jsonataTypeSymbol.
	result := JSONataSequence new.
	hasArray := false.
	(symbol == $a or: [ symbol == $o ]) ifFalse: [ ^ result ].
	(symbol == $a
		 ifTrue: [ input ]
		 ifFalse: [ (JSONataObject keysOf: input) collect: [ :key | input at: key ] ]) do: [ :value |
			value jsonataTypeSymbol == $a
				ifTrue: [
						hasArray := true.
						self
							open: value
							into: result
							level: 1
							in: aFrame ]
				ifFalse: [ result add: value ] ].
	^ hasArray
		  ifTrue: [ JSONataList withAll: result ]
		  ifFalse: [ result ]
]
