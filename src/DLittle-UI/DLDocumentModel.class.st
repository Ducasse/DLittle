"
I represent a DLittle document being edited, together with the schema that describes it. I find, search and rename its nodes, and I answer its problems with `issues` and its text with `contents`.

## Examples

```
DLDocumentModel instanceLibrary
```

## Design Rationale

- I interpret the schema instead of using generated classes. Any document that has a schema can be edited, and a schema too: see `DLSchemaDocumentModel`.
- I keep the parsed tree and change it in place. A document with mistakes can therefore be opened and fixed, whereas `DLImporter` refuses it.
- Renaming a node that has an identity renames the references to it. A value that is already taken is refused, since the references to the two nodes could not be told apart afterwards.
- A contained entity is a field of its parent, and not a node of its own, when it occurs at most once and has neither children nor identity.

## Usage

1. `DLDocumentPresenter` creates me with `schema:documentSource:`, or `schema:` for an empty document.
2. Its presenters ask me for my `root` and for my collections (`collectionNames`, `search:in:`), as `DLNodeModel` objects, and change the document through them.
3. `issues` and `contents` are computed each time from the current tree.
"
Class {
	#name : 'DLDocumentModel',
	#superclass : 'Object',
	#instVars : [
		'schema',
		'root'
	],
	#category : 'DLittle-UI-Model',
	#package : 'DLittle-UI',
	#tag : 'Model'
}

