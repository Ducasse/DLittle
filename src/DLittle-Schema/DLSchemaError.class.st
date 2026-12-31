"
I am signaled when a schema with problems is built with DLSchema class>>fromString: or fromNode:.

For example, `DLSchema fromString:` signals me when the library schema contains `Bok` instead of `Book`. My message lists all the issues:

```
Invalid schema: Rule 18: contains 'Bok' in entity 'Serie' refers to no Entity; Rule 18: contains 'Bok' in entity 'Standalone' refers to no Entity
```

## Examples

```
DLSchemaError exampleTypo
```
"
Class {
	#name : 'DLSchemaError',
	#superclass : 'Error',
	#instVars : [
		'issues'
	],
	#category : 'DLittle-Schema',
	#package : 'DLittle-Schema'
}

{ #category : 'examples' }
DLSchemaError class >> exampleTypo [
	"Inspect the message of the error."

	<example>
	self instanceTypo messageText inspect
]

{ #category : 'instances' }
DLSchemaError class >> instanceTypo [
	"The error signaled for the library schema when Serie contains Bok."

	<sampleInstance>
	^ self new
		  issues: (DLSchema problemsIn: DLSchema librarySchemaSourceWithTypo);
		  yourself
]

{ #category : 'accessing' }
DLSchemaError >> issues [

	^ issues
]

{ #category : 'accessing' }
DLSchemaError >> issues: aCollection [

	issues := aCollection
]

{ #category : 'accessing' }
DLSchemaError >> messageText [

	^ 'Invalid schema: ' , ('; ' join: (issues collect: [ :each | each printString ]))
]
