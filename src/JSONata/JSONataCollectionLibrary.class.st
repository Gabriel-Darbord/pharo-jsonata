"
I implement the functions on arrays and objects, and those that take a function, such as `$map`.

	(JSONata evaluate: '$map([1, 2, 3], function($v, $i) { $v * $i })' on: nil) >>> #(0 2 6)

A callback gets the value, then its index or its key, then the whole array or object, as far as it has parameters for them.
"
Class {
	#name : 'JSONataCollectionLibrary',
	#superclass : 'JSONataLibrary',
	#category : 'JSONata-Libraries',
	#package : 'JSONata',
	#tag : 'Libraries'
}

{ #category : 'private' }
JSONataCollectionLibrary >> addKeysOf: anObject to: aDictionary [

	anObject jsonataTypeSymbol == $o ifTrue: [ (JSONataObject keysOf: anObject) do: [ :key | aDictionary at: key put: true ] ].
	anObject jsonataTypeSymbol == $a ifTrue: [
			self evaluation spend: anObject size.
			anObject do: [ :item | self addKeysOf: item to: aDictionary ] ]
]

{ #category : 'arrays' }
JSONataCollectionLibrary >> append: anObject to: anotherObject [

	<jsonata: 'append' signature: '<xx:a>'>
	| first second result |
	anObject == Undefined ifTrue: [ ^ anotherObject ].
	anotherObject == Undefined ifTrue: [ ^ anObject ].
	first := self arrayOf: anObject.
	second := self arrayOf: anotherObject.
	self evaluation checkLength: first size + second size.
	result := JSONataList new: first size + second size.
	result
		addAll: first;
		addAll: second.
	^ result
]

{ #category : 'private' }
JSONataCollectionLibrary >> arrayOf: anObject [

	^ anObject jsonataTypeSymbol == $a
		  ifTrue: [ anObject ]
		  ifFalse: [ { anObject } ]
]

{ #category : 'private' }
JSONataCollectionLibrary >> checkFunction: aFunction [
	"The signature lets the function be missing. The reference then fails with an error of JavaScript."

	aFunction == Undefined ifTrue: [ ^ self error: 'T0410' value: aFunction index: 2 ]
]

{ #category : 'private' }
JSONataCollectionLibrary >> defaultOrderOf: anArray [

	(anArray allSatisfy: [ :item | JSONataNumbers isNumeric: item ]) ifTrue: [ ^ [ :a :b | (JSONataNumbers compare: a with: b) = 1 ] ].
	(anArray allSatisfy: [ :item | item isString ]) ifTrue: [ ^ [ :a :b | (JSONataStrings compare: a with: b) = 1 ] ].
	^ (JSONataError code: 'D3070')
		  index: 1;
		  signal
]

{ #category : 'arrays' }
JSONataCollectionLibrary >> distinct: anObject [
	"Containers are compared one by one, and scalars by their hash."

	<jsonata: 'distinct' signature: '<x:x>'>
	| result scalars containers |
	(anObject jsonataTypeSymbol == $a and: [ anObject size > 1 ]) ifFalse: [ ^ anObject ].
	result := (anObject isJSONataValue and: [ anObject isJSONataSequence ])
		          ifTrue: [ JSONataSequence new ]
		          ifFalse: [ JSONataList new ].
	scalars := Set new.
	containers := OrderedCollection new.
	self evaluation spend: anObject size.
	anObject do: [ :item |
			('ao' includes: item jsonataTypeSymbol)
				ifTrue: [ (self is: item amongst: containers) ifFalse: [ result add: (containers add: item) ] ]
				ifFalse: [ (self is: item new: scalars) ifTrue: [ result add: item ] ] ].
	^ result
]

{ #category : 'higher-order functions' }
JSONataCollectionLibrary >> each: anObject with: aFunction [

	<jsonata: 'each' signature: '<o-f:a>'>
	| result whole |
	result := JSONataSequence new.
	anObject == Undefined ifTrue: [ ^ result ].
	self checkFunction: aFunction.
	whole := self argument: 3 of: aFunction for: anObject.
	self keysOf: anObject do: [ :key :value |
			| answer |
			answer := self
				          apply: aFunction
				          to: value
				          with: key
				          with: whole.
			answer == Undefined ifFalse: [ result add: answer ] ].
	^ result
]

{ #category : 'higher-order functions' }
JSONataCollectionLibrary >> filter: anArray with: aFunction [

	<jsonata: 'filter' signature: '<af>'>
	| result whole |
	anArray == Undefined ifTrue: [ ^ Undefined ].
	result := JSONataSequence new.
	whole := self argument: 3 of: aFunction for: anArray.
	anArray doWithIndex: [ :item :index |
			(JSONataTruth of: (self
					  apply: aFunction
					  to: item
					  with: index - 1
					  with: whole)) ifTrue: [ result add: item ] ].
	^ result
]

{ #category : 'private' }
JSONataCollectionLibrary >> is: anObject amongst: aCollection [

	| evaluation |
	evaluation := self evaluation.
	evaluation spend: aCollection size.
	^ aCollection anySatisfy: [ :each | JSONataEquality is: each equalTo: anObject in: evaluation ]
]

{ #category : 'private' }
JSONataCollectionLibrary >> is: aScalar new: aSet [
	"What is not a number is not equal to itself."

	| key |
	aScalar isNumber
		ifFalse: [ key := aScalar ]
		ifTrue: [
				(JSONataNumbers isNaN: aScalar) ifTrue: [ ^ true ].
				key := JSONataNumbers normalize: aScalar ].
	(aSet includes: key) ifTrue: [ ^ false ].
	aSet add: key.
	^ true
]

{ #category : 'objects' }
JSONataCollectionLibrary >> keys: anObject [

	<jsonata: 'keys' signature: '<x-:a<s>>'>
	| names |
	names := JSONataObject new.
	self addKeysOf: anObject to: names.
	^ JSONataSequence withAll: (JSONataObject keysOf: names)
]

{ #category : 'private' }
JSONataCollectionLibrary >> keysOf: aDictionary do: aBlock [

	(JSONataObject keysOf: aDictionary) do: [ :key | aBlock value: key value: (aDictionary at: key) ]
]

{ #category : 'objects' }
JSONataCollectionLibrary >> lookupIn: anObject key: aString [

	<jsonata: 'lookup' signature: '<x-s:x>'>
	^ JSONataNameNode value: aString of: anObject
]

{ #category : 'higher-order functions' }
JSONataCollectionLibrary >> map: anArray with: aFunction [

	<jsonata: 'map' signature: '<af>'>
	| result whole |
	anArray == Undefined ifTrue: [ ^ Undefined ].
	result := JSONataSequence new.
	whole := self argument: 3 of: aFunction for: anArray.
	anArray doWithIndex: [ :item :index |
			| value |
			value := self
				         apply: aFunction
				         to: item
				         with: index - 1
				         with: whole.
			value == Undefined ifFalse: [ result add: value ] ].
	^ result
]

{ #category : 'objects' }
JSONataCollectionLibrary >> merge: anArray [

	<jsonata: 'merge' signature: '<a<o>:o>'>
	| result |
	anArray == Undefined ifTrue: [ ^ Undefined ].
	result := JSONataObject new.
	anArray do: [ :object |
			self evaluation spend: object size.
			(JSONataObject keysOf: object) do: [ :key | result at: key put: (object at: key) ] ].
	^ result
]

{ #category : 'higher-order functions' }
JSONataCollectionLibrary >> reduce: anArray with: aFunction from: anObject [

	<jsonata: 'reduce' signature: '<afj?:j>'>
	| result start arity whole |
	anArray == Undefined ifTrue: [ ^ Undefined ].
	arity := aFunction arity.
	arity < 2 ifTrue: [
			^ (JSONataError code: 'D3050')
				  index: 1;
				  signal ].
	result := anObject.
	start := 1.
	(anObject == Undefined and: [ anArray isNotEmpty ]) ifTrue: [
			result := anArray first.
			start := 2 ].
	whole := self argument: 4 of: aFunction for: anArray.
	start to: anArray size do: [ :index |
			result := self apply: aFunction to: ({
					           result.
					           (anArray at: index).
					           (index - 1).
					           whole } first: (arity min: 4)) ].
	^ result
]

{ #category : 'arrays' }
JSONataCollectionLibrary >> reverse: anArray [

	<jsonata: 'reverse' signature: '<a:a>'>
	(anArray == Undefined or: [ anArray size <= 1 ]) ifTrue: [ ^ anArray ].
	self evaluation spend: anArray size.
	^ JSONataList withAll: anArray reversed
]

{ #category : 'arrays' }
JSONataCollectionLibrary >> shuffle: anArray [

	<jsonata: 'shuffle' signature: '<a:a>'>
	(anArray == Undefined or: [ anArray size <= 1 ]) ifTrue: [ ^ anArray ].
	self evaluation spend: anArray size.
	^ JSONataList withAll: (anArray asArray shuffledBy: self evaluation random)
]

{ #category : 'higher-order functions' }
JSONataCollectionLibrary >> sift: anObject with: aFunction [

	<jsonata: 'sift' signature: '<o-f?:o>'>
	| result whole |
	result := JSONataObject new.
	anObject == Undefined ifTrue: [ ^ Undefined ].
	self checkFunction: aFunction.
	whole := self argument: 3 of: aFunction for: anObject.
	self keysOf: anObject do: [ :key :value |
			(JSONataTruth of: (self
					  apply: aFunction
					  to: value
					  with: key
					  with: whole)) ifTrue: [ result at: key put: value ] ].
	^ result ifEmpty: [ Undefined ]
]

{ #category : 'higher-order functions' }
JSONataCollectionLibrary >> single: anArray with: aFunction [

	<jsonata: 'single' signature: '<af?>'>
	| result whole |
	anArray == Undefined ifTrue: [ ^ Undefined ].
	result := nil.
	whole := aFunction == Undefined ifFalse: [ self argument: 3 of: aFunction for: anArray ].
	anArray doWithIndex: [ :item :index |
			(aFunction == Undefined or: [
					 JSONataTruth of: (self
							  apply: aFunction
							  to: item
							  with: index - 1
							  with: whole) ]) ifTrue: [
					result ifNotNil: [
							^ (JSONataError code: 'D3138')
								  index: index - 1;
								  signal ].
					result := { item } ] ].
	result ifNil: [ ^ (JSONataError code: 'D3139') signal ].
	^ result first
]

{ #category : 'arrays' }
JSONataCollectionLibrary >> sort: anArray by: aFunction [
	"The function answers whether its first argument goes after the second. The sort is stable."

	<jsonata: 'sort' signature: '<af?:a>'>
	| evaluation block |
	(anArray == Undefined or: [ anArray size <= 1 ]) ifTrue: [ ^ anArray ].
	evaluation := self evaluation.
	block := aFunction == Undefined
		         ifTrue: [ self defaultOrderOf: anArray ]
		         ifFalse: [
				         [ :a :b |
					         JSONataTruth ofNative: (self apply: aFunction to: {
								          a.
								          b }) ] ].
	^ JSONataList withAll: (JSONataMergeSort sort: anArray by: [ :a :b |
				   evaluation spend: 1.
				   block value: a value: b ])
]

{ #category : 'objects' }
JSONataCollectionLibrary >> spread: anObject [

	<jsonata: 'spread' signature: '<x-:a<o>>'>
	| result |
	anObject jsonataTypeSymbol == $o ifTrue: [
			self evaluation spend: anObject size.
			^ (JSONataObject keysOf: anObject)
				  collect: [ :key |
						  JSONataObject new
							  at: key put: (anObject at: key);
							  yourself ]
				  as: JSONataSequence ].
	anObject jsonataTypeSymbol == $a ifFalse: [ ^ anObject ].
	result := JSONataList new.
	anObject do: [ :item |
			| parts |
			parts := self spread: item.
			parts == Undefined ifFalse: [ result addAll: (self arrayOf: parts) ].
			self evaluation check: result ].
	^ result ifEmpty: [ Undefined ]
]

{ #category : 'arrays' }
JSONataCollectionLibrary >> zip: aCollection [

	<jsonata: 'zip' signature: '<a+>' arity: 0>
	| size |
	size := (aCollection collect: [ :each |
			         each == Undefined
				         ifTrue: [ 0 ]
				         ifFalse: [ each size ] ]) min.
	self evaluation spend: size * aCollection size.
	^ (1 to: size) collect: [ :index | aCollection collect: [ :each | each at: index ] as: JSONataList ] as: JSONataList
]
