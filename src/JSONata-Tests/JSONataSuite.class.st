"
I am the test suite of the reference, from the directory `conformance/test-suite` of the repository. A group is a directory. Each of its JSON files holds one case, or an array of them.

```smalltalk
JSONataSuite new cases size. ""2020""
(JSONataSuite new problemsOf: (JSONataSuite new casesOf: 'joins')) isEmpty. ""true""
```

A problem is an association between a case and a text. I read all the files at once, and I signal a JSONataSuiteError when one of them misses.
"
Class {
	#name : 'JSONataSuite',
	#superclass : 'Object',
	#instVars : [
		'directory',
		'datasets',
		'cases'
	],
	#category : 'JSONata-Tests-Suite',
	#package : 'JSONata-Tests',
	#tag : 'Suite'
}

{ #category : 'instance creation' }
JSONataSuite class >> new [

	^ self on: JSONataRepository directory / 'conformance' / 'test-suite'
]

{ #category : 'instance creation' }
JSONataSuite class >> on: aDirectory [

	^ self basicNew readFrom: aDirectory
]

{ #category : 'accessing' }
JSONataSuite >> cases [

	^ cases
]

{ #category : 'accessing' }
JSONataSuite >> casesOf: aGroupName [

	^ cases select: [ :case | case group = aGroupName ]
]

{ #category : 'private' }
JSONataSuite >> childrenOf: aDirectory [

	aDirectory exists ifFalse: [ ^ self refuse: 'There is no directory ' , aDirectory fullName ].
	^ aDirectory children sorted: #basename ascending
]

{ #category : 'accessing' }
JSONataSuite >> datasetNamed: aString [

	^ datasets at: aString ifAbsent: [ self refuse: 'There is no dataset ' , aString asString ]
]

{ #category : 'accessing' }
JSONataSuite >> datasets [

	^ datasets
]

{ #category : 'running' }
JSONataSuite >> duplicates [
	"Answer the names that several cases have."

	| seen |
	seen := Set new.
	^ cases collect: [ :case | case name ] thenSelect: [ :name |
			  | isKnown |
			  isKnown := seen includes: name.
			  seen add: name.
			  isKnown ]
]

{ #category : 'accessing' }
JSONataSuite >> files [

	^ self groupDirectories flatCollect: [ :group | self filesOfGroup: group ]
]

{ #category : 'accessing' }
JSONataSuite >> filesOfGroup: aDirectory [

	^ (self childrenOf: aDirectory) select: [ :file | file basename endsWith: '.json' ]
]

{ #category : 'accessing' }
JSONataSuite >> groupDirectories [

	^ (self childrenOf: directory / 'groups') select: [ :each | each isDirectory ]
]

{ #category : 'running' }
JSONataSuite >> problemsOf: aCollection [
	"Answer an association between the case and its problem for each case that does not pass."

	^ aCollection collect: [ :case | case -> case problem ] thenSelect: [ :each | each value isNotNil ]
]

{ #category : 'initialization' }
JSONataSuite >> readCases [

	cases := OrderedCollection new.
	self groupDirectories do: [ :group |
			(self filesOfGroup: group) do: [ :file |
					| json |
					json := self readJSON: file.
					(json isDictionary
						 ifTrue: [ { json } ]
						 ifFalse: [ json ]) withIndexDo: [ :each :index |
							cases add: (JSONataSuiteCase
									 suite: self
									 group: group basename
									 file: file basename
									 index: index
									 json: each) ] ] ]
]

{ #category : 'initialization' }
JSONataSuite >> readDatasets [

	datasets := Dictionary new.
	(self childrenOf: directory / 'datasets') do: [ :file |
		datasets at: (file basename withoutSuffix: '.json') put: (self readJSON: file) ]
]

{ #category : 'initialization' }
JSONataSuite >> readFrom: aDirectory [

	directory := aDirectory.
	self readDatasets.
	self readCases
]

{ #category : 'private' }
JSONataSuite >> readJSON: aFile [

	^ [ JSONataTestReader fromString: aFile contents ]
		  on: STONReaderError
		  do: [ :error |
		  self refuse: (String streamContents: [ :stream | stream << aFile fullName << ' is no JSON: ' << error messageText ]) ]
]

{ #category : 'private' }
JSONataSuite >> refuse: aString [

	^ JSONataSuiteError signal: aString
]

{ #category : 'accessing' }
JSONataSuite >> textOf: aFileName inGroup: aGroupName [

	| file |
	file := directory / 'groups' / aGroupName / aFileName.
	file exists ifFalse: [ ^ self refuse: 'There is no file ' , file fullName ].
	^ file contents
]
