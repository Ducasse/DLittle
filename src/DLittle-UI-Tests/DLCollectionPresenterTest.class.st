Class {
	#name : 'DLCollectionPresenterTest',
	#superclass : 'TestCase',
	#instVars : [
		'document',
		'presenter'
	],
	#category : 'DLittle-UI-Tests',
	#package : 'DLittle-UI-Tests'
}

{ #category : 'private' }
DLCollectionPresenterTest >> columnTitles [

	^ presenter resultTable columns collect: [ :each | each title ] as: Array
]

{ #category : 'running' }
DLCollectionPresenterTest >> setUp [

	super setUp.
	document := DLDocumentModel instanceLibrary.
	presenter := DLCollectionPresenter on: document
]

{ #category : 'tests' }
DLCollectionPresenterTest >> testChooseACollection [
	"The location of a book comes right after its title."

	presenter showCollection: 'Book'.
	self assert: presenter shownNodes size equals: 4.
	self assert: self columnTitles equals: #( 'title' 'in' 'number' 'price' 'read' 'style' 'signed' )
]

{ #category : 'tests' }
DLCollectionPresenterTest >> testColumnsOfAnEmptyResult [

	presenter showCollection: 'Book'.
	presenter searchInput text: 'nothing like this'.
	self assert: presenter shownNodes isEmpty.
	self assert: self columnTitles equals: #( 'title' 'in' )
]

{ #category : 'tests' }
DLCollectionPresenterTest >> testColumnsWithoutValueAreHidden [
	"Only The Shining has a style and is signed."

	presenter showCollection: 'Book'.
	presenter searchInput text: 'talis'.
	self assert: self columnTitles equals: #( 'title' 'in' 'number' 'price' 'read' )
]

{ #category : 'tests' }
DLCollectionPresenterTest >> testRefreshKeepsTheSelection [

	| author |
	author := document root children first.
	presenter selectNode: author.
	author value: 'King, S.'.
	presenter refresh.
	self assert: presenter selectedNode equals: author.
	self assert: (presenter shownNodes anySatisfy: [ :each | each label = 'author King, S.' ])
]

{ #category : 'tests' }
DLCollectionPresenterTest >> testSearch [

	presenter searchInput text: 'talis'.
	self assert: (presenter shownNodes collect: [ :each | each label ] as: Array) equals: #( 'serie The Talisman' 'title The Talisman' )
]

{ #category : 'tests' }
DLCollectionPresenterTest >> testSelectingAResultSelectsItInTheTree [
	"The tree finds a node by its path only once it is built."

	| book |
	presenter build.
	book := (document search: 'black' in: 'Book') first.
	presenter resultTable selectItem: book.
	self assert: presenter selectedNode equals: book.
	self assert: presenter tree selectedItem equals: book
]

{ #category : 'tests' }
DLCollectionPresenterTest >> testSelectionIsAnnounced [

	| selected book |
	presenter whenNodeSelectedDo: [ :each | selected := each ].
	book := (document search: 'black' in: 'Book') first.
	presenter selectNode: book.
	self assert: selected equals: book
]

{ #category : 'tests' }
DLCollectionPresenterTest >> testShowsEverythingFirst [

	self assert: presenter shownNodes size equals: (document search: '' in: nil) size.
	self assert: presenter tree roots asArray equals: { document root }
]

{ #category : 'tests' }
DLCollectionPresenterTest >> testWorksOnASchema [

	presenter model: DLSchemaDocumentModel instanceLibrarySchema.
	presenter showCollection: 'Entity'.
	self assert: presenter shownNodes size equals: 11.
	presenter searchInput text: 'boo'.
	self assert: (presenter shownNodes collect: [ :each | each value ] as: Array) equals: #( 'Standalone' 'Book' 'Read' )
]
