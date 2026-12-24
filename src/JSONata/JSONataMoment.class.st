"
I am a point in time, given by the milliseconds since the beginning of 1970, in UTC. I answer the components that a date picture can name.

	(JSONataMoment at: 1521801216617) component: $Y ""2018"".
	(JSONataMoment at: 1521801216617) component: $W ""12, the week of the year"".

I use the Gregorian calendar for every year. A time that is more than 100,000,000 days away from 1970 has no component: each one is NaN, as in JavaScript.
"
Class {
	#name : 'JSONataMoment',
	#superclass : 'Object',
	#instVars : [
		'milliseconds',
		'dayNumber',
		'year',
		'month',
		'day'
	],
	#classVars : [
		'IsoPattern'
	],
	#category : 'JSONata-Dates',
	#package : 'JSONata',
	#tag : 'Dates'
}

{ #category : 'instance creation' }
JSONataMoment class >> at: aNumber [
	"The number counts the milliseconds since the beginning of 1970."

	^ self new setMilliseconds: aNumber
]

{ #category : 'private - reading' }
JSONataMoment class >> dayFrom: groups [
	"The 31st of a shorter month is a day of the next one."

	| month day |
	month := (groups second ifNil: [ '01' ]) asInteger.
	day := (groups third ifNil: [ '01' ]) asInteger.
	^ ((month between: 1 and: 12) and: [ day between: 1 and: 31 ]) ifTrue: [
		  self daysToYear: groups first asInteger month: month - 1 day: day ]
]

{ #category : 'calendar' }
JSONataMoment class >> daysToFirstWeekOfYear: aYear month: aMonth [
	"Answer the day on which the first week begins. It is the week from Monday to Sunday that holds the first Thursday."

	| days weekday |
	days := self daysToYear: (self fullYear: aYear) month: aMonth day: 1.
	weekday := self weekdayOf: days.
	^ weekday > 4
		  ifTrue: [ days + 8 - weekday ]
		  ifFalse: [ days - weekday + 1 ]
]

{ #category : 'calendar' }
JSONataMoment class >> daysToYear: aYear month: aMonth day: aDay [
	"Answer how many days after 1 January 1970 this is. The month counts from 0. A year begins in March here, so that the day that some years add comes last."

	| shifted year month |
	shifted := aYear * 12 + aMonth - 2.
	year := shifted // 12.
	month := shifted \\ 12.
	^ 365 * year + (year // 4) - (year // 100) + (year // 400) + (153 * month + 2 // 5) + aDay - 1 - 719468
]

{ #category : 'calendar' }
JSONataMoment class >> fullYear: anInteger [
	"JavaScript takes a year from 0 to 99 for one of the 20th century."

	^ (anInteger between: 0 and: 99)
		  ifTrue: [ 1900 + anInteger ]
		  ifFalse: [ anInteger ]
]

{ #category : 'class initialization' }
JSONataMoment class >> initialize [

	<script>
	IsoPattern := JSONataRegex
		              pattern:
		              '^(\d{4})(?:-([01]\d))?(?:-([0-3]\d))?(?:T([0-2]\d):([0-5]\d):([0-5]\d))?(?:\.(\d+))?([+-][0-2]\d:?[0-5]\d|Z)?$'
		              flags: ''
]

{ #category : 'reading' }
JSONataMoment class >> millisecondsFrom: aString [
	"Read a time in the format of ISO 8601. Answer nil if the text has another format, and NaN if there is no such time."

	| groups time offset milliseconds day |
	groups := IsoPattern matchIn: aString from: 0.
	groups ifNil: [ ^ nil ].
	groups := groups groups collect: [ :group | group == JSONataUndefined soleInstance ifFalse: [ group ] ].
	time := groups fourth.
	offset := groups eighth.
	(time isNil and: [ groups seventh isNotNil or: [ (offset ifNil: [ 'Z' ]) ~= 'Z' ] ]) ifTrue: [ ^ Float nan ].
	(groups second isNil and: [ groups third isNotNil ]) ifTrue: [ ^ Float nan ].
	day := self dayFrom: groups.
	milliseconds := self timeFrom: groups.
	(day isNil or: [ milliseconds isNil ]) ifTrue: [ ^ Float nan ].
	milliseconds := day * self millisecondsPerDay + milliseconds.
	(offset isNil or: [ offset = 'Z' ]) ifTrue: [ ^ milliseconds ].
	offset := self offsetFrom: offset.
	^ offset ifNil: [ Float nan ] ifNotNil: [ milliseconds - offset ]
]

{ #category : 'accessing' }
JSONataMoment class >> millisecondsPerDay [

	^ 86400000
]

{ #category : 'private - reading' }
JSONataMoment class >> offsetFrom: aString [

	| hours minutes offset |
	hours := (aString copyFrom: 2 to: 3) asInteger.
	minutes := (aString last: 2) asInteger.
	hours > 23 ifTrue: [ ^ nil ].
	offset := hours * 60 + minutes * 60000.
	^ aString first == $-
		  ifTrue: [ offset negated ]
		  ifFalse: [ offset ]
]

{ #category : 'private - reading' }
JSONataMoment class >> timeFrom: groups [
	"Midnight can also be the 24th hour."

	| hour minute second milliseconds |
	groups fourth ifNil: [ ^ 0 ].
	hour := groups fourth asInteger.
	minute := groups fifth asInteger.
	second := groups sixth asInteger.
	milliseconds := (((groups seventh ifNil: [ '' ]) padRightTo: 3 with: $0) first: 3) asInteger.
	(hour > 24 or: [ hour = 24 and: [ minute + second + milliseconds > 0 ] ]) ifTrue: [ ^ nil ].
	^ hour * 60 + minute * 60 + second * 1000 + milliseconds
]

{ #category : 'calendar' }
JSONataMoment class >> weekdayOf: anInteger [
	"1 is Monday, and 7 is Sunday. 1 January 1970 was a Thursday."

	^ anInteger + 3 \\ 7 + 1
]

{ #category : 'instance creation' }
JSONataMoment class >> year: aYear month: aMonth day: aDay [
	"The month counts from 0. Any whole number is fine for the month and the day: day 0 is the last one of the month before."

	^ self at: (self daysToYear: aYear month: aMonth day: aDay) * self millisecondsPerDay
]

{ #category : 'accessing' }
JSONataMoment >> component: aCharacter [
	"Answer the value that a date picture shows for this letter, as a number."

	self isValid ifFalse: [ ^ Float nan ].
	^ aCharacter
		  caseOf: {
				  ([ $Y ] -> [ year ]).
				  ([ $M ] -> [ month ]).
				  ([ $D ] -> [ day ]).
				  ([ $d ] -> [ self dayOfYear ]).
				  ([ $F ] -> [ self class weekdayOf: dayNumber ]).
				  ([ $W ] -> [ self weekOfYear ]).
				  ([ $w ] -> [ self weekOfMonth ]).
				  ([ $X ] -> [ self yearOfWeek ]).
				  ([ $x ] -> [ self monthOfWeek ]).
				  ([ $H ] -> [ self hour ]).
				  ([ $h ] -> [ self hour - 1 \\ 12 + 1 ]).
				  ([ $m ] -> [ self timeOfDay // 60000 \\ 60 ]).
				  ([ $s ] -> [ self timeOfDay // 1000 \\ 60 ]).
				  ([ $f ] -> [ self timeOfDay \\ 1000 ]) }
		  otherwise: [
				  (JSONataError code: 'D3132')
					  value: aCharacter asString;
					  signal ]
]

{ #category : 'private' }
JSONataMoment >> dateNumber [
	"My day as JavaScript finds it from the year, the month and the day."

	^ self class daysToYear: (self class fullYear: year) month: month - 1 day: day
]

{ #category : 'private' }
JSONataMoment >> dayOfYear [

	^ self dateNumber - (self class daysToYear: (self class fullYear: year) month: 0 day: 1) + 1
]

{ #category : 'private' }
JSONataMoment >> firstWeekOfMonth: anInteger [
	"The argument tells how many months after mine."

	| index |
	index := year * 12 + month - 1 + anInteger.
	^ self class daysToFirstWeekOfYear: index // 12 month: index \\ 12
]

{ #category : 'private' }
JSONataMoment >> hour [

	^ self timeOfDay // 3600000
]

{ #category : 'testing' }
JSONataMoment >> isAfternoon [

	^ self isValid and: [ self hour >= 12 ]
]

{ #category : 'testing' }
JSONataMoment >> isValid [

	^ milliseconds isNotNil
]

{ #category : 'private' }
JSONataMoment >> monthOfWeek [

	dayNumber < (self firstWeekOfMonth: 0) ifTrue: [ ^ month - 2 \\ 12 + 1 ].
	^ dayNumber >= (self firstWeekOfMonth: 1)
		  ifTrue: [ month \\ 12 + 1 ]
		  ifFalse: [ month ]
]

{ #category : 'initialization' }
JSONataMoment >> setDate [
	"Count in periods of 400 years that begin in March."

	| days era dayOfEra yearOfEra dayOfYear shifted |
	days := dayNumber + 719468.
	era := days // 146097.
	dayOfEra := days \\ 146097.
	yearOfEra := dayOfEra - (dayOfEra // 1460) + (dayOfEra // 36524) - (dayOfEra // 146096) // 365.
	dayOfYear := dayOfEra - (365 * yearOfEra + (yearOfEra // 4) - (yearOfEra // 100)).
	shifted := 5 * dayOfYear + 2 // 153.
	day := dayOfYear - (153 * shifted + 2 // 5) + 1.
	month := shifted + 2 \\ 12 + 1.
	year := era * 400 + yearOfEra.
	month <= 2 ifTrue: [ year := year + 1 ]
]

{ #category : 'initialization' }
JSONataMoment >> setMilliseconds: aNumber [
	"JavaScript refuses a time that is further away than this."

	((JSONataNumbers isFinite: aNumber) and: [ aNumber abs <= 8640000000000000 ]) ifFalse: [ ^ self ].
	milliseconds := aNumber truncated.
	dayNumber := milliseconds // self class millisecondsPerDay.
	self setDate
]

{ #category : 'private' }
JSONataMoment >> timeOfDay [

	^ milliseconds \\ self class millisecondsPerDay
]

{ #category : 'private' }
JSONataMoment >> weekFrom: start to: next after: previous [
	"The first days can belong to the last week of the period before, and the last days to the first week of the next one."

	| today |
	today := self dateNumber.
	today >= next ifTrue: [ ^ 1 ].
	^ today - (today < start
		   ifTrue: [ previous ]
		   ifFalse: [ start ]) // 7 + 1
]

{ #category : 'private' }
JSONataMoment >> weekOfMonth [

	^ self weekFrom: (self firstWeekOfMonth: 0) to: (self firstWeekOfMonth: 1) after: (self firstWeekOfMonth: -1)
]

{ #category : 'private' }
JSONataMoment >> weekOfYear [

	^ self
		  weekFrom: (self class daysToFirstWeekOfYear: year month: 0)
		  to: (self class daysToFirstWeekOfYear: year + 1 month: 0)
		  after: (self class daysToFirstWeekOfYear: year - 1 month: 0)
]

{ #category : 'private' }
JSONataMoment >> yearOfWeek [

	dayNumber < (self class daysToFirstWeekOfYear: year month: 0) ifTrue: [ ^ year - 1 ].
	^ dayNumber >= (self class daysToFirstWeekOfYear: year + 1 month: 0)
		  ifTrue: [ year + 1 ]
		  ifFalse: [ year ]
]
