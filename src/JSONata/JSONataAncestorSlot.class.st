"
I link a parent operator, `%`, to the step whose input it stands for. The resolver looks for that step: `level` says how many steps are still to be crossed. When it is found, the step binds its input to `label`, and the parent operator reads it.
"
Class {
	#name : 'JSONataAncestorSlot',
	#superclass : 'Object',
	#instVars : [
		'label',
		'level'
	],
	#category : 'JSONata-Parsing',
	#package : 'JSONata',
	#tag : 'Parsing'
}

{ #category : 'resolving' }
JSONataAncestorSlot >> goDown [

	level := level + 1
]

{ #category : 'resolving' }
JSONataAncestorSlot >> goUp [

	level := level - 1
]

{ #category : 'initialization' }
JSONataAncestorSlot >> initialize [

	super initialize.
	level := 1
]

{ #category : 'testing' }
JSONataAncestorSlot >> isNextLevel [
	"Answer whether the step before is the one I look for."

	^ level = 1
]

{ #category : 'testing' }
JSONataAncestorSlot >> isWaiting [
	"Answer whether no step has answered me yet."

	^ level > 0
]

{ #category : 'accessing' }
JSONataAncestorSlot >> label [
	"Answer the name under which the step I was given to binds its input."

	^ label
]

{ #category : 'accessing' }
JSONataAncestorSlot >> label: aSymbol [

	label := aSymbol
]
