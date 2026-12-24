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
	"Answer the names of the cases that say the same as a case before them, whatever their files are called."

	| seen |
	seen := Set new.
	^ (cases reject: [ :case |
			   | text isNew |
			   text := case text.
			   isNew := (seen includes: text) not.
			   seen add: text.
			   isNew ]) collect: [ :case | case name ] as: Array
]

{ #category : 'accessing' }
JSONataSuite >> files [

	^ self groupDirectories flatCollect: [ :group | self filesOfGroup: group ]
]

{ #category : 'running' }
JSONataSuite >> filesDifferentFrom: aDictionary [
	"The dictionary has the hash that each file should have. Answer the paths of the files that changed, that miss, and that are too many."

	| hashes |
	hashes := self hashes.
	^ (hashes keys asSet
		   addAll: aDictionary keys;
		   yourself) asArray sorted select: [ :path | (hashes at: path ifAbsent: [ '' ]) ~= (aDictionary at: path ifAbsent: [ '' ]) ]
]

{ #category : 'accessing' }
JSONataSuite >> filesOfGroup: aDirectory [

	^ (self childrenOf: aDirectory) select: [ :file | file basename endsWith: '.json' ]
]

{ #category : 'accessing' }
JSONataSuite >> groupDirectories [

	^ (self childrenOf: directory / 'groups') select: [ :each | each isDirectory ]
]

{ #category : 'accessing' }
JSONataSuite >> hashes [
	"Answer the SHA-256 of each of my files, by its path in my directory."

	| result |
	result := Dictionary new.
	directory allFiles do: [ :file |
			result
				at: ('/' join: (file path relativeTo: directory path) segments)
				put: (SHA256 hashMessage: (file binaryReadStreamDo: [ :stream | stream upToEnd ])) hex ].
	^ result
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
JSONataSuite >> storedHashes [
	"Answer what `hashes` should answer. The file beside my directory has the format of the program `shasum`."

	| result |
	result := Dictionary new.
	directory parent / 'test-suite.sha256' readStreamDo: [ :stream |
		stream upToEnd linesDo: [ :line | result at: (line allButFirst: 66) put: (line first: 64) ] ].
	^ result
]

{ #category : 'accessing' }
JSONataSuite >> textOf: aFileName inGroup: aGroupName [

	| file |
	file := directory / 'groups' / aGroupName / aFileName.
	file exists ifFalse: [ ^ self refuse: 'There is no file ' , file fullName ].
	^ file contents
]
