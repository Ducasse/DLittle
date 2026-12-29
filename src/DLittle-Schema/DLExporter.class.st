"
I write domain objects as a DLittle document: I am the inverse of `DLImporter`. I am abstract: `DLDomainGenerator` generates my subclasses, one per schema, with one export method per domain class. My key message is `exportString:`.

For example, with the generated exporter of the library schema, a `LibBook` whose `title` is `'Dune'`, `read` the boolean `false`, `style` the string `'SF'` and `price` the number `8` becomes:

```
(title: Dune (read: false) (style: SF) (price: 8))
```

## Design Rationale

- I write what the schema declares with `contains:`, and nothing else. An object that is only referred to is written as the value it is known by, so each object is written once.
- The document is validated before I answer it, since a program may have changed the objects. When it is not valid, for example because a price is missing or a reference designates an object that is not in the document, I signal a `DLDocumentError` that holds all the problems.
- I am in `DLittle-Schema` and not with the generator, so that generated code can be loaded without the generator.

## Usage

1. A client creates an instance of one of my subclasses and sends it `exportString:`, or `export:` to get a node, with the object of the root entity.
2. The generated methods build the nodes. They send me `nodeFor:`, `nodeFor:value:as:` and `addExtras:to:`.

An instance can export several objects, one after the other. I do not change them.

## Invariants and Assumptions

Importing a document, exporting it and importing it again gives equivalent objects, but the text may differ from the first document. The objects do not remember:

- aliases: `(read: no)` is written `(read: false)`;
- the way a number was written: `007` is written `7`;
- the order between different keys: the children are written in the order of the schema, then the undeclared ones sorted by key;
- spaces and line ends.
"
Class {
	#name : 'DLExporter',
	#superclass : 'Object',
	#instVars : [
		'schema'
	],
	#category : 'DLittle-Schema',
	#package : 'DLittle-Schema'
}

{ #category : 'testing' }
DLExporter class >> isAbstract [

	^ self == DLExporter
]

{ #category : 'accessing' }
DLExporter class >> schemaSource [
	"Answer the schema of the documents I export."

	^ self subclassResponsibility
]

{ #category : 'private' }
DLExporter >> addExtras: aDictionary to: aNode [
	"Sort the keys, so that exporting twice gives the same document."

	aDictionary keys sorted do: [ :each | aNode addPairToRest: (aDictionary at: each) ]
]

{ #category : 'exporting' }
DLExporter >> export: anObject [
	"Answer the document of anObject, an instance of the class of the root. Signal a DLDocumentError when the document would not be valid."

	| node issues |
	node := self exportRoot: anObject.
	issues := schema validate: node.
	issues ifNotEmpty: [
			DLDocumentError new
				issues: issues;
				signal ].
	^ node
]

{ #category : 'exporting' }
DLExporter >> exportRoot: anObject [

	^ self subclassResponsibility
]

{ #category : 'exporting' }
DLExporter >> exportString: anObject [

	^ DLPrinter new print: (self export: anObject)
]

{ #category : 'initialization' }
DLExporter >> initialize [

	super initialize.
	schema := DLSchema fromString: self class schemaSource
]

{ #category : 'private' }
DLExporter >> nodeFor: aKey [

	^ DLList key: aKey value: nil
]

{ #category : 'private' }
DLExporter >> nodeFor: aKey value: anObject as: aTypeName [
	"DLittle cannot write an empty text. The node then has no value, and the validation reports it."

	| text |
	anObject ifNil: [ ^ self nodeFor: aKey ].
	text := schema textOf: anObject as: aTypeName.
	text trimBoth ifEmpty: [ ^ self nodeFor: aKey ].
	^ DLList key: aKey value: text
]
