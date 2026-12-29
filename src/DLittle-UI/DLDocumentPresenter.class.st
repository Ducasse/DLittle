"
I am the editor of a DLittle document described by a schema. I combine a `DLCollectionPresenter` to find a node, a `DLNodePresenter` to edit it, and the list of the problems of the document. I edit schemas as well, since a schema is a document.

## Examples

```
DLDocumentPresenter exampleLibrary
```

```
DLDocumentPresenter exampleLibrarySchema
```

## Design Rationale

- A document with problems can be opened, edited and saved: the list of problems is there to fix them one by one.
- Saving writes the tree again. The blank lines and the indentation of the original text are not kept.

## Usage

1. `openFile:schema:` opens a document, and `openSchemaFile:` a schema.
2. The buttons save it, or open another document of the same schema.
3. A star in the title tells that changes are not saved, and closing the window then asks for a confirmation.
"
Class {
	#name : 'DLDocumentPresenter',
	#superclass : 'SpPresenterWithModel',
	#instVars : [
		'collectionPresenter',
		'nodePresenter',
		'issueList',
		'addList',
		'addButton',
		'removeButton',
		'openButton',
		'saveButton',
		'saveAsButton',
		'file',
		'savedContents'
	],
	#category : 'DLittle-UI-Presenters',
	#package : 'DLittle-UI',
	#tag : 'Presenters'
}

