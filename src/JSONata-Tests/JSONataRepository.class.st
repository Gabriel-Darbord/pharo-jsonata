"
I find the files of the repository that are not code, such as the test suite of the reference.

```smalltalk
JSONataRepository directory / 'conformance'
```
"
Class {
	#name : 'JSONataRepository',
	#superclass : 'Object',
	#category : 'JSONata-Tests-Support',
	#package : 'JSONata-Tests',
	#tag : 'Support'
}

{ #category : 'accessing' }
JSONataRepository class >> directory [
	"Loading keeps only the packages, so I look for the directory they come from: the clone when Iceberg has one, else the directory that Metacello loaded."

	| registration description |
	(IceRepository registeredRepositoryIncludingPackage: self package) ifNotNil: [ :repository |
		repository location ifNotNil: [ :directory | ^ directory asFileReference ] ].
	registration := MetacelloProjectRegistration
		                registrationForClassNamed: 'BaselineOfJSONata'
		                ifAbsent: [ ^ self error: 'JSONata was not loaded with its baseline: where is its repository?' ].
	description := registration repositoryDescriptions first.
	(#( 'tonel' 'filetree' ) includes: (description copyUpTo: $:)) ifFalse: [ ^ self error: 'No directory in ' , description ].
	^ ((description copyAfter: $:) withoutPrefix: '//') asFileReference parent
]
