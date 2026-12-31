"
I am signaled when a document that does not conform to its schema is imported by a `DLImporter`. My `issues` are the `DLSchemaIssue` found by the validator.

For example, an importer signals me for a book of the library with three mistakes, `(title: L'hiver d'helliconia (read: non) (style: sf) (prise: 1))`. My message lists all the issues:

```
Invalid document: Rule 3: 'non' is not a valid answer for read; Rule 3: 'sf' is not a valid genre for style; Rule 10: title has 0 price but expects one
```

## Examples

```
DLDocumentError exampleMistakes
```
"
Class {
	#name : 'DLDocumentError',
	#superclass : 'Error',
	#instVars : [
		'issues'
	],
	#category : 'DLittle-Schema',
	#package : 'DLittle-Schema'
}

{ #category : 'examples' }
DLDocumentError class >> exampleMistakes [
	"Inspect the message of the error, which lists the three problems."

	<example>
	self instanceMistakes messageText inspect
]

{ #category : 'instances' }
DLDocumentError class >> instanceMistakes [
	"The error signaled when a book of the library example with three mistakes is imported."

	<sampleInstance>
	^ self new
		  issues: (DLSchema instanceLibrary validateString: DLSchema libraryDocumentSourceWithMistakes);
		  yourself
]

{ #category : 'accessing' }
DLDocumentError >> issues [

	^ issues
]

{ #category : 'accessing' }
DLDocumentError >> issues: aCollection [

	issues := aCollection
]

{ #category : 'accessing' }
DLDocumentError >> messageText [

	^ 'Invalid document: ' , ('; ' join: (issues collect: [ :each | each printString ]))
]