{ #category : 'examples' }
DLDocumentPresenter class >> exampleLibrary [
	"Edit a little library: rename an author, and the collaboration follows."

	<example>
	^ self instanceLibrary open
]

{ #category : 'examples' }
DLDocumentPresenter class >> exampleLibrarySchema [
	"Edit the schema of the little library with the same tool."

	<example>
	^ self instanceLibrarySchema open
]

{ #category : 'instances' }
DLDocumentPresenter class >> instanceLibrary [

	<sampleInstance>
	^ self on: DLDocumentModel instanceLibrary
]

{ #category : 'instances' }
DLDocumentPresenter class >> instanceLibrarySchema [

	<sampleInstance>
	^ self on: DLSchemaDocumentModel instanceLibrarySchema
]

{ #category : 'instance creation' }
DLDocumentPresenter class >> openFile: aFileReference schema: aSchema [
	"Edit a document described by aSchema. Answer the window."

	^ self openOn: (DLDocumentModel schema: aSchema documentSource: aFileReference contents) from: aFileReference
]

{ #category : 'instance creation' }
DLDocumentPresenter class >> openOn: aDocumentModel from: aFileReference [

	| presenter |
	presenter := self on: aDocumentModel.
	presenter file: aFileReference.
	^ presenter open
]

{ #category : 'instance creation' }
DLDocumentPresenter class >> openSchemaFile: aFileReference [
	"Edit a schema, which is a document described by the meta-schema. Answer the window."

	^ self openOn: (DLSchemaDocumentModel schemaSource: aFileReference contents) from: aFileReference
]

{ #category : 'accessing' }
DLDocumentPresenter >> addButton [

	^ addButton
]

{ #category : 'accessing' }
DLDocumentPresenter >> addList [

	^ addList
]

{ #category : 'actions' }
DLDocumentPresenter >> addNode [

	| child parent |
	nodePresenter accept.
	parent := collectionPresenter selectedNode.
	parent addableContainments
		detect: [ :each | each entityName = addList selectedItem ]
		ifFound: [ :containment |
			child := parent addChild: containment.
			self refresh.
			collectionPresenter selectNode: child ]
]

{ #category : 'actions' }
DLDocumentPresenter >> chooseAndOpen [

	| dialog |
	self okToLoseChanges ifFalse: [ ^ self ].
	dialog := StOpenFilePresenter newApplication: self application.
	dialog extensions: #( 'dl' ) named: 'DLittle documents'.
	file ifNotNil: [ dialog openFolder: file parent ].
	dialog openModal ifNotNil: [ :entries | entries ifNotEmpty: [ self openFile: entries first asFileReference ] ]
]

{ #category : 'actions' }
DLDocumentPresenter >> chooseAndSave [

	| dialog |
	dialog := StSaveFilePresenter newApplication: self application.
	dialog
		extensions: #( 'dl' ) named: 'DLittle documents';
		okAction: [ :chosen | chosen ifNotNil: [ self saveTo: chosen ] ].
	file ifNotNil: [
		dialog
			openFolder: file parent;
			nameText: file basename ].
	dialog openModal
]

{ #category : 'accessing' }
DLDocumentPresenter >> collectionPresenter [

	^ collectionPresenter
]

{ #category : 'initialization' }
DLDocumentPresenter >> connectPresenters [

	collectionPresenter whenNodeSelectedDo: [ :node | self showNode: node ].
	nodePresenter whenNodeChangedDo: [ self refresh ].
	issueList whenSelectionChangedDo: [ :selection |
		selection selectedItem ifNotNil: [ :issue | self showIssue: issue ] ]
]

{ #category : 'layout' }
DLDocumentPresenter >> defaultLayout [

	^ SpBoxLayout newTopToBottom
		  spacing: 5;
		  add: (SpBoxLayout newLeftToRight
				   spacing: 5;
				   add: openButton expand: false;
				   add: saveButton expand: false;
				   add: saveAsButton expand: false;
				   yourself)
		  expand: false;
		  add: (SpPanedLayout newLeftToRight
				   positionOfSlider: 60 percent;
				   add: collectionPresenter;
				   add: self nodeLayout;
				   yourself);
		  add: issueList height: 120;
		  yourself
]

{ #category : 'accessing' }
DLDocumentPresenter >> file: aFileReference [
	"Tell where the document comes from, and where it is saved."

	file := aFileReference.
	self updateTitle
]

{ #category : 'testing' }
DLDocumentPresenter >> hasUnsavedChanges [

	self model ifNil: [ ^ false ].
	nodePresenter ifNotNil: [ nodePresenter accept ].
	^ self model contents ~= savedContents
]

{ #category : 'initialization' }
DLDocumentPresenter >> initializeButtons [

	addButton := self newButtonLabeled: 'Add' icon: #add action: [ self addNode ].
	removeButton := self newButtonLabeled: 'Remove' icon: #remove action: [ self removeNode ].
	openButton := self newButtonLabeled: 'Open...' icon: #open action: [ self chooseAndOpen ].
	saveButton := self newButtonLabeled: 'Save' icon: #save action: [ self save ].
	saveAsButton := self newButtonLabeled: 'Save as...' icon: #save action: [ self chooseAndSave ]
]

{ #category : 'initialization' }
DLDocumentPresenter >> initializePresenters [

	collectionPresenter := self instantiate: DLCollectionPresenter on: self model.
	nodePresenter := self instantiate: DLNodePresenter.
	issueList := self newEasyListView.
	issueList
		headerTitle: 'Problems';
		display: [ :each | each printString ].
	addList := self newDropList.
	self initializeButtons.
	self updateFromModel
]

{ #category : 'initialization' }
DLDocumentPresenter >> initializeWindow: aWindowPresenter [

	super initializeWindow: aWindowPresenter.
	aWindowPresenter
		initialExtent: 1000 @ 700;
		whenWillCloseDo: [ :announcement | self okToLoseChanges ifFalse: [ announcement denyClose ] ]
]

{ #category : 'accessing' }
DLDocumentPresenter >> issueList [

	^ issueList
]

{ #category : 'actions' }
DLDocumentPresenter >> loadFile: aFileReference [
	"Signal an error, and change nothing, when the text is not a document of my schema."

	self model: (self model newFromSource: aFileReference contents).
	self file: aFileReference
]

{ #category : 'updating' }
DLDocumentPresenter >> modelChanged [

	file := nil.
	nodePresenter model: nil.
	collectionPresenter model: self model.
	self updateFromModel.
	self updateTitle
]

{ #category : 'initialization' }
DLDocumentPresenter >> newButtonLabeled: aString icon: aSymbol action: aBlock [

	^ self newButton
		  label: aString;
		  icon: (self iconNamed: aSymbol);
		  action: aBlock;
		  yourself
]

{ #category : 'layout' }
DLDocumentPresenter >> nodeLayout [

	^ SpBoxLayout newTopToBottom
		  spacing: 5;
		  add: nodePresenter;
		  add: (SpBoxLayout newLeftToRight
				   spacing: 5;
				   add: addList;
				   add: addButton expand: false;
				   add: removeButton expand: false;
				   yourself)
		  expand: false;
		  yourself
]

{ #category : 'accessing' }
DLDocumentPresenter >> nodePresenter [

	^ nodePresenter
]

{ #category : 'private' }
DLDocumentPresenter >> okToLoseChanges [

	^ self hasUnsavedChanges not or: [ self application confirm: 'The changes are not saved. Lose them?' ]
]

{ #category : 'actions' }
DLDocumentPresenter >> openFile: aFileReference [
	"The document must follow the same schema as the current one, which stays there otherwise."

	[ self loadFile: aFileReference ]
		on: Error
		do: [ :error | self application inform: error messageText ]
]

{ #category : 'updating' }
DLDocumentPresenter >> refresh [

	collectionPresenter refresh.
	issueList items: self model issues.
	self updateButtons.
	self updateTitle
]

{ #category : 'accessing' }
DLDocumentPresenter >> removeButton [

	^ removeButton
]

{ #category : 'actions' }
DLDocumentPresenter >> removeNode [

	| node |
	node := collectionPresenter selectedNode.
	node remove.
	collectionPresenter selectNode: node parent.
	self refresh
]

{ #category : 'actions' }
DLDocumentPresenter >> save [

	file ifNil: [ self chooseAndSave ] ifNotNil: [ self saveTo: file ]
]

{ #category : 'actions' }
DLDocumentPresenter >> saveTo: aFileReference [

	| contents |
	nodePresenter accept.
	contents := self model contents.
	aFileReference ensureDelete.
	aFileReference writeStreamDo: [ :stream | stream nextPutAll: (contents withLineEndings: String lf) ].
	savedContents := contents.
	self file: aFileReference
]

{ #category : 'private' }
DLDocumentPresenter >> showIssue: anIssue [

	(self model nodeModelOf: anIssue node) ifNotNil: [ :node | collectionPresenter selectNode: node ]
]

{ #category : 'private' }
DLDocumentPresenter >> showNode: aNodeModel [

	nodePresenter accept.
	nodePresenter model: aNodeModel.
	self updateButtons
]

{ #category : 'updating' }
DLDocumentPresenter >> updateButtons [

	| node names |
	node := collectionPresenter selectedNode.
	names := node ifNil: [ #(  ) ] ifNotNil: [ (node addableContainments collect: [ :each | each entityName ]) asArray ].
	addList items: names.
	names ifNotEmpty: [ addList selectIndex: 1 ].
	addList enabled: names isNotEmpty.
	addButton enabled: names isNotEmpty.
	removeButton enabled: (node isNotNil and: [ node isRoot not ])
]

{ #category : 'updating' }
DLDocumentPresenter >> updateFromModel [

	self model ifNil: [ ^ self ].
	savedContents := self model contents.
	issueList items: self model issues.
	self updateButtons
]

{ #category : 'updating' }
DLDocumentPresenter >> updateTitle [

	self withWindowDo: [ :window | window title: self windowTitle ]
]

{ #category : 'accessing' }
DLDocumentPresenter >> windowTitle [

	| name |
	name := file ifNil: [ self model ifNil: [ 'DLittle' ] ifNotNil: [ self model root description ] ] ifNotNil: [ file basename ].
	^ self hasUnsavedChanges ifTrue: [ name , ' *' ] ifFalse: [ name ]
]
