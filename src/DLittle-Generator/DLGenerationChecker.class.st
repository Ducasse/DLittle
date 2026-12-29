"
I check that a correct schema can become classes, with the names chosen in a `DLDomainGenerator`. My key message is `check:`, which answers the descriptions of all the problems.

For example, a library contains `Author`, whose key `author` becomes the plural `authors`, and `Authors`, whose key is `authors`. The schema is correct and its documents can be validated, but the class of the library cannot be generated:

```
LibLibrary would have several instance variables named authors, for Author (key author) and Authors (key authors): rename one of them, for example with nameSlotOf: 'Authors' as: '...'
```

## Examples

```
DLGenerationChecker exampleCollision
```

## Design Rationale

- I am not a part of `DLSchemaChecker`, which tells whether a schema is correct. My problems matter only to generate code: someone who only validates documents must not get an error about instance variables.
- My answer does not depend only on the schema. The same schema may have a problem with some names or some prefix, and none with others.
- I report the entities whose values refer to each other in a circle: their objects have no text, so they could not be exported.
- I propose a renaming but never apply it: only the user knows a good name.

## Usage

`DLDomainGenerator>>problems` creates me and sends me `check:` with the generator. `DLDomainGenerator>>generate` generates nothing when I find a problem. I do not stop at the first one, except when the generator has no schema or no package name. I do not change the generator.
"
Class {
	#name : 'DLGenerationChecker',
	#superclass : 'Object',
	#instVars : [
		'generator',
		'problems'
	],
	#category : 'DLittle-Generator',
	#package : 'DLittle-Generator'
}

