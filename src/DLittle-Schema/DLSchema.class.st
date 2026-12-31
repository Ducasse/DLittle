"
I am a DLittle schema: a root entity name plus entity and type declarations, built from a (schema: ...) node.
My class side holds the self-description of schemas (metaSource) and the built-in types.

For example, the library schema says that a document is a library, which has authors, who have series and standalone books:

```
(schema: library
	(root: Library)
	(entity: Library (key: library) (value: string) (comment: A list of authors)
		(contains: Author (occurs: zeroOrMore)))
	(entity: Author (key: author) (value: string) (comment: An author and their books)
		(contains: Serie (occurs: zeroOrMore))
		(contains: Standalone (occurs: optional)))
	(entity: Serie (key: serie) (value: string) (comment: Books published as a series)
		(contains: Book (occurs: oneOrMore)))
	...
	(type: answer (base: boolean)
		(alias: yes (for: true)) (alias: no (for: false))))
```

The complete schema is `DLSchema librarySchemaSource`.

This document follows the library schema:

```
(library: mine
	(author: Aldiss / Brian
		(serie: helliconia
			(title: Le printemps d'helliconia (read: no) (style: SF) (price: 1))
			(title: Helliconia, l'ete (read: no) (style: SF) (price: 1))
			(title: L'hiver d'helliconia (read: no) (style: SF) (price: 1)))
		(books: individual
			(title: L'instant de l'eclipse (read: no) (style: fantaisie) (price: 1))))
	(author: King, Stephen
		(books: individual
			(title: The Shining (read: yes) (style: horror) (price: 8)))))
```

It is `DLSchema libraryDocumentSource`.

## Examples

```
DLSchema exampleLibrary
```

```
(DLSchema fromString: aSchemaString) validateString: aDocumentString
```
answers the issues of the document; DLSchema problemsIn: aSchemaString answers the issues of a schema.


The schema of DLittle schemas, written in DLittle itself: this description validates itself.

	A DLittle node is a key, one atomic value and child nodes, for example (title: Helliconia (price: 1)).
	A schema is a (schema: name) node naming its starting entity with (root: Entity) and holding
	entity and type declarations.

	Key versus entity:
		An entity is a named concept (Book). Its (key: title) child says which key introduces it in data,
		so the data node (title: Helliconia ...) is a Book. Entity names and keys are distinct: several
		entities may share a key as long as they never have the same parent (rule 13).

	Value:
		(value: aType) gives the type of the atom after the colon. The type is one of the built-in types
		string, number, boolean, name, or a declared (type: ...). Without (value: ...) or (refers: ...) the node
		has no value. When it has no children either, it is a flag, for example (signed).

	Identity:
		(identity) says that the nodes of an entity are objects of their own, designated by their value. The value
		is therefore unique in the document (rule 17). Without it a value is only a text, which can be repeated:
		an Author has an identity, a Style has none.

	Refers:
		(refers: Entity) is used instead of (value: ...): the value is the one of exactly one node of Entity in the
		document. Entity must have an identity (rule 18).
		Root, Contains, SharedBy and Refers itself use it: their value must be the name of a declared entity, and entity
		names are unique since Entity has an identity. The generic validator checks this, so a typo such as
		(contains: Bok) is reported without code specific to schemas.

	Contains:
		(contains: Entity) declares that Entity may appear as a child. Lists are never packed into a value:
		each contained entity gets its own contains node. The order of children in data is free; only
		how often each entity occurs is checked.

	Occurs:
		An optional child of contains telling how often the contained entity may appear:
			one         exactly once (the default when occurs is omitted)
			optional    zero or one
			zeroOrMore  zero or more
			oneOrMore   one or more
		For example, below an Entity has exactly one Key (default), at most one Value and any number of Contains.
		The allowed words are themselves declared as the closed type occurrence at the end.

	Reference:
		An optional flag of contains telling that the children only mention nodes introduced elsewhere. With
		(contains: Author (occurs: oneOrMore) (reference)) in Collaboration, the node (author: King) in a collaboration
		is the author King of the library, and has no children there. It is the short form of an entity with the
		same key and (refers: Author), so Author must have an identity (rule 18). Such an entity is still needed
		when the reference has another key or children of its own.

	SharedBy:
		An optional child of contains telling that the contained nodes also belong to the nodes that the references
		beside them designate. When Collaboration contains Author with (reference), then
		(contains: Serie (occurs: oneOrMore) (sharedBy: Author)) in Collaboration says that each of its series is also a
		serie of each of its authors (rule 19). It does not change which documents are valid.

	Open:
		(open: true) lets an entity accept undeclared keys; they are not checked and may appear only once.
		Entities are closed by default.

	Comment:
		(comment: some text) explains a schema, an entity or a type to its reader. It does not change which documents
		are valid. The generator writes the comment of an entity in the comment of its class. It is an ordinary node:
		parentheses and colons are escaped in its text.

	Types:
		(type: name (base: builtin) (choice: ...) (alias: x (for: y))) has exactly one built-in base,
		optional closed choices, and aliases that apply only inside this type (e.g. yes for true).

