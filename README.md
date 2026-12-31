# DLittle

A little nice description language, freely inspired by S-expressions, for people who do not want to be forced to use YAML.

```
(serie: Broken Earth
	(title: The fifth season (signed) (style: SF) (price: 23))
	(title: The obelisk gate (style: fantasy) (price: 23)))
```

DLittle can:

- parse such documents into a tree,
- validate them against a schema, itself written in DLittle,
- generate Pharo classes from a schema, import documents as instances of these classes, and export the instances as documents.
- edit and search any document that has a schema, or a schema itself, with a generic tool.

## The language

There is only one construct, the node. It has a key, and optionally a value and child nodes:

```
Node  ::= '(' Key ':' Value Node* ')'
        | '(' Key ':' Node+ ')'
        | '(' Key ')'
```

- `(price: 23)` has a key and a value.
- `(serie: Broken Earth (title: ...) (title: ...))` also has children. Several children can have the same key: this is how you write a list.
- `(signed)` is a flag: its key says everything.

Texts need no quotes. To put `(`, `)` or `:` in a text, escape it with `\`, as in `(title: Dune \(1965\))`.
There is no syntax for comments, but a schema can contain `(comment: ...)` nodes.

## Installation

Execute the following script in a Playground:

```smalltalk
Metacello new
	baseline: 'DLittle';
	repository: 'github://Ducasse/DLittle:master/src';
	load
```

To depend on DLittle, add this to your baseline:

```smalltalk
spec
	baseline: 'DLittle'
	with: [ spec repository: 'github://Ducasse/DLittle:master/src' ]
```

By default everything is loaded. To load less, use one of these groups:

| Group | Contents |
| --- | --- |
| `Core` | the parser and the tree |
| `Schema` | `Core`, schemas, validation and the superclasses of the importers and exporters |
| `Generator` | `Schema` and the generator of domain classes |
| `UI` | `Schema` and the generic editor |
| `Books` | `Schema` and the classes of a collection of books |
| `Tests` | all the tests, and the packages they need |

## Parsing

`DLittleLParser` answers a tree of `DLList`:

```smalltalk
| serie book |
serie := DLittleLParser parse: '(serie: Broken Earth
	(title: The fifth season (signed) (price: 23))
	(title: The obelisk gate (price: 23)))'.

serie key. "'serie'"
serie value. "'Broken Earth'"
serie rest size. "2"

book := serie rest first.
(book pairAtKey: 'price') value. "'23'"
(book pairAtKey: 'signed') isFlag. "true"
```

The parser does not interpret values: they are all strings. It raises an error at the first mistake.
Use `DLittleLParser new parseMultiple:` for a text that contains several nodes.

## Validating with a schema

A schema declares the entities of a document, the key that introduces each of them, their values and their children:

```
(schema: library
	(root: Serie)
	(entity: Serie (key: serie) (value: string)
		(contains: Book (occurs: oneOrMore)))
	(entity: Book (key: title) (value: string)
		(contains: Signed (occurs: optional))
		(contains: Style)
		(contains: Price))
	(entity: Signed (key: signed))
	(entity: Style (key: style) (value: genre))
	(entity: Price (key: price) (value: number))
	(type: genre (base: string)
		(choice: SF) (choice: fantasy)))
```

- `occurs:` is `one` (the default), `optional`, `zeroOrMore` or `oneOrMore`.
- The built-in types are `string`, `number`, `boolean` and `name`. A declared `type:` restricts one of them with choices, or adds aliases such as `yes` for `true`.
- `(identity)` says that the nodes of an entity are objects of their own, designated by their value, which is therefore unique in a document. Without it, a value is only a text that can be repeated: an author has an identity, a style has none.
- `(refers: Entity)`, used instead of `(value: ...)`, declares a reference to another node of the document. The entity must have an identity.
- `(reference)`, below a `contains:`, says that the children only mention nodes introduced elsewhere. It is the short form of `refers:` when the reference has the same key as its target and no children.
- `(sharedBy: Entity)`, below a `contains:`, says that the children also belong to the nodes of this entity mentioned beside them (see [Sharing children](#sharing-children)).
- `(open: true)` lets an entity accept keys that are not declared.
- `(comment: some text)` explains the schema, an entity or a type. The class generated for an entity has this text in its class comment. In a document, declare a key of your own for comments.

With this schema in the string `schemaSource`:

```smalltalk
| schema |
schema := DLSchema fromString: schemaSource.
schema validateString: '(serie: Broken Earth
	(title: The fifth season (style: sf) (prise: 23)))'
