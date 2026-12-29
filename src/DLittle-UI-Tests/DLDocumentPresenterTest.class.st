Class {
	#name : 'DLDocumentPresenterTest',
	#superclass : 'TestCase',
	#instVars : [
		'document',
		'presenter'
	],
	#category : 'DLittle-UI-Tests',
	#package : 'DLittle-UI-Tests'
}

{ #category : 'running' }
DLDocumentPresenterTest >> setUp [

	super setUp.
	document := DLDocumentModel instanceLibrary.
	presenter := DLDocumentPresenter on: document
]

{ #category : 'tests' }
DLDocumentPresenterTest >> testAdd [

	presenter collectionPresenter selectNode: document root.
	self assert: presenter addList items asArray equals: #( 'Author' 'Collaboration' ).
	presenter addList selectItem: 'Author'.
	presenter addButton click.
	self assert: (document collectionNamed: 'Author') size equals: 3.
	self assert: presenter nodePresenter model equals: (document collectionNamed: 'Author') last
]

{ #category : 'tests' }
DLDocumentPresenterTest >> testIssuesFollowTheChanges [

	self assert: presenter issueList items isEmpty.
	presenter collectionPresenter selectNode: (document collectionNamed: 'Book') first.
	(presenter nodePresenter fieldPresenterFor: 'price') text: 'cheap'.
	presenter nodePresenter accept.
	self assert: presenter issueList items size equals: 1
]

{ #category : 'tests - errors' }
DLDocumentPresenterTest >> testLoadingAnotherKindOfDocumentRaisesError [

	| target |
	target := FileSystem memory / 'other.dl'.
	target writeStreamDo: [ :stream | stream nextPutAll: '(author: King)' ].
	self should: [ presenter loadFile: target ] raise: DLDocumentError
]

{ #category : 'tests' }
DLDocumentPresenterTest >> testRemove [

	presenter collectionPresenter selectNode: document root children third.
	presenter removeButton click.
	self assert: document root children size equals: 2.
	self assert: presenter nodePresenter model equals: document root
]

{ #category : 'tests' }
DLDocumentPresenterTest >> testRootCannotBeRemoved [

	presenter collectionPresenter selectNode: document root.
	self deny: presenter removeButton isEnabled
]

{ #category : 'tests' }
DLDocumentPresenterTest >> testSave [

	| memory target |
	memory := FileSystem memory.
	target := memory / 'books.dl'.
	presenter collectionPresenter selectNode: document root children first.
	(presenter nodePresenter fieldPresenterFor: 'author') text: 'King, S.'.
	self assert: presenter hasUnsavedChanges.
	presenter saveTo: target.
	self deny: presenter hasUnsavedChanges.
	self assert: (target contents includesSubstring: 'King, S.')
]

{ #category : 'tests' }
DLDocumentPresenterTest >> testSavedFileIsOpenedAgain [
	"A shorter text replaces the whole file, and accents survive."

	| target |
	target := FileSystem memory / 'books.dl'.
	presenter saveTo: target.
	presenter collectionPresenter selectNode: document root children first.
	(presenter nodePresenter fieldPresenterFor: 'author') text: 'Bréger'.
	presenter saveTo: target.
	presenter openFile: target.
	self assert: presenter model root children first value equals: 'Bréger'.
	self assert: presenter issueList items isEmpty.
	self assert: presenter windowTitle equals: 'books.dl'
]

{ #category : 'tests' }
DLDocumentPresenterTest >> testSelectingAnIssueShowsItsNode [
	"The issue is about the price, which is a field: its book is shown."

	| book |
	book := (document collectionNamed: 'Book') first.
	(book fieldLabeled: 'price') value: 'cheap'.
	presenter refresh.
	presenter issueList selectIndex: 1.
	self assert: presenter nodePresenter model equals: book
]

{ #category : 'tests' }
DLDocumentPresenterTest >> testSelectingAnotherNodeKeepsTheTypedText [
	"Nothing typed is lost, even when Enter was not pressed."

	presenter collectionPresenter selectNode: document root children first.
	(presenter nodePresenter fieldPresenterFor: 'author') text: 'King, S.'.
	presenter collectionPresenter selectNode: document root children second.
	self assert: document root children first value equals: 'King, S.'.
	self assert: presenter nodePresenter model equals: document root children second
]

{ #category : 'tests' }
DLDocumentPresenterTest >> testSelectionIsShownInTheForm [

	| author |
	author := document root children first.
	presenter collectionPresenter selectNode: author.
	self assert: presenter nodePresenter model equals: author
]

{ #category : 'tests' }
DLDocumentPresenterTest >> testWorksOnASchema [

	document := DLSchemaDocumentModel instanceLibrarySchema.
	presenter := DLDocumentPresenter on: document.
	presenter collectionPresenter selectNode: ((document collectionNamed: 'Entity') detect: [ :each | each value = 'Author' ]).
	(presenter nodePresenter fieldPresenterFor: 'identity') state: false.
	self assert: presenter issueList items size equals: 1
]