```
(schema: dlittle
		(root: Schema)
		(entity: Schema   (key: schema)   (value: name)
			(contains: Root)
			(contains: Entity (occurs: oneOrMore))
			(contains: Type   (occurs: zeroOrMore)))
		(entity: Root     (key: root)     (refers: Entity))
		(entity: Entity   (key: entity)   (value: name) (identity)
			(contains: Key)
			(contains: Value    (occurs: optional))
			(contains: Refers   (occurs: optional))
			(contains: Identity (occurs: optional))
			(contains: Open     (occurs: optional))
			(contains: Contains (occurs: zeroOrMore)))
		(entity: Key      (key: key)      (value: name))
		(entity: Value    (key: value)    (value: name))
		(entity: Refers   (key: refers)   (refers: Entity))
		(entity: Identity (key: identity))
		(entity: Open     (key: open)     (value: boolean))
		(entity: Contains (key: contains) (refers: Entity)
			(contains: Occurs    (occurs: optional))
			(contains: Reference (occurs: optional))
			(contains: SharedBy  (occurs: optional)))
		(entity: Occurs   (key: occurs)   (value: occurrence))
		(entity: Reference (key: reference))
		(entity: SharedBy (key: sharedBy) (refers: Entity))
		(entity: Type     (key: type)     (value: name)
			(contains: Base)
			(contains: Choice (occurs: zeroOrMore))
			(contains: Alias  (occurs: zeroOrMore)))
		(entity: Base     (key: base)     (value: name))
		(entity: Choice   (key: choice)   (value: string))
		(entity: Alias    (key: alias)    (value: string)
			(contains: For))
		(entity: For      (key: for)      (value: string))
		(type: occurrence (base: string)
			(choice: one) (choice: optional) (choice: zeroOrMore) (choice: oneOrMore)))
```
"
Class {
	#name : 'DLSchema',
	#superclass : 'Object',
	#instVars : [
		'name',
		'rootName',
		'entities',
		'types'
	],
	#category : 'DLittle-Schema',
	#package : 'DLittle-Schema'
}

