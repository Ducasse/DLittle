"
I generate the domain classes of a DLittle schema, and a `DLImporter` that creates their instances from a document. My key message is `generate`, which answers the importer class.

| In the schema | In Pharo |
| --- | --- |
| entity with children, open, referred to, or root | a class |
| any other entity | an instance variable of its parent |
| value of an entity that has a class | an instance variable named after the key |
| zeroOrMore, oneOrMore | a collection with a plural name |
| flag | a boolean |
| refers | the object itself |
| open | a dictionary `properties` from keys to `DLList` |

## Examples

```
DLDomainGenerator instanceLibrary problems
```

## Design Rationale

- I generate ordinary classes and methods instead of interpreting the schema, so that the domain can be read, extended and committed.
- The names that do not suit the domain are changed in me, with `nameValueOf:as:` and `nameSlotOf:as:`, and not in the schema: a schema describes data and does not know about classes.
- Names are never made unique automatically. When two of them collide, I report it with `problems` and generate nothing.

## Usage

1. A client creates me, gives me a schema with `schemaSource:`, a `packageName:` and usually a `prefix:`, and sends me `generate`.
2. I create one `DLDomainClassModel` per class, install the classes, and then compile their methods.
3. I can generate again when the schema changes. I replace the methods of the protocol `generated` and leave the others. A method moved to another protocol is therefore kept, and it replaces the generated one.

## Implementation Notes

- Generating again resets the instance variables of the classes: do not add variables to a generated class.
- The class of an entity removed from the schema is not removed.
"
Class {
	#name : 'DLDomainGenerator',
	#superclass : 'Object',
	#instVars : [
		'schema',
		'schemaSource',
		'packageName',
		'prefix',
		'valueNames',
		'slotNames'
	],
	#category : 'DLittle-Generator',
	#package : 'DLittle-Generator'
}

