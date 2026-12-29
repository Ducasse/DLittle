Class {
	#name : 'DLSchemaDocumentModelTest',
	#superclass : 'TestCase',
	#instVars : [
		'document'
	],
	#category : 'DLittle-UI-Tests',
	#package : 'DLittle-UI-Tests'
}

{ #category : 'private' }
DLSchemaDocumentModelTest >> entityNamed: aString [

	^ (document collectionNamed: 'Entity') detect: [ :each | each value = aString ]
]

{ #category : 'running' }
DLSchemaDocumentModelTest >> setUp [

	super setUp.
	document := DLSchemaDocumentModel instanceLibrarySchema
]

{ #category : 'tests' }
DLSchemaDocumentModelTest >> testCheckerIssuesAreReported [
	"The self-description cannot express this rule: DLSchemaChecker reports it."

	((self entityNamed: 'Author') fieldLabeled: 'identity') isOn: false.
	self
		assert: (document issues collect: [ :each | each printString ] as: Array)
		equals: #( 'Rule 17: entity Collaboration refers to Author which has no identity' )
]

{ #category : 'tests' }
DLSchemaDocumentModelTest >> testMetaSchemaDescribesItself [

	document := DLSchemaDocumentModel schemaSource: DLSchema metaSource.
	self assert: document issues isEmpty.
	self assert: (document collectionNamed: 'Entity') size equals: 17
]

{ #category : 'tests' }
DLSchemaDocumentModelTest >> testOccursIsChosen [

	| contains |
	contains := (self entityNamed: 'Library') children first.
	self assert: (contains fieldLabeled: 'occurs') choices asArray equals: #( 'one' 'optional' 'zeroOrMore' 'oneOrMore' ).
	self assert: (contains fieldLabeled: 'sharedBy') choices size equals: 10
]

{ #category : 'tests' }
DLSchemaDocumentModelTest >> testRenamingAnEntityRenamesItsUses [
	"Author is mentioned by contains: in Library and in Collaboration, and by sharedBy: which is a field."

	(self entityNamed: 'Author') value: 'Writer'.
	self assert: document issues isEmpty.
	self assert: (document contents includesSubstring: '(sharedBy : Writer)').
	self deny: (document contents includesSubstring: 'Author')
]

{ #category : 'tests' }
DLSchemaDocumentModelTest >> testSchemaIsReadWithTheMetaSchema [

	self assert: document issues isEmpty.
	self assert: (document collectionNamed: 'Entity') size equals: 10.
	self assert: document collectionNames asArray equals: #( 'Entity' 'Contains' 'Type' 'Alias' )
]
