"
I am `%`: the object that the value came from. The step that `slot` was given to binds that object under the label of the slot, and I read it.
"
Class {
	#name : 'JSONataParentNode',
	#superclass : 'JSONataNode',
	#instVars : [
		'slot'
	],
	#category : 'JSONata-Nodes',
	#package : 'JSONata',
	#tag : 'Nodes'
}

{ #category : 'testing' }
JSONataParentNode >> isParent [

	^ true
]

{ #category : 'accessing' }
JSONataParentNode >> parentsToPass [
	"The parents in my predicates come from further than mine."

	^ (wantedParents ifNil: [ #(  ) ]) asArray , { slot }
]

{ #category : 'resolving' }
JSONataParentNode >> seekParent: aSlot [
	"The parent of a parent is one level further."

	aSlot goDown
]

{ #category : 'accessing' }
JSONataParentNode >> slot: aSlot [

	slot := aSlot
]

{ #category : 'accessing' }
JSONataParentNode >> typeName [

	^ 'parent'
]

{ #category : 'evaluating' }
JSONataParentNode >> valueOn: anObject in: aFrame [

	^ aFrame lookup: slot label
]
