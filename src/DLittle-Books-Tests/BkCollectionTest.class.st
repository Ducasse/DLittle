Class {
	#name : 'BkCollectionTest',
	#superclass : 'TestCase',
	#category : 'DLittle-Books-Tests',
	#package : 'DLittle-Books-Tests'
}

{ #category : 'fixtures' }
BkCollectionTest >> standaloneSource [

	^ '(collection : SF
	(author : Cherryh, C.J.
		(books : individual
			(title : Cyteen (price : 1))
			(title : volte-face (price : 1) (read : false)))))'
]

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

{ #category : 'tests' }
BkCollectionTest >> testImportStandaloneBooks [
	"The books that belong to no series are not in a series: an author holds them apart."

	| cherryh |
	cherryh := (BkCollection fromString: self standaloneSource) authors first.
	self assertEmpty: cherryh series.
	self assert: cherryh standalone name equals: 'individual'.
	self assert: (cherryh standalone books collect: [ :each | each title ] as: Array) equals: #( 'Cyteen' 'volte-face' )
]

{ #category : 'tests - errors' }
BkCollectionTest >> testInvalidDocumentRaisesError [

	self should: [ BkCollection fromString: '(collection : SF (autor : King))' ] raise: DLDocumentError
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

{ #category : 'tests' }
BkCollectionTest >> testStandaloneBooksAreExported [

	| text |
	text := (BkCollection fromString: self standaloneSource) asDLittle.
	self assert: (text includesSubstring: '(books : individual').
	self assert: (BkCollection fromString: text) asDLittle equals: text
]
