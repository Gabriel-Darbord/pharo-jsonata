"
I load JSONata, which depends on no other project:

- `Core`: the library.
- `Inspector`: the library, and the panes that show an expression and its stages in an inspector.
- `Examples`: the library, and the examples.
- `default`: all of these.
- `Tests`: all of this, and the tests.

The tests read files of the repository. The other groups need the packages only.
"
Class {
	#name : 'BaselineOfJSONata',
	#superclass : 'BaselineOf',
	#category : 'BaselineOfJSONata',
	#package : 'BaselineOfJSONata'
}

{ #category : 'baselines' }
BaselineOfJSONata >> baseline: spec [

	<baseline>
	spec for: #common do: [
			spec
				package: 'JSONata';
				package: 'JSONata-Inspector' with: [ spec requires: #( 'JSONata' ) ];
				package: 'JSONata-Examples' with: [ spec requires: #( 'JSONata' ) ];
				package: 'JSONata-Tests' with: [ spec requires: #( 'JSONata' 'JSONata-Inspector' 'JSONata-Examples' ) ].
			spec
				group: 'Core' with: #( 'JSONata' );
				group: 'Inspector' with: #( 'Core' 'JSONata-Inspector' );
				group: 'Examples' with: #( 'Core' 'JSONata-Examples' );
				group: 'default' with: #( 'Inspector' 'Examples' );
				group: 'Tests' with: #( 'default' 'JSONata-Tests' ) ]
]