{ #category : 'instances' }
DLDomainGenerator class >> instanceLibrary [
	"A generator for the library example. Send it generate to install the classes."

	<sampleInstance>
	^ self new
		  schemaSource: DLSchema librarySchemaSource;
		  packageName: 'DLittle-Generated-Library';
		  prefix: 'Lib';
		  yourself
]

{ #category : 'checking' }
DLDomainGenerator >> checkClassNamesIn: problems [

	| names |
	names := (self classModels collect: [ :each | each className ]) , { self importerName }.
	(self duplicatesIn: names) do: [ :each | problems add: 'two classes would be named ' , each ].
	names asSet do: [ :each |
		self environment at: each asSymbol ifPresent: [ :existing |
				(existing isBehavior and: [ existing package name asString = packageName asString ]) ifFalse: [
					problems add: each , ' already exists outside the package ' , packageName , ': use another prefix' ] ] ]
]

{ #category : 'checking' }
DLDomainGenerator >> checkImportSelectorsIn: problems [

	| selectors |
	selectors := self classModels collect: [ :each | self importSelectorOf: each entity ].
	selectors do: [ :each |
		(DLImporter includesSelector: each asSymbol) ifTrue: [ problems add: 'the import method ' , each , ' would override the one of DLImporter' ] ]
]

{ #category : 'checking' }
DLDomainGenerator >> checkOverridesIn: problems [

	(valueNames keys , slotNames keys) asSet do: [ :each |
		(schema entityNamed: each) ifNil: [ problems add: 'a name is given for the unknown entity ' , each ] ]
]

{ #category : 'checking' }
DLDomainGenerator >> checkSlotsOf: aModel in: problems [

	| names |
	names := aModel slotNames.
	(self duplicatesIn: names) do: [ :each |
			problems add: aModel className , ' would have two instance variables named ' , each , ': use nameSlotOf:as: or nameValueOf:as:' ].
	names asSet do: [ :each |
		(self isValidSlotName: each) ifFalse: [ problems add: each , ' cannot be an instance variable of ' , aModel className ] ]
]

{ #category : 'generating' }
DLDomainGenerator >> classModels [

	^ schema entities
		  select: [ :each | self hasClass: each ]
		  thenCollect: [ :each | DLDomainClassModel generator: self entity: each ]
]

{ #category : 'naming' }
DLDomainGenerator >> classNameOf: anEntity [

	^ prefix , (self identifierFrom: anEntity name) capitalized
]

{ #category : 'installing' }
DLDomainGenerator >> compile: aString in: aClass [

	aClass compile: aString classified: self generatedProtocol
]

{ #category : 'installing' }
DLDomainGenerator >> compileAll: associations in: aClass [
	"Replace the generated methods of aClass. A method that the user wrote, or moved to another protocol, is kept."

	(aClass methods select: [ :each | each protocolName asString = self generatedProtocol ]) do: [ :each |
		aClass removeSelector: each selector ].
	associations do: [ :each |
		(aClass includesSelector: each key) ifFalse: [ self compile: each value in: aClass ] ]
]

{ #category : 'checking' }
DLDomainGenerator >> duplicatesIn: aCollection [

	| bag |
	bag := aCollection asBag.
	^ aCollection asSet select: [ :each | (bag occurrencesOf: each) > 1 ]
]

{ #category : 'accessing' }
DLDomainGenerator >> environment [

	^ Smalltalk globals
]

{ #category : 'generating' }
DLDomainGenerator >> generate [
	"Answer the class of the importer. Signal a DLGenerationError, and generate nothing, when there are problems."

	| problems models importer |
	problems := self problems.
	problems ifNotEmpty: [ DLGenerationError signal: ('; ' join: problems) ].
	models := self classModels.
	models do: [ :each | self installClassNamed: each className superclass: Object slots: each slotNames comment: each comment ].
	importer := self installClassNamed: self importerName superclass: DLImporter slots: #( ) comment: self importerComment.
	models do: [ :each | self compileAll: each methodSources in: (self environment at: each className asSymbol) ].
	self compileAll: self importerSources in: importer.
	self compileAll: { (#schemaSource -> ('schemaSource' , String cr , String cr , String tab , '^ ' , schemaSource printString)) } in: importer class.
	^ importer
]

{ #category : 'accessing' }
DLDomainGenerator >> generatedProtocol [

	^ 'generated'
]

{ #category : 'testing' }
DLDomainGenerator >> hasClass: anEntity [
	"Answer whether anEntity needs a class. Otherwise its value is enough, and it is held by its parent."

	^ anEntity name = schema rootName or: [
			  anEntity containments isNotEmpty or: [ anEntity isOpen or: [ schema isReferred: anEntity ] ] ]
]

{ #category : 'naming' }
DLDomainGenerator >> identifierFrom: aString [
	"The names of a schema may contain hyphens: science-fiction becomes scienceFiction."

	| parts |
	parts := aString substrings: '-'.
	^ String streamContents: [ :stream |
			  stream nextPutAll: parts first.
			  parts allButFirstDo: [ :each | stream nextPutAll: each capitalized ] ]
]

{ #category : 'naming' }
DLDomainGenerator >> importSelectorOf: anEntity [

	^ 'import' , (self identifierFrom: anEntity name) capitalized , ':'
]

{ #category : 'generating' }
DLDomainGenerator >> importerComment [

	^ 'I import the documents of the DLittle schema `' , schema name , '`. Send me `importString:`.' , String cr , 'I was generated by `DLDomainGenerator`.'
]

{ #category : 'naming' }
DLDomainGenerator >> importerName [

	^ prefix , (self identifierFrom: schema name) capitalized , 'Importer'
]

{ #category : 'generating' }
DLDomainGenerator >> importerSources [

	| root |
	root := 'importRoot: aNode' , String cr , String cr , String tab , '^ self ' , (self importSelectorOf: schema rootEntity) , ' aNode'.
	^ (self classModels collect: [ :each | (self importSelectorOf: each entity) asSymbol -> each importSource ]) , { (#importRoot: -> root) }
]

{ #category : 'initialization' }
DLDomainGenerator >> initialize [

	super initialize.
	prefix := ''.
	valueNames := Dictionary new.
	slotNames := Dictionary new
]

{ #category : 'installing' }
DLDomainGenerator >> install: aClassBuilder [

	^ aClassBuilder install
]

{ #category : 'installing' }
DLDomainGenerator >> installClassNamed: aString superclass: aClass slots: aCollection comment: aComment [
	"The comment of an existing class is kept: the user may have changed it."

	| existing |
	existing := self environment at: aString asSymbol ifAbsent: [ nil ].
	^ self install: ((aClass << aString asSymbol)
			   slots: (aCollection collect: [ :each | each asSymbol ]);
			   package: packageName;
			   comment: ((existing isNotNil and: [ existing hasComment ])
					    ifTrue: [ existing comment ]
					    ifFalse: [ aComment ]);
			   yourself)
]

{ #category : 'checking' }
DLDomainGenerator >> isValidSlotName: aString [
	"The accessors of class, hash, etc. would break the objects."

	^ (aString matchesRegex: '[a-z_][A-Za-z0-9_]*') and: [
		  (#( 'self' 'super' 'true' 'false' 'nil' 'thisContext' 'thisProcess' 'class' 'hash' 'initialize' 'yourself' ) includes: aString) not ]
]

{ #category : 'configuring' }
DLDomainGenerator >> nameSlotOf: anEntityName as: aString [
	"Name aString the instance variable holding anEntityName in the classes that contain it. By default it is the key of the entity, in the plural for a collection."

	slotNames at: anEntityName put: aString
]

{ #category : 'configuring' }
DLDomainGenerator >> nameValueOf: anEntityName as: aString [
	"Name aString the instance variable holding the value of anEntityName in its own class. By default it is the key of the entity."

	valueNames at: anEntityName put: aString
]

{ #category : 'configuring' }
DLDomainGenerator >> packageName: aString [

	packageName := aString
]

{ #category : 'naming' }
DLDomainGenerator >> pluralOf: aString [

	(aString endsWith: 's') ifTrue: [ ^ aString ].
	(aString size > 1 and: [ aString last = $y and: [ (aString at: aString size - 1) isVowel not ] ]) ifTrue: [ ^ aString allButLast , 'ies' ].
	^ aString , 's'
]

{ #category : 'configuring' }
DLDomainGenerator >> prefix: aString [
	"The names of all the generated classes start with aString."

	prefix := aString
]

{ #category : 'checking' }
DLDomainGenerator >> problems [
	"Answer the descriptions of what prevents the generation, empty when it is possible."

	| problems |
	schema ifNil: [ ^ #( 'there is no schema' ) ].
	packageName ifNil: [ ^ #( 'there is no package name' ) ].
	problems := OrderedCollection new.
	self checkOverridesIn: problems.
	self checkClassNamesIn: problems.
	self checkImportSelectorsIn: problems.
	self classModels do: [ :each | self checkSlotsOf: each in: problems ].
	^ problems
]

{ #category : 'accessing' }
DLDomainGenerator >> schema [

	^ schema
]

{ #category : 'configuring' }
DLDomainGenerator >> schemaSource: aString [
	"Signal a DLSchemaError when the schema has problems."

	schemaSource := (aString copyReplaceAll: String crlf with: String cr) copyReplaceAll: String lf with: String cr.
	schema := DLSchema fromString: schemaSource
]

{ #category : 'naming' }
DLDomainGenerator >> slotNameOf: aContainment [

	| entity name |
	entity := schema entityNamed: aContainment entityName.
	^ slotNames at: entity name ifAbsent: [
			  name := self variableNameFrom: entity key.
			  aContainment isCollection
				  ifTrue: [ self pluralOf: name ]
				  ifFalse: [ name ] ]
]

{ #category : 'naming' }
DLDomainGenerator >> valueSlotNameOf: anEntity [

	^ valueNames at: anEntity name ifAbsent: [ self variableNameFrom: anEntity key ]
]

{ #category : 'naming' }
DLDomainGenerator >> variableNameFrom: aString [

	^ (self identifierFrom: aString) uncapitalized
]
