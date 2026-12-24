"
I write numbers after a picture of XPath, such as `#,##0.00`. A second picture, after a semicolon, is for negative numbers.

	((JSONataNumberPicture on: '#,##0.00' options: JSONataUndefined soleInstance) format: 1234.5) >>> '1,234.50'

I know the characters that have a meaning in a picture. The options of `$formatNumber` change them. A JSONataSubPicture does the work for one picture.
"
Class {
	#name : 'JSONataNumberPicture',
	#superclass : 'Object',
	#instVars : [
		'characters',
		'positive',
		'negative',
		'texts'
	],
	#category : 'JSONata-Formats',
	#package : 'JSONata',
	#tag : 'Formats'
}

{ #category : 'instance creation' }
JSONataNumberPicture class >> on: aString options: aDictionaryOrUndefined [

	^ self new
		  options: aDictionaryOrUndefined;
		  parse: aString;
		  yourself
]

{ #category : 'accessing' }
JSONataNumberPicture >> at: aName [
	"Answer the character that has this role."

	^ characters at: aName
]

{ #category : 'formatting' }
JSONataNumberPicture >> digitsOf: anInteger [
	"Answer the decimal digits of a positive integer, in the family of the zero digit."

	| zero |
	zero := (self at: 'zero-digit') asInteger.
	^ anInteger printString collect: [ :digit | Character value: digit digitValue + zero ]
]

{ #category : 'formatting' }
JSONataNumberPicture >> format: aNumber [

	(JSONataNumbers isNaN: aNumber) ifTrue: [ ^ self textAt: 'NaN' ].
	^ (aNumber >= 0
		   ifTrue: [ positive ]
		   ifFalse: [ negative ]) format: aNumber
]

{ #category : 'initialization' }
JSONataNumberPicture >> initialize [

	super initialize.
	characters := Dictionary new
		              at: 'decimal-separator' put: $.;
		              at: 'grouping-separator' put: $,;
		              at: 'exponent-separator' put: $e;
		              at: 'zero-digit' put: $0;
		              at: 'digit' put: $#;
		              at: 'pattern-separator' put: $;;
		              yourself.
	texts := Dictionary new
		         at: 'infinity' put: 'Infinity';
		         at: 'NaN' put: 'NaN';
		         at: 'minus-sign' put: '-';
		         at: 'percent' put: '%';
		         at: 'per-mille' put: (String with: (Character value: 16r2030));
		         yourself
]

{ #category : 'testing' }
JSONataNumberPicture >> isActive: aCharacter [

	^ (self isDigit: aCharacter) or: [
			  #( 'decimal-separator' 'exponent-separator' 'grouping-separator' 'digit' 'pattern-separator' ) anySatisfy: [ :name |
				  (self at: name) == aCharacter ] ]
]

{ #category : 'testing' }
JSONataNumberPicture >> isDigit: aCharacter [

	^ aCharacter asInteger - (self at: 'zero-digit') asInteger between: 0 and: 9
]

{ #category : 'testing' }
JSONataNumberPicture >> isDigitOrOptional: aCharacter [

	^ (self isDigit: aCharacter) or: [ aCharacter == (self at: 'digit') ]
]

{ #category : 'private - parsing' }
JSONataNumberPicture >> option: aName put: aString [

	aString isString ifFalse: [ ^ self refuseOption: aName ].
	(texts includesKey: aName) ifTrue: [ ^ texts at: aName put: aString ].
	(characters includesKey: aName) ifFalse: [ ^ self ].
	aString size = 1 ifFalse: [ ^ self refuseOption: aName ].
	characters at: aName put: aString first
]

{ #category : 'initialization' }
JSONataNumberPicture >> options: aDictionaryOrUndefined [
	"A name that I do not know is ignored."

	aDictionaryOrUndefined jsonataTypeSymbol == $o ifFalse: [ ^ self ].
	aDictionaryOrUndefined keysAndValuesDo: [ :name :value | self option: name put: value ]
]

{ #category : 'initialization' }
JSONataNumberPicture >> parse: aString [

	| pictures |
	pictures := aString splitOn: (self at: 'pattern-separator').
	pictures size > 2 ifTrue: [ ^ (JSONataError code: 'D3080') signal ].
	pictures := pictures collect: [ :each | JSONataSubPicture on: each for: self ].
	pictures do: [ :each | each validate ].
	pictures do: [ :each | each analyse ].
	positive := pictures first.
	negative := pictures size = 2
		            ifTrue: [ pictures second ]
		            ifFalse: [ positive withPrefix: (self textAt: 'minus-sign') ]
]

{ #category : 'private - parsing' }
JSONataNumberPicture >> refuseOption: aName [

	^ (JSONataError code: 'P3003')
		  value: aName;
		  index: 3;
		  signal
]

{ #category : 'accessing' }
JSONataNumberPicture >> textAt: aName [
	"Answer the text that has this role. It can have several characters."

	^ texts at: aName
]