```

answers all the issues, not only the first one:

```
Rule 3: 'sf' is not a valid genre for style
Rule 12: 'prise' is not declared in Book
Rule 10: title has 0 price but expects one
```

The result is empty when the document is valid. `DLSchema fromString:` signals a `DLSchemaError` when the schema itself has problems; `DLSchema problemsIn:` answers them instead.

Schemas are described by a schema too: see `DLSchema class>>metaSource`, which also documents the schema language.
For a larger example, see `DLSchema class>>librarySchemaSource` and `DLSchema class>>libraryDocumentSource`.

## Generating domain classes

`DLDomainGenerator` turns a schema into ordinary Pharo classes, with an importer that creates their instances and an exporter that writes them:

```smalltalk
DLDomainGenerator new
	schemaSource: schemaSource;
	packageName: 'MyLibrary';
	prefix: 'Lib';
	generate
```

With the schema above, this creates `LibSerie`, `LibBook`, `LibLibraryImporter` and `LibLibraryExporter` in the package `MyLibrary`. You can then import a document:

```smalltalk
| serie book |
serie := LibLibraryImporter new importString: '(serie: Broken Earth
	(title: The fifth season (signed) (style: SF) (price: 23))
	(title: The obelisk gate (style: fantasy) (price: 23)))'.

book := serie titles first.
book title. "'The fifth season'"
book signed. "true"
book price. "23"
```

The importer converts the values and resolves the references. It validates the document first, and signals a `DLDocumentError` when it is not valid.

The exporter does the opposite:

```smalltalk
book price: 25.
LibLibraryExporter new exportString: serie
```

answers:

```
(serie : Broken Earth
	(title : The fifth season
		(signed)
		(style : SF)
		(price : 25))
	(title : The obelisk gate
		(style : fantasy)
		(price : 23)))
```

It validates the document too, so an object without a mandatory child is not written. The document is equivalent to the imported one but not always identical: aliases are replaced by their values, and the children follow the order of the schema.

### Sharing children

Several authors can sign a series together. The series is written once, in the collaboration, and `sharedBy:` says that it belongs to each of the authors:

```
(schema: shelf
	(root: Library)
	(entity: Library (key: library) (value: string)
		(contains: Author (occurs: zeroOrMore))
		(contains: Collaboration (occurs: zeroOrMore)))
	(entity: Author (key: author) (value: string) (identity)
		(contains: Serie (occurs: zeroOrMore)))
	(entity: Collaboration (key: collaboration)
		(contains: Author (occurs: oneOrMore) (reference))
		(contains: Serie (occurs: oneOrMore) (sharedBy: Author)))
	(entity: Serie (key: serie) (value: string)))
```

The library introduces the authors, and a collaboration only mentions them, because of `(reference)`. An author then knows its collaborations, and `allSeries` answers the shared series too:

```smalltalk
| library king |
library := LibShelfImporter new importString: '(library: mine
	(author: King, Stephen (serie: The Dark Tower))
	(author: Straub, Peter)
	(collaboration: (author: King, Stephen) (author: Straub, Peter)
		(serie: The Talisman)))'.

king := library authors first.
king series asArray. "#('The Dark Tower')"
king collaborations size. "1"
king allSeries asArray. "#('The Dark Tower' 'The Talisman')"
```

The names come from the keys of the schema. The exporter writes only what the document contained, so `The Talisman` is written once.

### Generating again

You can generate again when the schema changes: only the methods of the protocol `generated` are replaced. Move a method to another protocol to keep your own version, and do not add instance variables to the generated classes, since they are reset.
The generated code needs only the group `Schema`, not the generator.

## Editing documents

The package `DLittle-UI` contains a generic editor. It interprets the schema: there is no class to generate and no user interface to write.

```smalltalk
DLDocumentPresenter
	openFile: 'books.dl' asFileReference
	schema: (DLSchema fromString: 'books-schema.dl' asFileReference contents).
```

- The table lists the nodes of an entity, and the search looks in all their fields. The tree shows the whole document.
- The form follows the schema: a check box for a flag, a list for a type with choices or for a reference, and a text otherwise.
- Renaming a node that has an identity renames the references to it.
- A document with mistakes can be opened. Its problems are listed, and selecting one shows the node to fix.
- Saving writes the document again: its data is kept, but not its blank lines and indentation.

A schema is a DLittle document too, so the same tool edits it:

```smalltalk
DLDocumentPresenter openSchemaFile: 'books-schema.dl' asFileReference.
```

Try `DLDocumentPresenter exampleLibrary` and `DLDocumentPresenter exampleLibrarySchema`. To consult a document without editing it, open a `DLCollectionPresenter`.

## An example: a collection of books

The package `DLittle-Books` contains the classes generated from the schema of a real collection. The class of the root answers the schema:

```smalltalk
BkCollection schema.
BkCollection instanceTemeraire authors first series first books.

DLDocumentPresenter openFile: 'books.dl' asFileReference schema: BkCollection schema.
```

----
The best way to predict the future is to do it.
Talking less doing more. stephane.ducasse@inria.fr
