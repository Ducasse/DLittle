"
I describe how to load DLittle, a little language to describe data: its packages, their dependencies and the groups that can be loaded. DLittle depends on no other project.

| Group | Contents |
| --- | --- |
| `Core` | the parser and the tree |
| `Schema` | `Core`, schemas, validation and the importer superclass |
| `Generator` | `Schema` and the generator of domain classes |
| `Tests` | all the tests, and the packages they need |

## Design Rationale

- The parser is in its own package, so that a project that only reads DLittle documents does not load schemas.
- `DLittle-Generator` is separate from `DLittle-Schema` because the generated classes and importers need only the latter: the generator is a development tool.
- `DLittle-Generator-Tests` requires `DLittle-Schema-Tests` because its test class inherits from `DLSchemaTestCase`.
- I do not define the group `default`, so loading me without naming a group loads everything, tests included.

## Usage

Metacello creates me and reads `baseline:` when a client loads DLittle, or a project that depends on it:

```
Metacello new
	baseline: 'DLittle';
	repository: 'github://Ducasse/DLittle:master/src';
	load: 'Schema'
```
"
Class {
	#name : 'BaselineOfDLittle',
	#superclass : 'BaselineOf',
	#category : 'BaselineOfDLittle',
	#package : 'BaselineOfDLittle'
}

{ #category : 'baselines' }
BaselineOfDLittle >> baseline: spec [

	<baseline>
	spec for: #common do: [
			spec package: 'DLittle'.
			spec package: 'DLittle-Tests' with: [ spec requires: #( 'DLittle' ) ].
			spec package: 'DLittle-Schema' with: [ spec requires: #( 'DLittle' ) ].
			spec package: 'DLittle-Schema-Tests' with: [ spec requires: #( 'DLittle-Schema' ) ].
			spec package: 'DLittle-Generator' with: [ spec requires: #( 'DLittle-Schema' ) ].
			spec package: 'DLittle-Generator-Tests' with: [ spec requires: #( 'DLittle-Generator' 'DLittle-Schema-Tests' ) ].
			spec package: 'DLittle-UI' with: [ spec requires: #( 'DLittle-Schema' ) ].
			spec package: 'DLittle-UI-Tests' with: [ spec requires: #( 'DLittle-UI' ) ].
			spec package: 'DLittle-Books' with: [ spec requires: #( 'DLittle-Schema' ) ].
			spec package: 'DLittle-Books-Tests' with: [ spec requires: #( 'DLittle-Books' ) ].

			spec
				group: 'Core' with: #( 'DLittle' );
				group: 'Schema' with: #( 'DLittle-Schema' );
				group: 'Generator' with: #( 'DLittle-Generator' );
				group: 'UI' with: #( 'DLittle-UI' );
				group: 'Books' with: #( 'DLittle-Books' );
				group: 'Tests' with: #( 'DLittle-Tests' 'DLittle-Schema-Tests' 'DLittle-Generator-Tests' 'DLittle-UI-Tests' 'DLittle-Books-Tests' ) ]
]
