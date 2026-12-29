"
I show a whole `DLDocumentModel`: a table to search the nodes of an entity, and the tree of the document. Selecting a node in one selects it in the other. I do not change the document.

## Examples

```
DLCollectionPresenter exampleLibrary
```

## Design Rationale

- The search looks in the values and in the fields, whatever the case. Mentions are left out of the results, since the node they designate is the one to find.
- The columns are the fields of the chosen entity. A column that would be empty is hidden, because a book can have many optional fields.

## Usage

`DLDocumentPresenter` creates me, and is told of the selection with `whenNodeSelectedDo:`. I can also be opened alone, to consult a document.
"
Class {
	#name : 'DLCollectionPresenter',
	#superclass : 'SpPresenterWithModel',
	#instVars : [
		'collectionList',
		'searchInput',
		'resultTable',
		'tree',
		'selectedNode',
		'isUpdating',
		'selectionBlock'
	],
	#category : 'DLittle-UI-Presenters',
	#package : 'DLittle-UI',
	#tag : 'Presenters'
}

{ #category : 'examples' }
DLCollectionPresenter class >> exampleLibrary [
	"Search a little library, without editing it."

	<example>
	^ self instanceLibrary open
]

{ #category : 'instances' }
DLCollectionPresenter class >> instanceLibrary [

	<sampleInstance>
	^ self on: DLDocumentModel instanceLibrary
]

{ #category : 'accessing' }
DLCollectionPresenter >> collectionName [
	"Answer nil when all the collections are searched."

	^ collectionList selectedItem ifNotNil: [ :item | item = self everything ifFalse: [ item ] ]
]

{ #category : 'initialization' }
DLCollectionPresenter >> connectPresenters [

	collectionList whenSelectedItemChangedDo: [ :item | self updateResults ].
	searchInput whenTextChangedDo: [ :text | self updateResults ].
	resultTable whenSelectionChangedDo: [ :selection | self userSelected: selection selectedItem ].
	tree whenSelectionChangedDo: [ :selection | self userSelected: selection selectedItem ]
]

{ #category : 'layout' }
DLCollectionPresenter >> defaultLayout [

	^ SpBoxLayout newTopToBottom
		  spacing: 5;
		  add: (SpBoxLayout newLeftToRight
				   spacing: 5;
				   add: collectionList width: 150;
				   add: searchInput;
				   yourself)
		  expand: false;
		  add: (SpPanedLayout newTopToBottom
				   add: resultTable;
				   add: tree;
				   yourself);
		  yourself
]

{ #category : 'private' }
DLCollectionPresenter >> everything [

	^ 'Everything'
]

{ #category : 'initialization' }
DLCollectionPresenter >> initialize [

	isUpdating := false.
	selectionBlock := [ :node |  ].
	super initialize
]

{ #category : 'initialization' }
DLCollectionPresenter >> initializePresenters [

	collectionList := self newDropList.
	searchInput := self newTextInput.
	searchInput placeholder: 'Search'.
	resultTable := self newEasyColumnView.
	resultTable beResizable.
	tree := self newEasyTreeListView.
	tree
		display: [ :each | each description ];
		children: [ :each | each children ].
	self updateFromModel
]

{ #category : 'updating' }
DLCollectionPresenter >> modelChanged [

	self updateFromModel
]

{ #category : 'private' }
DLCollectionPresenter >> newColumn: aString evaluated: aBlock [

	^ (SpStringTableColumn title: aString evaluated: aBlock)
		  width: 200;
		  yourself
]

{ #category : 'private' }
DLCollectionPresenter >> newColumnsFor: aCollection [
	"The fields of the entity give the columns, without the ones that would be empty. The first one tells the nodes apart, and their location comes next."

	| names location |
	location := (SpStringTableColumn title: 'in' evaluated: [ :each | each location ]) width: 180; yourself.
	names := self collectionName ifNil: [ #(  ) ] ifNotNil: [ :name | self model columnNamesOf: name ].
	names ifEmpty: [ ^ { (self newColumn: 'node' evaluated: [ :each | each description ]). location } ].
	^ { (self newColumn: names first evaluated: [ :each | (each fieldLabeled: names first) displayText ]). location }
	  , (names allButFirst
			   select: [ :name | aCollection anySatisfy: [ :each | (each fieldLabeled: name) displayText isNotEmpty ] ]
			   thenCollect: [ :name | SpStringTableColumn title: name evaluated: [ :each | (each fieldLabeled: name) displayText ] ])
]

{ #category : 'updating' }
DLCollectionPresenter >> refresh [
	"The document changed: show it again without moving the selection."

	self updatingDo: [
		tree updateRootsKeepingSelection: { self model root }.
		self showInTree: selectedNode ].
	self updateResults
]

{ #category : 'accessing' }
DLCollectionPresenter >> resultTable [

	^ resultTable
]

{ #category : 'accessing' }
DLCollectionPresenter >> searchInput [

	^ searchInput
]

{ #category : 'actions' }
DLCollectionPresenter >> selectNode: aNodeModel [
	"Select the node in the tree, and in the results when it is among them."

	selectedNode := aNodeModel.
	self updatingDo: [
		self showInTree: aNodeModel.
		(self shownNodes includes: aNodeModel)
			ifTrue: [ resultTable selectItem: aNodeModel ]
			ifFalse: [ resultTable unselectAll ] ].
	selectionBlock value: aNodeModel
]

{ #category : 'accessing' }
DLCollectionPresenter >> selectedNode [

	^ selectedNode
]

{ #category : 'actions' }
DLCollectionPresenter >> showCollection: anEntityName [

	collectionList selectItem: anEntityName
]

{ #category : 'private' }
DLCollectionPresenter >> showInTree: aNodeModel [

	aNodeModel ifNotNil: [ tree selectPathByItems: aNodeModel path scrollToSelection: true ]
]

{ #category : 'accessing' }
DLCollectionPresenter >> shownNodes [

	^ resultTable items
]

{ #category : 'accessing' }
DLCollectionPresenter >> tree [

	^ tree
]

{ #category : 'updating' }
DLCollectionPresenter >> updateFromModel [

	self model ifNil: [ ^ self ].
	selectedNode := nil.
	self updatingDo: [
		collectionList
			items: { self everything } , self model collectionNames;
			selectItem: self everything.
		searchInput text: ''.
		tree roots: { self model root }.
		tree expandRoots ].
	self updateResults
]

{ #category : 'updating' }
DLCollectionPresenter >> updateResults [

	| nodes |
	self model ifNil: [ ^ self ].
	nodes := self model search: searchInput text in: self collectionName.
	self updatingDo: [
		resultTable columns: (self newColumnsFor: nodes).
		resultTable items: nodes.
		(nodes includes: selectedNode) ifTrue: [ resultTable selectItem: selectedNode ] ]
]

{ #category : 'private' }
DLCollectionPresenter >> updatingDo: aBlock [

	| before |
	before := isUpdating.
	isUpdating := true.
	aBlock ensure: [ isUpdating := before ]
]

{ #category : 'private' }
DLCollectionPresenter >> userSelected: aNodeModel [
	"Selecting in one widget selects in the other one, which must not come back here."

	(isUpdating or: [ aNodeModel isNil or: [ aNodeModel = selectedNode ] ]) ifTrue: [ ^ self ].
	self selectNode: aNodeModel
]

{ #category : 'events' }
DLCollectionPresenter >> whenNodeSelectedDo: aBlock [

	selectionBlock := aBlock
]
