"
I am signaled when a document that does not conform to its schema is imported by a `DLImporter`. My `issues` are the `DLSchemaIssue` found by the validator.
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
