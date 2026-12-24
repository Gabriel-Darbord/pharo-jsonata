"
I sort an array, without changing it. Items that are equal keep their order.

My block takes two items, the first one from further left, and answers whether they must change places. I make the comparisons that the reference makes, in the same order, so a comparison that is not consistent gives the same result there and here.

```smalltalk
JSONataMergeSort sort: #(3 1 2) by: [ :a :b | a > b ]	""#(1 2 3)""
```
"
Class {
	#name : 'JSONataMergeSort',
	#superclass : 'Object',
	#instVars : [
		'block'
	],
	#category : 'JSONata-Values',
	#package : 'JSONata',
	#tag : 'Values'
}

{ #category : 'sorting' }
JSONataMergeSort class >> sort: aCollection by: aBlock [

	^ self new
		  block: aBlock;
		  sort: aCollection asArray
]

{ #category : 'accessing' }
JSONataMergeSort >> block: aBlock [

	block := aBlock
]

{ #category : 'private' }
JSONataMergeSort >> merge: left with: right [

	| result leftIndex rightIndex size |
	size := left size + right size.
	result := Array new: size.
	leftIndex := rightIndex := 1.
	1 to: size do: [ :index |
			| takesRight |
			takesRight := leftIndex > left size or: [
				              rightIndex <= right size and: [ block value: (left at: leftIndex) value: (right at: rightIndex) ] ].
			takesRight
				ifTrue: [
						result at: index put: (right at: rightIndex).
						rightIndex := rightIndex + 1 ]
				ifFalse: [
						result at: index put: (left at: leftIndex).
						leftIndex := leftIndex + 1 ] ].
	^ result
]

{ #category : 'sorting' }
JSONataMergeSort >> sort: anArray [

	| middle |
	anArray size <= 1 ifTrue: [ ^ anArray ].
	middle := anArray size // 2.
	^ self merge: (self sort: (anArray first: middle)) with: (self sort: (anArray allButFirst: middle))
]
