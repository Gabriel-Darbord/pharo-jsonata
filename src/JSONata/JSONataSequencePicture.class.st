"
I stand for a picture that JSONata does not know. The error comes when I am used, and not before.
"
Class {
	#name : 'JSONataSequencePicture',
	#superclass : 'JSONataIntegerPicture',
	#instVars : [
		'token'
	],
	#category : 'JSONata-Dates',
	#package : 'JSONata',
	#tag : 'Dates'
}

{ #category : 'reading' }
JSONataSequencePicture >> checkReadable [

	^ (JSONataError code: 'D3130')
		  value: token;
		  signal
]

{ #category : 'formatting' }
JSONataSequencePicture >> format: aNumber [

	^ self checkReadable
]

{ #category : 'reading' }
JSONataSequencePicture >> parse: aString [

	^ self checkReadable
]

{ #category : 'initialization' }
JSONataSequencePicture >> token: aString [

	token := aString
]
