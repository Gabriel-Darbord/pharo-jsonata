"
I am a transform, `| pattern | update, deletion |`. My value is a function, a JSONataTransformer, which changes a copy of its argument.
"
Class {
	#name : 'JSONataTransformNode',
	#superclass : 'JSONataNode',
	#instVars : [
		'pattern',
		'update',
		'deletion'
	],
	#category : 'JSONata-Nodes',
	#package : 'JSONata',
	#tag : 'Nodes'
}

{ #category : 'private - transforming' }
JSONataTransformNode >> deleteFrom: anObject in: aFrame [

	| names |
	deletion ifNil: [ ^ self ].
	names := deletion evaluate: anObject in: aFrame.
	names == Undefined ifTrue: [ ^ self ].
	names isString ifTrue: [ names := { names } ].
	(names jsonataTypeSymbol == $a and: [ names allSatisfy: [ :name | name isString ] ]) ifFalse: [
			^ (deletion error: 'T2012')
				  value: names;
				  signal ].
	anObject jsonataTypeSymbol == $o ifTrue: [ names do: [ :name | anObject removeKey: name ifAbsent: [ ] ] ]
]

{ #category : 'initialization' }
JSONataTransformNode >> pattern: aNode update: anotherNode deletion: aThirdNode [

	pattern := aNode.
	update := anotherNode.
	deletion := aThirdNode
]

{ #category : 'transforming' }
JSONataTransformNode >> transform: anObject in: aFrame [
	"Change the copy. Every match is checked before the first change."

	| matches containers |
	matches := pattern evaluate: anObject in: aFrame.
	matches == Undefined ifTrue: [ ^ self ].
	matches jsonataTypeSymbol == $a ifFalse: [ matches := { matches } ].
	containers := JSONataContainersVisitor containersIn: anObject.
	matches do: [ :match |
		(('aof' includes: match jsonataTypeSymbol) and: [ (containers includes: match) not ]) ifTrue: [ ^ (self error: 'D1014') signal ] ].
	matches do: [ :match |
			self update: match in: aFrame.
			self deleteFrom: match in: aFrame ]
]

{ #category : 'accessing' }
JSONataTransformNode >> typeName [

	^ 'transform'
]

{ #category : 'private - transforming' }
JSONataTransformNode >> update: anObject in: aFrame [
	"What is not an object has no property to change."

	| changes |
	changes := update evaluate: anObject in: aFrame.
	changes == Undefined ifTrue: [ ^ self ].
	changes jsonataTypeSymbol == $o ifFalse: [
			^ (update error: 'T2011')
				  value: (changes jsonataTypeSymbol == $f
						   ifTrue: [ Undefined ]
						   ifFalse: [ changes ]);
				  signal ].
	anObject jsonataTypeSymbol == $o ifTrue: [
		(JSONataObject keysOf: changes) do: [ :key | anObject at: key put: (changes at: key) ] ]
]

{ #category : 'evaluating' }
JSONataTransformNode >> valueOn: anObject in: aFrame [

	^ JSONataTransformer node: self frame: aFrame
]