{ #category : 'instance creation' }
DLSchema class >> buildFrom: aNode [
	"Build a schema from a parsed (schema: ...) node without checking it."

	^ self new initializeFrom: aNode
]

{ #category : 'built-in types' }
DLSchema class >> builtinTypeNames [

	^ #( 'string' 'number' 'boolean' 'name' )
]

{ #category : 'examples' }
DLSchema class >> exampleLibrary [
	"Inspect the issues of the library document: an empty collection since it is valid."

	<example>
	(self instanceLibrary validate: self libraryDocument) inspect
]

{ #category : 'instance creation' }
DLSchema class >> fromNode: aNode [
	"Build a schema from a parsed (schema: ...) node. Signal a DLSchemaError if it has problems."

	| issues |
	issues := self problemsInNode: aNode.
	issues ifNotEmpty: [
			DLSchemaError new
				issues: issues;
				signal ].
	^ self buildFrom: aNode
]

{ #category : 'instance creation' }
DLSchema class >> fromString: aString [

	^ self fromNode: (DLittleLParser new parse: aString)
]

{ #category : 'instances' }
DLSchema class >> instanceLibrary [
	"The schema of the library example."

	<sampleInstance>
	^ self fromString: self librarySchemaSource
]

{ #category : 'built-in types' }
DLSchema class >> isValue: aString validForBuiltin: aTypeName [

	aString ifNil: [ ^ false ].
	aTypeName = 'string' ifTrue: [ ^ true ].
	aTypeName = 'number' ifTrue: [ ^ aString matchesRegex: '-?[0-9]+(\.[0-9]+)?' ].
	aTypeName = 'boolean' ifTrue: [ ^ #( 'true' 'false' ) includes: aString ].
	aTypeName = 'name' ifTrue: [ ^ aString matchesRegex: '[A-Za-z_][A-Za-z0-9_-]*' ].
	^ false
]

{ #category : 'examples' }
DLSchema class >> libraryDocument [

	^ DLittleLParser new parse: self libraryDocumentSource
]

{ #category : 'examples' }
DLSchema class >> libraryDocumentSource [
	"A document conforming to the librarySchemaSource schema."

	^ '(library : mine
		(author : Aldiss / Brian
			(serie : helliconia
				(title: Le printemps d''helliconia (read: no) (style: SF) (price: 1))
				(title: Helliconia, l''ete (read: no) (style: SF) (price: 1))
				(title: L''hiver d''helliconia (read: no) (style: SF) (price: 1)))
			(books : individual
				(title: L''instant de l''eclipse (read: no) (style: fantaisie) (price: 1))))
		(author : King, Stephen
			(books : individual
				(title: The Shining (read: yes) (style: horror) (price: 8)))))'
]

{ #category : 'private - demo' }
DLSchema class >> libraryDocumentSourceWithMistakes [
	"A book of the library example with three mistakes: non, sf and prise."

	^ '(library: mine
		(author: Aldiss / Brian
			(serie: helliconia
				(title: L''hiver d''helliconia (read: non) (style: sf) (prise: 1)))))'
]

{ #category : 'examples' }
DLSchema class >> librarySchemaSource [
	"A schema for a library: authors with series of books and standalone books."

	^ '(schema: library
		(root: Library)
		(entity: Library    (key: library) (value: string) (comment: A list of authors)
			(contains: Author     (occurs: zeroOrMore)))
		(entity: Author     (key: author) (value: string) (comment: An author and their books)
			(contains: Serie      (occurs: zeroOrMore))
			(contains: Standalone (occurs: optional)))
		(entity: Serie      (key: serie)  (value: string) (comment: Books published as a series)
			(contains: Book (occurs: oneOrMore)))
		(entity: Standalone (key: books)  (value: string) (comment: Books outside any series)
			(contains: Book (occurs: oneOrMore)))
		(entity: Book       (key: title)  (value: string) (comment: A book of the library)
			(open: true)
			(contains: Read) (contains: Style (occurs: optional))
			(contains: Price))
		(entity: Read       (key: read)   (value: answer) (comment: Was the book read?))
		(entity: Style      (key: style)  (value: genre) (comment: The genre of the book))
		(entity: Price      (key: price)  (value: number) (comment: What the book costs))
		(type: answer (base: boolean)
			(alias: yes (for: true)) (alias: no (for: false)))
		(type: genre (base: string)
			(choice: SF) (choice: fantaisie) (choice: horror)))'
]

{ #category : 'private - demo' }
DLSchema class >> librarySchemaSourceWithTypeTypo [
	"The library schema where Style has the value type genres instead of genre."

	^ self librarySchemaSource copyReplaceAll: '(value: genre)' with: '(value: genres)'
]

{ #category : 'private - demo' }
DLSchema class >> librarySchemaSourceWithTypo [
	"The schema of the library example, where Serie contains Bok instead of Book."

	^ self librarySchemaSource copyReplaceAll: '(contains: Book (occurs: oneOrMore)))' with: '(contains: Bok (occurs: oneOrMore)))'
]

{ #category : 'meta-schema' }
DLSchema class >> meta [
	"Answer the schema of schemas. It is built without being checked, since checking a schema uses it."

	^ self buildFrom: (DLittleLParser new parse: self metaSource)
]

{ #category : 'meta-schema' }
DLSchema class >> metaSource [
	"The schema of DLittle schemas, written in DLittle itself: this description validates itself.

	A DLittle node is a key, one atomic value and child nodes, for example (title: Helliconia (price: 1)).
	A schema is a (schema: name) node naming its starting entity with (root: Entity) and holding
	entity and type declarations.

	Key versus entity:
		An entity is a named concept (Book). Its (key: title) child says which key introduces it in data,
		so the data node (title: Helliconia ...) is a Book. Entity names and keys are distinct: several
		entities may share a key as long as they never have the same parent (rule 13).

	Value:
		(value: aType) gives the type of the atom after the colon. The type is one of the built-in types
		string, number, boolean, name, or a declared (type: ...). Without (value: ...) or (refers: ...) the node
		has no value. When it has no children either, it is a flag, for example (signed).

	Identity:
		(identity) says that the nodes of an entity are objects of their own, designated by their value. The value
		is therefore unique in the document (rule 17). Without it a value is only a text, which can be repeated:
		an Author has an identity, a Style has none.

	Refers:
		(refers: Entity) is used instead of (value: ...): the value is the one of exactly one node of Entity in the
		document. Entity must have an identity (rule 18).
		Root, Contains, SharedBy and Refers itself use it: their value must be the name of a declared entity, and entity
		names are unique since Entity has an identity. The generic validator checks this, so a typo such as
		(contains: Bok) is reported without code specific to schemas.

	Contains:
		(contains: Entity) declares that Entity may appear as a child. Lists are never packed into a value:
		each contained entity gets its own contains node. The order of children in data is free; only
		how often each entity occurs is checked.

	Occurs:
		An optional child of contains telling how often the contained entity may appear:
			one         exactly once (the default when occurs is omitted)
			optional    zero or one
			zeroOrMore  zero or more
			oneOrMore   one or more
		For example, below an Entity has exactly one Key (default), at most one Value and any number of Contains.
		The allowed words are themselves declared as the closed type occurrence at the end.

	Reference:
		An optional flag of contains telling that the children only mention nodes introduced elsewhere. With
		(contains: Author (occurs: oneOrMore) (reference)) in Collaboration, the node (author: King) in a collaboration
		is the author King of the library, and has no children there. It is the short form of an entity with the
		same key and (refers: Author), so Author must have an identity (rule 18). Such an entity is still needed
		when the reference has another key or children of its own.

	SharedBy:
		An optional child of contains telling that the contained nodes also belong to the nodes that the references
		beside them designate. When Collaboration contains Author with (reference), then
		(contains: Serie (occurs: oneOrMore) (sharedBy: Author)) in Collaboration says that each of its series is also a
		serie of each of its authors (rule 19). It does not change which documents are valid.

	Open:
		(open: true) lets an entity accept undeclared keys; they are not checked and may appear only once.
		Entities are closed by default.

	Comment:
		(comment: some text) explains a schema, an entity or a type to its reader. It does not change which documents
		are valid. The generator writes the comment of an entity in the comment of its class. It is an ordinary node:
		parentheses and colons are escaped in its text.

	Types:
		(type: name (base: builtin) (choice: ...) (alias: x (for: y))) has exactly one built-in base,
		optional closed choices, and aliases that apply only inside this type (e.g. yes for true)."

	^ '(schema: dlittle
		(root: Schema)
		(entity: Schema   (key: schema)   (value: name)
			(contains: Comment (occurs: optional))
			(contains: Root)
			(contains: Entity (occurs: oneOrMore))
			(contains: Type   (occurs: zeroOrMore)))
		(entity: Comment  (key: comment)  (value: string))
		(entity: Root     (key: root)     (refers: Entity))
		(entity: Entity   (key: entity)   (value: name) (identity)
			(contains: Key)
			(contains: Value    (occurs: optional))
			(contains: Refers   (occurs: optional))
			(contains: Identity (occurs: optional))
			(contains: Open     (occurs: optional))
			(contains: Comment  (occurs: optional))
			(contains: Contains (occurs: zeroOrMore)))
		(entity: Key      (key: key)      (value: name))
		(entity: Value    (key: value)    (value: name))
		(entity: Refers   (key: refers)   (refers: Entity))
		(entity: Identity (key: identity))
		(entity: Open     (key: open)     (value: boolean))
		(entity: Contains (key: contains) (refers: Entity)
			(contains: Occurs    (occurs: optional))
			(contains: Reference (occurs: optional))
			(contains: SharedBy  (occurs: optional)))
		(entity: Occurs   (key: occurs)   (value: occurrence))
		(entity: Reference (key: reference))
		(entity: SharedBy (key: sharedBy) (refers: Entity))
		(entity: Type     (key: type)     (value: name)
			(contains: Base)
			(contains: Comment (occurs: optional))
			(contains: Choice (occurs: zeroOrMore))
			(contains: Alias  (occurs: zeroOrMore)))
		(entity: Base     (key: base)     (value: name))
		(entity: Choice   (key: choice)   (value: string))
		(entity: Alias    (key: alias)    (value: string)
			(contains: For))
		(entity: For      (key: for)      (value: string))
		(type: occurrence (base: string)
			(choice: one) (choice: optional) (choice: zeroOrMore) (choice: oneOrMore)))'
]

{ #category : 'checking' }
DLSchema class >> problemsIn: aString [

	^ self problemsInNode: (DLittleLParser new parse: aString)
]

{ #category : 'checking' }
DLSchema class >> problemsInNode: aNode [
	"Answer all the issues of a schema: first its structure against the meta-schema, then the rules the meta-schema cannot express.
	When aNode is not a schema at all, its content means nothing and only this is reported."

	| meta issues |
	meta := self meta.
	issues := meta validate: aNode.
	aNode key = meta rootEntity key ifFalse: [ ^ issues ].
	^ issues , (DLSchemaChecker new check: (self buildFrom: aNode))
]

{ #category : 'accessing' }
DLSchema >> choicesOf: aTypeName [
	"Answer the texts a value of this type is chosen from, aliases included, nil when the type accepts too many values to list them."

	| type values |
	type := self typeNamed: aTypeName.
	values := type ifNil: [ #(  ) ] ifNotNil: [ type choices ].
	(values isEmpty and: [ aTypeName = 'boolean' or: [ type isNotNil and: [ type base = 'boolean' ] ] ]) ifTrue: [ values := #( 'true' 'false' ) ].
	values ifEmpty: [ ^ nil ].
	^ type
		  ifNil: [ values ]
		  ifNotNil: [ values asArray , (type aliases collect: [ :each | each key ]) ]
]

{ #category : 'accessing' }
DLSchema >> containmentOf: anEntity forKey: aKey [
	"Answer the containment of anEntity whose entity is introduced by aKey, or nil."

	^ anEntity containments
		  detect: [ :each | (self entityNamed: each entityName) ifNil: [ false ] ifNotNil: [ :entity | entity key = aKey ] ]
		  ifNone: [ nil ]
]

{ #category : 'accessing' }
DLSchema >> entities [

	^ entities
]

{ #category : 'accessing' }
DLSchema >> entityNamed: aName [

	^ entities detect: [ :each | each name = aName ] ifNone: [ nil ]
]

{ #category : 'accessing' }
DLSchema >> entityOf: aContainment [
	"Answer the declaration of the children of aContainment, nil when their entity is not declared. With (reference), they only mention nodes of this entity."

	| entity |
	entity := self entityNamed: aContainment entityName.
	^ (entity isNotNil and: [ aContainment isReference ])
		  ifTrue: [ entity asReference ]
		  ifFalse: [ entity ]
]

{ #category : 'testing' }
DLSchema >> hasType: aName [

	^ (self isBuiltinType: aName) or: [ (self typeNamed: aName) notNil ]
]

{ #category : 'initialization' }
DLSchema >> initialize [

	super initialize.
	entities := OrderedCollection new.
	types := OrderedCollection new
]

{ #category : 'initialization' }
DLSchema >> initializeFrom: aNode [

	name := aNode value.
	aNode restDo: [ :child |
			child key = 'root' ifTrue: [ rootName := child value ].
			child key = 'entity' ifTrue: [ entities add: (DLEntityDeclaration fromNode: child) ].
			child key = 'type' ifTrue: [ types add: (DLTypeDeclaration fromNode: child) ] ]
]

{ #category : 'testing' }
DLSchema >> isBuiltinType: aName [

	^ self class builtinTypeNames includes: aName
]

{ #category : 'validating' }
DLSchema >> isValid: aNode [

	^ (self validate: aNode) isEmpty
]

{ #category : 'testing' }
DLSchema >> isValue: aString validForType: aTypeName [

	(self isBuiltinType: aTypeName) ifTrue: [ ^ self class isValue: aString validForBuiltin: aTypeName ].
	^ (self typeNamed: aTypeName) ifNil: [ false ] ifNotNil: [ :type | type accepts: aString ]
]

{ #category : 'accessing' }
DLSchema >> name [

	^ name
]

{ #category : 'printing' }
DLSchema >> printOn: aStream [

	super printOn: aStream.
	aStream << ' ' << name asString
]

{ #category : 'accessing' }
DLSchema >> rootEntity [

	^ self entityNamed: rootName
]

{ #category : 'accessing' }
DLSchema >> rootName [

	^ rootName
]

{ #category : 'accessing' }
DLSchema >> sharingReferenceOf: aContainment in: anEntity [
	"Answer the declaration of the references that share the children of aContainment, nil when anEntity does not contain it."

	^ anEntity containments
		  detect: [ :each | each entityName = aContainment sharingEntityName ]
		  ifFound: [ :each | self entityOf: each ]
		  ifNone: [ nil ]
]

{ #category : 'accessing' }
DLSchema >> textOf: anObject as: aTypeName [
	"Answer the text that stands for anObject in a document, as valueOf:as: reads it. It is never an alias."

	(self typeNamed: aTypeName) ifNotNil: [ :type |
		type choices
			detect: [ :each | (self valueOf: each as: aTypeName) = anObject ]
			ifFound: [ :choice | ^ choice ] ].
	^ anObject isFloat
		  ifTrue: [ self textOfFloat: anObject ]
		  ifFalse: [ anObject asString ]
]

{ #category : 'private' }
DLSchema >> textOfFloat: aFloat [
	"A number of a document has no exponent: 1.0e-5 is written 0.00001."

	| text fraction places |
	text := aFloat printString.
	(text includes: $e) ifFalse: [ ^ text ].
	fraction := aFloat asMinimalDecimalFraction.
	places := 1.
	[ (fraction * (10 raisedTo: places)) isInteger ] whileFalse: [ places := places + 1 ].
	^ fraction printShowingDecimalPlaces: places
]

{ #category : 'accessing' }
DLSchema >> typeNamed: aName [

	^ types detect: [ :each | each name = aName ] ifNone: [ nil ]
]

{ #category : 'accessing' }
DLSchema >> types [

	^ types
]

{ #category : 'validating' }
DLSchema >> validate: aNode [
	"Answer the issues of the parsed document aNode, empty when it is valid."

	^ DLDocumentValidator new
		  schema: self;
		  validate: aNode
]

{ #category : 'validating' }
DLSchema >> validateString: aString [

	^ self validate: (DLittleLParser new parse: aString)
]

{ #category : 'accessing' }
DLSchema >> valueOf: aString as: aTypeName [
	"Answer the number, boolean or string that aString stands for. aString is a valid value of the type."

	| type base canonical |
	type := self typeNamed: aTypeName.
	base := type ifNil: [ aTypeName ] ifNotNil: [ type base ].
	canonical := type ifNil: [ aString ] ifNotNil: [ type canonicalValueOf: aString ].
	base = 'number' ifTrue: [ ^ canonical asNumber ].
	base = 'boolean' ifTrue: [ ^ canonical = 'true' ].
	^ canonical
]
