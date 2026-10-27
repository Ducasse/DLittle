"
I hold the library schema and document shared by the DLittle-Schema tests, and helpers answering the rule numbers of the issues found.
"
Class {
	#name : 'DLSchemaTestCase',
	#superclass : 'TestCase',
	#category : 'DLittle-Schema-Tests',
	#package : 'DLittle-Schema-Tests'
}

{ #category : 'testing' }
DLSchemaTestCase class >> isAbstract [

	^ self == DLSchemaTestCase
]

{ #category : 'fixtures' }
DLSchemaTestCase >> libraryDocumentSource [

	^ DLSchema libraryDocumentSource
]

{ #category : 'fixtures' }
DLSchemaTestCase >> librarySchemaSource [

	^ DLSchema librarySchemaSource
]

{ #category : 'helpers' }
DLSchemaTestCase >> rulesOf: anIssueCollection [

	^ (anIssueCollection collect: [ :each | each rule ]) asSet
]

{ #category : 'helpers' }
DLSchemaTestCase >> rulesOfSchema: aString [

	^ self rulesOf: (DLSchema problemsIn: aString)
]