{ #category : 'examples' }
DLGenerationChecker class >> exampleCollision [
	"Inspect the problem of the library when the title of a book is renamed price: a book already has a price."

	<example>
	| generator |
	generator := DLDomainGenerator instanceLibrary.
	generator nameValueOf: 'Book' as: 'price'.
	(self instanceDefault check: generator) inspect
]

{ #category : 'instances' }
DLGenerationChecker class >> instanceDefault [

	<sampleInstance>
	^ self new
]

{ #category : 'checking' }
DLGenerationChecker >> addProblem: aString [

	problems add: aString
]

{ #category : 'checking' }
DLGenerationChecker >> check: aGenerator [
	"Answer the descriptions of what prevents aGenerator from generating, empty when nothing does."

	generator := aGenerator.
	problems := OrderedCollection new.
	generator schema ifNil: [ ^ #( 'there is no schema' ) ].
	generator packageName ifNil: [ ^ #( 'there is no package name' ) ].
	self
		checkRenamedEntities;
		checkCircularReferences;
		checkClassNames;
		checkImportSelectors;
		checkExportSelectors;
		checkSlots.
	^ problems
]

{ #category : 'checking' }
DLGenerationChecker >> checkCircularReferences [
	"The exporter writes a reference with the value of its target, which must end with a text."

	generator schema entities do: [ :each |
		(self circleFrom: each) ifNotEmpty: [ :circle | self reportCircle: circle ] ]
]

{ #category : 'checking' }
DLGenerationChecker >> checkClassNames [

	| names |
	names := (generator classModels collect: [ :each | each className ]) , { generator importerName. generator exporterName }.
	(self duplicatesIn: names) do: [ :each | self addProblem: 'two classes would be named ' , each ].
	names asSet do: [ :each | self checkPackageOfClassNamed: each ]
]

{ #category : 'checking' }
DLGenerationChecker >> checkExportSelectors [

	generator classModels do: [ :each |
		| selector |
		selector := generator exportSelectorOf: each entity.
		(DLExporter includesSelector: selector asSymbol) ifTrue: [
			self addProblem: 'the export method ' , selector , ' would override the one of DLExporter' ] ]
]

{ #category : 'checking' }
DLGenerationChecker >> checkImportSelectors [

	generator classModels do: [ :each |
		| selector |
		selector := generator importSelectorOf: each entity.
		(DLImporter includesSelector: selector asSymbol) ifTrue: [
			self addProblem: 'the import method ' , selector , ' would override the one of DLImporter' ] ]
]

{ #category : 'checking' }
DLGenerationChecker >> checkPackageOfClassNamed: aString [
	"A class of another package must not be replaced."

	generator environment at: aString asSymbol ifPresent: [ :existing |
		(existing isBehavior and: [ existing package name asString = generator packageName asString ]) ifFalse: [
			self addProblem: aString , ' already exists outside the package ' , generator packageName , ': use another prefix' ] ]
]

{ #category : 'checking' }
DLGenerationChecker >> checkRenamedEntities [

	generator renamedEntityNames do: [ :each |
		(generator schema entityNamed: each) ifNil: [ self addProblem: 'a name is given for the unknown entity ' , each ] ]
]

{ #category : 'checking' }
DLGenerationChecker >> checkSlots [

	generator classModels do: [ :each | self checkSlotsOf: each ]
]

{ #category : 'checking' }
DLGenerationChecker >> checkSlotsOf: aModel [

	| names |
	names := aModel slotNames.
	(self duplicatesIn: names) do: [ :each | self reportCollisionOf: each in: aModel ].
	names asSet do: [ :each |
		(self isValidSlotName: each) ifFalse: [ self addProblem: each , ' cannot be an instance variable of ' , aModel className ] ].
	aModel sharingMethodNames select: [ :each | names includes: each ] thenDo: [ :each |
		self addProblem: aModel className , ' would have an instance variable and a computed method named ' , each
			, ': rename the variable with nameSlotOf:as: or nameValueOf:as:' ]
]

{ #category : 'checking' }
DLGenerationChecker >> circleFrom: anEntity [
	"Answer the entities met by following the references from anEntity back to it, empty when they do not come back."

	| circle current |
	circle := OrderedCollection new.
	current := anEntity.
	[ current isReference and: [ (circle includes: current) not ] ] whileTrue: [
			circle add: current.
			current := generator schema entityNamed: current referredEntityName ].
	^ current = anEntity
		  ifTrue: [ circle ]
		  ifFalse: [ #( ) ]
]

{ #category : 'reporting' }
DLGenerationChecker >> describe: anEntity [

	^ anEntity name , ' (key ' , anEntity key , ')'
]

{ #category : 'checking' }
DLGenerationChecker >> duplicatesIn: aCollection [

	| bag |
	bag := aCollection asBag.
	^ aCollection asSet select: [ :each | (bag occurrencesOf: each) > 1 ]
]

{ #category : 'checking' }
DLGenerationChecker >> isValidSlotName: aString [
	"The accessors of class, hash, etc. would break the objects."

	^ (aString matchesRegex: '[a-z_][A-Za-z0-9_]*') and: [
		  (#( 'self' 'super' 'true' 'false' 'nil' 'thisContext' 'thisProcess' 'class' 'hash' 'initialize' 'yourself' ) includes: aString) not ]
]

{ #category : 'checking' }
DLGenerationChecker >> isValueOf: aModel namedAs: aString [

	^ aModel entity hasValue and: [ aModel valueSlotName = aString ]
]

{ #category : 'reporting' }
DLGenerationChecker >> originsOf: aString in: aModel [
	"Describe what the class of aModel would hold in the instance variable aString."

	| origins |
	origins := OrderedCollection new.
	(self isValueOf: aModel namedAs: aString) ifTrue: [ origins add: 'the value of ' , aModel entity name ].
	origins addAll: ((aModel entitiesInSlot: aString) collect: [ :each | self describe: each ]).
	(aModel entity isOpen and: [ aString = 'properties' ]) ifTrue: [ origins add: 'the undeclared children' ].
	origins addAll: ((self ownersOf: aModel namedAs: aString) collect: [ :each | 'the ' , each name , ' nodes that refer to it' ]).
	^ origins
]

{ #category : 'reporting' }
DLGenerationChecker >> ownersOf: aModel namedAs: aString [
	"Answer the entities that the class of aModel knows under the name aString because of sharedBy:."

	^ aModel sharingOwners select: [ :each | (generator backLinkNameOf: each) = aString ]
]

{ #category : 'reporting' }
DLGenerationChecker >> renamingOf: aString in: aModel [
	"Answer the message that removes the collision by renaming a contained entity or one that shares its children, or the value when there is none."

	| entities |
	entities := (aModel entitiesInSlot: aString) , (self ownersOf: aModel namedAs: aString).
	^ entities
		  ifEmpty: [ 'nameValueOf: ' , aModel entity name printString , ' as: ''...''' ]
		  ifNotEmpty: [ 'nameSlotOf: ' , entities last name printString , ' as: ''...''' ]
]

{ #category : 'checking' }
DLGenerationChecker >> reportCircle: entities [

	self addProblem: (String streamContents: [ :stream |
			 stream << 'the value of ' << entities first name << ' has no text: '.
			 entities do: [ :each | stream << each name << ' refers to ' << each referredEntityName ] separatedBy: [ stream << ', ' ] ])
]

{ #category : 'checking' }
DLGenerationChecker >> reportCollisionOf: aString in: aModel [

	self addProblem: (String streamContents: [ :stream |
			 stream << aModel className << ' would have several instance variables named ' << aString << ', for '.
			 (self originsOf: aString in: aModel) do: [ :each | stream << each ] separatedBy: [ stream << ' and ' ].
			 stream << ': rename one of them, for example with ' << (self renamingOf: aString in: aModel) ])
]
