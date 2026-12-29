Class {
	#name : 'BkCollectionTest',
	#superclass : 'TestCase',
	#category : 'DLittle-Books-Tests',
	#package : 'DLittle-Books-Tests'
}

{ #category : 'tests' }
BkCollectionTest >> testExportIsReadBack [

	| text |
	text := BkCollection instanceTemeraire asDLittle.
	self assert: (BkCollection fromString: text) asDLittle equals: text
]

{ #category : 'tests' }
BkCollectionTest >> testImport [

	| serie book |
	serie := BkCollection instanceTemeraire authors first series first.
	self assert: serie serie equals: 'Temeraire'.
	self assert: serie books size equals: 2.
	book := serie books last.
	self assert: book number equals: 2.
	self assert: book price equals: 2.5.
	self deny: book read
]

{ #category : 'tests - errors' }
BkCollectionTest >> testInvalidDocumentRaisesError [

	self should: [ BkCollection fromString: '(collection : SF (author : King))' ] raise: DLDocumentError
]

{ #category : 'tests' }
BkCollectionTest >> testSchemaIsValid [

	self assertEmpty: (DLSchema problemsIn: BkCollection schemaSource)
]

{ #category : 'tests' }
BkCollectionTest >> testSpellingsOfAStyleGiveTheSameOne [
	"The document says fantaisy, which the schema declares as an alias."

	self assert: BkCollection instanceTemeraire authors first series first books first style equals: 'fantaisie'
]