{ #category : 'instances' }
DLDocumentModel class >> instanceLibrary [

	<sampleInstance>
	^ self schemaSource: self librarySchemaSource documentSource: self libraryDocumentSource
]

{ #category : 'private - demo' }
DLDocumentModel class >> libraryDocumentSource [

	^ '(library: mine
  (author: King, Stephen
    (books: individual
      (title: The Shining (number: 1) (price: 8) (read: true) (style: horror) (signed))))
  (author: Straub, Peter
    (books: individual
      (title: Ghost Story (number: 1) (price: 8) (read: false))))
  (collaboration:
    (author: King, Stephen)
    (author: Straub, Peter)
    (serie: The Talisman
      (title: The Talisman (number: 1) (price: 10) (read: true))
      (title: Black House (number: 2) (price: 10) (read: false)))))'
]

{ #category : 'private - demo' }
DLDocumentModel class >> librarySchemaSource [

	^ '(schema: library
  (root: Library)
  (entity: Library (key: library) (value: string)
    (contains: Author (occurs: zeroOrMore))
    (contains: Collaboration (occurs: zeroOrMore)))
  (entity: Author (key: author) (value: string) (identity)
    (contains: Serie (occurs: zeroOrMore))
    (contains: Standalone (occurs: optional)))
  (entity: Collaboration (key: collaboration)
    (contains: Author (occurs: oneOrMore) (reference))
    (contains: Serie (occurs: oneOrMore) (sharedBy: Author)))
  (entity: Serie (key: serie) (value: string)
    (contains: Book (occurs: oneOrMore)))
  (entity: Standalone (key: books) (value: string)
    (contains: Book (occurs: oneOrMore)))
  (entity: Book (key: title) (value: string)
    (contains: Number) (contains: Price) (contains: Read)
    (contains: Style (occurs: optional)) (contains: Signed (occurs: optional)))
  (entity: Number (key: number) (value: number))
  (entity: Price (key: price) (value: number))
  (entity: Read (key: read) (value: boolean))
  (entity: Style (key: style) (value: genre))
  (entity: Signed (key: signed))
  (type: genre (base: string)
    (choice: SF) (choice: horror) (alias: scifi (for: SF))))'
]

{ #category : 'instance creation' }
DLDocumentModel class >> schema: aSchema [
	"Answer an empty document described by aSchema."

	^ self new setSchema: aSchema root: (DLList new key: aSchema rootEntity key value: nil)
]

{ #category : 'instance creation' }
DLDocumentModel class >> schema: aSchema documentSource: aString [
	"The document may be invalid: its issues are there to be fixed. It must only start with the root entity, otherwise nothing in it is described by the schema."

	| node |
	node := DLittleLParser parse: aString trimBoth.
	node key = aSchema rootEntity key ifFalse: [
		DLDocumentError new
			issues: (aSchema validate: node);
			signal ].
	^ self new setSchema: aSchema root: node
]

{ #category : 'instance creation' }
DLDocumentModel class >> schemaSource: aSchemaString documentSource: aString [

	^ self schema: (DLSchema fromString: aSchemaString trimBoth) documentSource: aString
]

{ #category : 'collections' }
DLDocumentModel >> collectionNamed: anEntityName [
	"Answer the nodes of this entity wherever they are, without their mentions."

	^ Array streamContents: [ :stream |
		  self root allNodesDo: [ :each |
			  (each isDeclared and: [ each isMention not and: [ each entity name = anEntityName ] ]) ifTrue: [ stream nextPut: each ] ] ]
]

{ #category : 'collections' }
DLDocumentModel >> collectionNames [
	"Answer the names of the entities whose nodes are worth a table: all but the root and the fields."

	^ schema entities
		  select: [ :each | each ~~ schema rootEntity and: [ (self isFieldEntity: each) not ] ]
		  thenCollect: [ :each | each name ]
]

{ #category : 'collections' }
DLDocumentModel >> columnNamesOf: anEntityName [

	^ (self fieldsOf: (DLNodeModel document: self parent: nil node: DLList new entity: (schema entityNamed: anEntityName)))
		  collect: [ :each | each label ]
]

{ #category : 'accessing' }
DLDocumentModel >> contents [
	"Answer the text of the document, even when it has issues."

	^ DLCompactPrinter new print: root
]

{ #category : 'collections' }
DLDocumentModel >> fieldsOf: aNodeModel [
	"Answer the value of the node, when its entity has one, followed by the contained entities that hold a single value."

	| entity |
	entity := aNodeModel entity.
	^ Array streamContents: [ :stream |
		  entity hasValue ifTrue: [ stream nextPut: (DLValueField owner: aNodeModel) ].
		  entity containments
			  select: [ :each | self isField: each ]
			  thenDo: [ :each | stream nextPut: (DLChildField owner: aNodeModel containment: each) ] ]
]

{ #category : 'identity' }
DLDocumentModel >> identitiesOf: anEntityName [

	^ (self collectionNamed: anEntityName) collect: [ :each | each value ] thenSelect: [ :each | each isNotNil ]
]

{ #category : 'testing' }
DLDocumentModel >> isField: aContainment [
	"Answer whether the children of aContainment are edited in their parent."

	^ aContainment isCollection not and: [ self isFieldEntity: (schema entityOf: aContainment) ]
]

{ #category : 'testing' }
DLDocumentModel >> isFieldEntity: anEntity [

	^ (anEntity isOpen or: [ anEntity hasIdentity ]) not and: [ anEntity containments isEmpty ]
]

{ #category : 'accessing' }
DLDocumentModel >> issues [

	^ schema validate: root
]

{ #category : 'accessing' }
DLDocumentModel >> newFromSource: aString [
	"Answer another document that follows my schema."

	^ self class schema: schema documentSource: aString
]

{ #category : 'accessing' }
DLDocumentModel >> nodeModelOf: aNode [
	"Answer the model of aNode, or of its parent when aNode is one of its fields. Answer nil when aNode is not in the document."

	self root allNodesDo: [ :each |
		each node == aNode ifTrue: [
			^ (each isRoot or: [ each parent children includes: each ])
				  ifTrue: [ each ]
				  ifFalse: [ each parent ] ] ].
	^ nil
]

{ #category : 'identity' }
DLDocumentModel >> rename: aNodeModel to: aString [
	"The references to the node follow its new value. It must be free: the references to two nodes would otherwise become the same."

	| oldValue entityName |
	oldValue := aNodeModel value.
	entityName := aNodeModel entity name.
	oldValue = aString ifTrue: [ ^ self ].
	((self identitiesOf: entityName) includes: aString) ifTrue: [ ^ self signalTaken: aString for: aNodeModel ].
	aNodeModel basicValue: aString.
	(oldValue isNil or: [ (self identitiesOf: entityName) includes: oldValue ]) ifTrue: [ ^ self ].
	self root allNodesDo: [ :each |
		(each isReference and: [ each entity referredEntityName = entityName and: [ each value = oldValue ] ]) ifTrue: [
			each basicValue: aString ] ]
]

{ #category : 'accessing' }
DLDocumentModel >> root [

	^ DLNodeModel document: self parent: nil node: root entity: schema rootEntity
]

{ #category : 'accessing' }
DLDocumentModel >> schema [

	^ schema
]

{ #category : 'collections' }
DLDocumentModel >> search: aString in: anEntityName [
	"Answer the nodes that contain aString, whatever its case, among those of the entity, or everywhere when anEntityName is nil. Mentions are left out: the node they designate is the one to find."

	| nodes |
	nodes := anEntityName
		         ifNil: [ Array streamContents: [ :stream | self root withDescendantsDo: [ :each | each isMention ifFalse: [ stream nextPut: each ] ] ] ]
		         ifNotNil: [ self collectionNamed: anEntityName ].
	^ aString isEmptyOrNil
		  ifTrue: [ nodes ]
		  ifFalse: [ nodes select: [ :each | each matches: aString ] ]
]

{ #category : 'initialization' }
DLDocumentModel >> setSchema: aSchema root: aNode [

	schema := aSchema.
	root := aNode
]

{ #category : 'private' }
DLDocumentModel >> signalTaken: aString for: aNodeModel [

	DLDocumentError new
		issues: { (DLSchemaIssue
				 rule: 19
				 message: ('{1} {2} exists already but {3} has an identity' format: {
						  aNodeModel entity key.
						  aString printString.
						  aNodeModel entity name })
				 node: aNodeModel node) };
		signal
]
