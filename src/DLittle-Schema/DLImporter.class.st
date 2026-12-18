"
I turn a DLittle document into domain objects. I am abstract: `DLDomainGenerator` generates my subclasses, one per schema, with one import method per domain class. My key message is `importString:`.

For example, with the generated importer of the library schema, the book:

```
(title: Dune (read: no) (style: SF) (price: 8))
```

becomes an instance of the generated class `LibBook`, whose `title` is the string `'Dune'`, `read` the boolean `false`, `style` the string `'SF'` and `price` the number `8`.

## Design Rationale

- A document is validated before anything is built, so the import methods do not check anything. A wrong document signals a `DLDocumentError` that holds all the problems.
- References are linked once all the objects exist, because a reference may come before its definition.
- I am in `DLittle-Schema` and not with the generator, so that generated code can be loaded without the generator.

## Usage

1. A client creates an instance of one of my subclasses and sends it `importString:`, or `import:` with a parsed document.
2. The generated methods build the objects. They send me `valueOf:as:` to convert values, `define:as:for:` for the objects that can be referred to, and `link:to:do:` for references.
3. I answer the object of the root entity.

An instance can import several documents, one after the other.
"
Class {
	#name : 'DLImporter',
	#superclass : 'Object',
	#instVars : [
		'schema',
		'definitions',
		'links'
	],
	#category : 'DLittle-Schema',
	#package : 'DLittle-Schema'
}

{ #category : 'testing' }
DLImporter class >> isAbstract [

	^ self == DLImporter
]

{ #category : 'accessing' }
DLImporter class >> schemaSource [
	"Answer the schema of the documents I import."

	^ self subclassResponsibility
]

{ #category : 'private' }
DLImporter >> define: anObject as: anEntityName for: aNode [
	"References to the entity with the value of aNode designate anObject."

	(definitions at: anEntityName ifAbsentPut: [ Dictionary new ]) at: aNode value put: anObject
]

{ #category : 'importing' }
DLImporter >> import: aNode [
	"Answer the object of the root of the document aNode. Signal a DLDocumentError when the document is not valid."

	| issues root |
	issues := schema validate: aNode.
	issues ifNotEmpty: [
			DLDocumentError new
				issues: issues;
				signal ].
	definitions := Dictionary new.
	links := OrderedCollection new.
	root := self importRoot: aNode.
	links do: [ :each | each value ].
	^ root
]

{ #category : 'importing' }
DLImporter >> importRoot: aNode [

	^ self subclassResponsibility
]

{ #category : 'importing' }
DLImporter >> importString: aString [

	^ self import: (DLittleLParser parse: aString)
]

{ #category : 'initialization' }
DLImporter >> initialize [

	super initialize.
	schema := DLSchema fromString: self class schemaSource
]

{ #category : 'private' }
DLImporter >> link: aNode to: anEntityName do: aBlock [
	"Once all the objects exist, evaluate aBlock with the one aNode refers to."

	links add: [ aBlock value: ((definitions at: anEntityName) at: aNode value) ]
]

{ #category : 'private' }
DLImporter >> valueOf: aNode as: aTypeName [

	^ schema valueOf: aNode value as: aTypeName
]
