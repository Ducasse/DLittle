Class {
	#name : 'DLDocumentModelTest',
	#superclass : 'TestCase',
	#instVars : [
		'document'
	],
	#category : 'DLittle-UI-Tests',
	#package : 'DLittle-UI-Tests'
}

{ #category : 'private' }
DLDocumentModelTest >> field: aName of: aNodeModel [

	^ aNodeModel fields detect: [ :each | each label = aName ]
]

{ #category : 'private' }
DLDocumentModelTest >> nodeLabeled: aString [

	| found |
	document root allNodesDo: [ :each | (found isNil and: [ each label = aString ]) ifTrue: [ found := each ] ].
	^ found
]

{ #category : 'running' }
DLDocumentModelTest >> setUp [

	super setUp.
	document := DLDocumentModel instanceLibrary
]

{ #category : 'tests - collections' }
DLDocumentModelTest >> testAddChild [

	| author |
	author := document root addChild: document root addableContainments first.
	(self field: 'author' of: author) value: 'Le Guin, Ursula'.
	self assert: document root children last label equals: 'author Le Guin, Ursula'.
	self assert: document issues isEmpty
]

{ #category : 'tests - collections' }
DLDocumentModelTest >> testAddableContainments [

	self assert: (document root addableContainments collect: [ :each | each entityName ]) asArray equals: #( 'Author' 'Collaboration' ).
	self assert: (self nodeLabeled: 'title The Shining') addableContainments isEmpty
]

{ #category : 'tests - identity' }
DLDocumentModelTest >> testChangingAMentionKeepsItsTarget [

	(self field: 'author' of: (self nodeLabeled: 'collaboration') children first) value: 'Straub, Peter'.
	self assert: document root children first label equals: 'author King, Stephen'
]

{ #category : 'tests - nodes' }
DLDocumentModelTest >> testChildrenAreNotTheFields [

	self assert: (document root children collect: [ :each | each label ]) asArray equals: #( 'author King, Stephen' 'author Straub, Peter' 'collaboration' ).
	self assert: (self nodeLabeled: 'title The Shining') children isEmpty
]

{ #category : 'tests - fields' }
DLDocumentModelTest >> testChoices [

	| book |
	book := self nodeLabeled: 'title The Shining'.
	self assert: (self field: 'style' of: book) choices asArray equals: #( 'SF' 'horror' 'scifi' ).
	self assert: (self field: 'read' of: book) choices asArray equals: #( 'true' 'false' ).
	self assert: (self field: 'price' of: book) choices isNil
]

{ #category : 'tests - collections' }
DLDocumentModelTest >> testCollectionLeavesMentionsOut [

	self assert: (document collectionNamed: 'Author') size equals: 2.
	self assert: (document collectionNamed: 'Book') size equals: 4
]

{ #category : 'tests - collections' }
DLDocumentModelTest >> testCollectionNames [

	self assert: document collectionNames asArray equals: #( 'Author' 'Collaboration' 'Serie' 'Standalone' 'Book' )
]

{ #category : 'tests - collections' }
DLDocumentModelTest >> testColumnNames [

	self assert: (document columnNamesOf: 'Book') asArray equals: #( 'title' 'number' 'price' 'read' 'style' 'signed' )
]

{ #category : 'tests - contents' }
DLDocumentModelTest >> testContentsIsIndentedWithOneBookPerLine [

	document := DLDocumentModel
		            schemaSource: DLDocumentModel librarySchemaSource
		            documentSource: '(library: mine (author: King (books: individual (title: It (number: 1) (signed)))))'.
	self assert: document contents lines equals: {
			'(library : mine'.
			(String tab , '(author : King').
			(String tab , String tab , '(books : individual').
			(String tab , String tab , String tab , '(title : It (number : 1) (signed)))))') }
]

{ #category : 'tests - contents' }
DLDocumentModelTest >> testContentsIsReadBack [

	| copy |
	copy := DLDocumentModel schemaSource: DLDocumentModel librarySchemaSource documentSource: document contents.
	self assert: copy contents equals: document contents.
	self assert: copy issues isEmpty
]

{ #category : 'tests - nodes' }
DLDocumentModelTest >> testDescriptionOfANodeWithoutValueNamesItsMentions [
	"In a list, 'collaboration' alone would say nothing."

	self assert: (self nodeLabeled: 'collaboration') description equals: 'collaboration: King, Stephen; Straub, Peter'.
	self assert: (self nodeLabeled: 'title The Shining') description equals: 'title The Shining'
]

{ #category : 'tests - errors' }
DLDocumentModelTest >> testDocumentWithAnotherRootRaisesError [

	self should: [ DLDocumentModel schemaSource: DLDocumentModel librarySchemaSource documentSource: '(author: King)' ] raise: DLDocumentError
]

{ #category : 'tests - fields' }
DLDocumentModelTest >> testEmptyFieldRemovesTheNode [

	(self field: 'price' of: (self nodeLabeled: 'title The Shining')) value: ''.
	self assert: (document issues collect: [ :each | each printString ]) asArray equals: #( 'Rule 10: title has 0 price but expects one' )
]

{ #category : 'tests - search' }
DLDocumentModelTest >> testEmptySearchAnswersTheWholeCollection [

	self assert: (document search: '' in: 'Book') size equals: 4
]

{ #category : 'tests - fields' }
DLDocumentModelTest >> testFieldValue [

	self assert: (self field: 'price' of: (self nodeLabeled: 'title The Shining')) value equals: '8'.
	self assert: (self field: 'style' of: (self nodeLabeled: 'title Ghost Story')) value isNil
]

{ #category : 'tests - nodes' }
DLDocumentModelTest >> testFieldsFollowTheSchema [

	self
		assert: ((self nodeLabeled: 'title Ghost Story') fields collect: [ :each | each label ]) asArray
		equals: #( 'title' 'number' 'price' 'read' 'style' 'signed' )
]

{ #category : 'tests - fields' }
DLDocumentModelTest >> testFlag [

	| signed |
	signed := self field: 'signed' of: (self nodeLabeled: 'title The Shining').
	self assert: signed isFlag.
	self assert: signed isOn.
	signed isOn: false.
	self deny: signed isOn.
	self deny: (document contents includesSubstring: 'signed').
	self assert: document issues isEmpty
]

{ #category : 'tests - fields' }
DLDocumentModelTest >> testInvalidValueIsAnIssue [

	(self field: 'price' of: (self nodeLabeled: 'title The Shining')) value: 'cheap'.
	self assert: (document issues collect: [ :each | each printString ]) asArray equals: #( 'Rule 3: ''cheap'' is not a valid number for price' )
]

{ #category : 'tests - contents' }
DLDocumentModelTest >> testLocation [

	self assert: (self nodeLabeled: 'title Ghost Story') location equals: 'Straub, Peter > individual'.
	self assert: document root children first location equals: ''.
	self assert: document root location equals: ''
]

{ #category : 'tests - identity' }
DLDocumentModelTest >> testMentionChoosesAmongIdentities [

	| mention |
	mention := (self nodeLabeled: 'collaboration') children first.
	self assert: mention isMention.
	self assert: (self field: 'author' of: mention) choices asArray equals: #( 'King, Stephen' 'Straub, Peter' )
]

{ #category : 'tests - contents' }
DLDocumentModelTest >> testNewDocument [

	document := DLDocumentModel schema: (DLSchema fromString: DLDocumentModel librarySchemaSource).
	self assert: document root label equals: 'library'.
	self assert: document issues size equals: 1.
	document root fields first value: 'mine'.
	self assert: document issues isEmpty
]

{ #category : 'tests - nodes' }
DLDocumentModelTest >> testNodeWithoutValueHasNoFieldForIt [

	self assert: (self nodeLabeled: 'collaboration') fields isEmpty
]

{ #category : 'tests - search' }
DLDocumentModelTest >> testPath [

	self
		assert: ((self nodeLabeled: 'title Ghost Story') path collect: [ :each | each label ])
		equals: #( 'library mine' 'author Straub, Peter' 'books individual' 'title Ghost Story' )
]

{ #category : 'tests - identity' }
DLDocumentModelTest >> testRemovingAMentionedNodeIsAnIssue [

	document root children first remove.
	self
		assert: (document issues collect: [ :each | each printString ]) asArray
		equals: #( 'Rule 18: author ''King, Stephen'' in collaboration refers to no Author' )
]

{ #category : 'tests - identity' }
DLDocumentModelTest >> testRenamingRenamesTheMentions [

	(self field: 'author' of: document root children first) value: 'King, S.'.
	self assert: (self nodeLabeled: 'collaboration') children first label equals: 'author King, S.'.
	self assert: document issues isEmpty
]

{ #category : 'tests - identity errors' }
DLDocumentModelTest >> testRenamingToATakenIdentityRaisesError [
	"Otherwise the mentions of both authors would become the same."

	self should: [ (self field: 'author' of: document root children first) value: 'Straub, Peter' ] raise: DLDocumentError
]

{ #category : 'tests - nodes' }
DLDocumentModelTest >> testSameNodeGivesEqualModels [
	"The tree widget finds its items again after a refresh."

	self assert: document root children first equals: document root children first.
	self deny: document root children first equals: document root children second
]

{ #category : 'tests - search' }
DLDocumentModelTest >> testSearchEverywhere [
	"Without a collection name, the serie is found as well as the book, but not the mentions of an author."

	self assert: ((document search: 'talis' in: nil) collect: [ :each | each label ]) equals: #( 'serie The Talisman' 'title The Talisman' ).
	self assert: ((document search: 'king' in: nil) collect: [ :each | each label ]) equals: #( 'author King, Stephen' )
]

{ #category : 'tests - search' }
DLDocumentModelTest >> testSearchInACollection [

	self assert: ((document search: 'talis' in: 'Book') collect: [ :each | each label ]) equals: #( 'title The Talisman' )
]

{ #category : 'tests - search' }
DLDocumentModelTest >> testSearchLooksInTheFields [
	"The Shining is the only horror book."

	self assert: ((document search: 'HORROR' in: 'Book') collect: [ :each | each label ]) equals: #( 'title The Shining' )
]

{ #category : 'tests - fields' }
DLDocumentModelTest >> testSetAbsentFieldAddsTheNode [

	(self field: 'style' of: (self nodeLabeled: 'title Ghost Story')) value: 'horror'.
	self assert: (self field: 'style' of: (self nodeLabeled: 'title Ghost Story')) value equals: 'horror'.
	self assert: document issues isEmpty
]

{ #category : 'tests - fields' }
DLDocumentModelTest >> testSetFieldValue [

	(self field: 'price' of: (self nodeLabeled: 'title The Shining')) value: '12'.
	self assert: (document contents includesSubstring: '(price : 12)').
	self assert: document issues isEmpty
]

{ #category : 'tests - contents' }
DLDocumentModelTest >> testUndeclaredNodeIsShown [
	"A document with a mistake can be opened: the node is there to be removed."

	document := DLDocumentModel schemaSource: DLDocumentModel librarySchemaSource documentSource: '(library: mine (autor: King (born: 1947)))'.
	self assert: document root children first label equals: 'autor King'.
	self deny: document root children first isDeclared.
	document root children first remove.
	self assert: document issues isEmpty
]
