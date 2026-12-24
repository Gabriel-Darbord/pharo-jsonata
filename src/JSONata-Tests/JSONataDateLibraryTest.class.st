"
I check the functions on dates and times. They all see one time during an evaluation, that a test can choose.
"
Class {
	#name : 'JSONataDateLibraryTest',
	#superclass : 'JSONataTestCase',
	#category : 'JSONata-Tests-Unit',
	#package : 'JSONata-Tests',
	#tag : 'Unit'
}

{ #category : 'tests' }
JSONataDateLibraryTest >> testCurrentTime [

	| before now |
	before := (DateAndTime now - DateAndTime unixEpoch) asMilliSeconds.
	now := JSONata evaluate: '$millis()' on: nil.
	self assert: (now between: before and: before + 60000)
]

{ #category : 'tests' }
JSONataDateLibraryTest >> testFixedTime [

	| expression |
	expression := JSONata compile: '[$now(), $now("[Y]"), $millis(), $toMillis("10:30", "[H]:[m]")]'.
	expression timestamp: (DateAndTime
			 year: 2024
			 month: 2
			 day: 29
			 hour: 12
			 minute: 0
			 second: 0
			 offset: 1 hour).
	self assert: (expression evaluate: nil) equals: #( '2024-02-29T11:00:00.000Z' '2024' 1709204400000 1709202600000 )
]

{ #category : 'tests' }
JSONataDateLibraryTest >> testFromMillis [

	self assertAll:
		#( '$fromMillis(1510067557121)' '"2017-11-07T15:12:37.121Z"' '$fromMillis(1510067557121, "[M01]/[D01]/[Y0001] [h#1]:[m01][P]")'
		   '"11/07/2017 3:12pm"' '$fromMillis(1510067557121, "[FNn], [D1o] [MNn] [Y]")'
		   '"Tuesday, 7th November 2017"' '$fromMillis(1510067557121, "[X]-W[W01]-[F1]")'
		   '"2017-W45-2"' '$fromMillis(1510067557121, "[H01]:[m01] [z]", "-0500")'
		   '"10:12 GMT-05:00"' '$fromMillis(0, "[q]")' 'D3132 12' '$fromMillis(0, "[Y")' 'D3135 12' )
]

{ #category : 'tests' }
JSONataDateLibraryTest >> testOneTimeInOneEvaluation [

	| result |
	result := JSONata evaluate: '($a := $millis(); $sum([1..20000]); [$millis() - $a, $toMillis($now()) - $a])' on: nil.
	self assert: result equals: #( 0 0 )
]

{ #category : 'tests' }
JSONataDateLibraryTest >> testRoundTrip [

	#( 0 -1 951782400000 1709204400123 -62135596800000 ) do: [ :milliseconds |
		self assert: (JSONata evaluate: '$toMillis($fromMillis($))' on: milliseconds) equals: milliseconds ]
]

{ #category : 'tests' }
JSONataDateLibraryTest >> testTimeZone [
	"A time without a zone is read in UTC, whatever the zone of the computer."

	self assertAll: #( '$toMillis("2017-11-07T10:00:00") = $toMillis("2017-11-07T10:00:00Z")'
		   'true' '$toMillis("2017-11-07 10:00", "[Y]-[M]-[D] [H]:[m]")' '1510048800000' )
]

{ #category : 'tests' }
JSONataDateLibraryTest >> testToMillis [

	self assertAll:
		#( '$toMillis("2017-11-07T15:12:37.121Z")' '1510067557121' '$toMillis("2017-11-07")' '1510012800000' '$toMillis("7th November 2017", "[D1o] [MNn] [Y]")'
		   '1510012800000' '$toMillis("2017-11-07 10:00 +02:00", "[Y]-[M]-[D] [H]:[m] [Z]")'
		   '1510041600000' '$toMillis("nothing", "[Y]")' 'undefined' '$toMillis("x")' 'D3110 10' )
]
