"
I say how much one evaluation may use. Nil means no limit.

- `steps`: the parts of the expression that are evaluated, counted each time, and the moves of the pattern engine. More is the error P1001.
- `depth`: how deep evaluations nest, and how deep a value that is read or written nests. More is the error D1011, or P1003 for a value.
- `length`: the items of an array and the characters of a string that the evaluation makes. More is the error D2015, or P1002 for a string or for the whole result.
- `milliseconds`: the time. More is the error D1012. It is looked at between steps.

A Pharo block that is registered as a function is not bounded: nothing interrupts it.

```smalltalk
| expression |
expression := JSONata compile: '[1..1000].$'.
expression limits: (JSONataLimits new steps: 100; yourself).
[ expression evaluate: nil ] on: JSONataError do: [ :error | error code ]	""'P1001'""
```
"
Class {
	#name : 'JSONataLimits',
	#superclass : 'Object',
	#instVars : [
		'steps',
		'depth',
		'length',
		'milliseconds'
	],
	#pools : [
		'JSONataConstants'
	],
	#category : 'JSONata-Evaluation',
	#package : 'JSONata',
	#tag : 'Evaluation'
}

{ #category : 'instance creation' }
JSONataLimits class >> strict [
	"Answer limits for an expression that comes from outside the program."

	^ self new
		  steps: 1000000;
		  depth: 1000;
		  length: 100000;
		  milliseconds: 2000;
		  yourself
]

{ #category : 'accessing' }
JSONataLimits >> depth [

	^ depth
]

{ #category : 'accessing' }
JSONataLimits >> depth: anInteger [

	depth := anInteger
]

{ #category : 'initialization' }
JSONataLimits >> initialize [
	"By default, only what would fill the memory of the image is bounded."

	super initialize.
	depth := 10000.
	length := 10000000
]

{ #category : 'accessing' }
JSONataLimits >> length [

	^ length
]

{ #category : 'accessing' }
JSONataLimits >> length: anInteger [

	length := anInteger
]

{ #category : 'accessing' }
JSONataLimits >> milliseconds [

	^ milliseconds
]

{ #category : 'accessing' }
JSONataLimits >> milliseconds: anInteger [

	milliseconds := anInteger
]

{ #category : 'accessing' }
JSONataLimits >> steps [

	^ steps
]

{ #category : 'accessing' }
JSONataLimits >> steps: anInteger [

	steps := anInteger
]
