"
I am a template string, `«Dear {name}»` or `<<Dear {name}>>`. My parts are strings and associations from the brace of an embedded expression to its node.
"
Class {
	#name : 'JSONataTemplateNode',
	#superclass : 'JSONataNode',
	#instVars : [
		'parts'
	],
	#category : 'JSONata-Nodes',
	#package : 'JSONata',
	#tag : 'Nodes'
}

{ #category : 'accessing' }
JSONataTemplateNode >> parts: anArray [

	parts := anArray
]

{ #category : 'private - evaluating' }
JSONataTemplateNode >> textOfPart: anAssociation on: anObject in: aFrame [
	"An error in the conversion is at the brace."

	| value brace |
	value := anAssociation value evaluate: anObject in: aFrame.
	^ [ self textOf: value in: aFrame ]
		  on: JSONataError
		  do: [ :error |
				  brace := anAssociation key.
				  error
					  source: source;
					  position: brace position;
					  from: brace start to: brace position;
					  token: '{'.
				  error pass ]
]

{ #category : 'accessing' }
JSONataTemplateNode >> typeName [

	^ 'template'
]

{ #category : 'evaluating' }
JSONataTemplateNode >> valueOn: anObject in: aFrame [

	| result |
	result := ''.
	parts do: [ :part |
			result := aFrame evaluation checkString: (JSONataStrings join: result with: (part isString
						            ifTrue: [ part ]
						            ifFalse: [ self textOfPart: part on: anObject in: aFrame ])) ].
	^ result
]
