"
I check the rules of a schema that its self-description cannot express. The self-description declares `root:`, `contains:`, `refers:` and `sharedBy:` with `(refers: Entity)`, so the generic validator already reports an entity that is not declared (`Rule 17: contains 'Bok' in entity 'Serie' refers to no Entity`) and an entity declared twice. What remains for me are names of types, which are not all nodes of the schema (built-in types), and rules about values. `DLSchema class>>problemsInNode:` adds my issues to those of the self-description, so that all of them are reported together. The structure of the schema may therefore be wrong: I skip what is missing, not declared or not a name, since it is already reported.

Each example below changes the library schema (`DLSchema librarySchemaSource`), or the schema with references of `DLSchemaTestCase>>sharedAuthorsSchemaSource`, and shows what I report.

### Rule 6: value types are declared

A value type must be a built-in or a declared type. `genres` is a valid name, but no type has it:

```
(entity: Style (key: style) (value: genres))
```

```
Rule 6: entity Style has the unknown value type genres
```

### Rule 9: bases are built-in

A type is based on `string`, `number`, `boolean` or `name`, never on another declared type:

```
(type: answer (base: boolean)
	(alias: yes (for: true)) (alias: no (for: false)))
(type: yesNo (base: answer))
```

```
Rule 9: type yesNo is based on the declared type answer but only built-in types can be a base
```

### Rule 10: choices and aliases are consistent

A choice must be a valid value of the base, and an alias must stand for a valid value of the type. Here `SciFi` is not one of the choices:

```
(type: genre (base: string)
	(choice: SF) (choice: fantaisie) (choice: horror)
	(alias: scifi (for: SciFi)))
```

```
Rule 10: alias scifi of type genre stands for 'SciFi' which is not a valid value of the type
```

### Rule 11: contained keys are unique

Two entities contained by the same entity cannot have the same key, otherwise the validator could not tell which one a node is. Here `(price: 1)` could be a `Price` or a `Cost`:

```
(entity: Book (key: title) (value: string)
	(contains: Read) (contains: Style (occurs: optional))
	(contains: Price) (contains: Cost))
(entity: Price (key: price) (value: number))
(entity: Cost (key: price) (value: number))
```

```
Rule 11: entity Book contains two entities with the key price
```

### Rule 17: a value type or a reference, to an entity with a value

The value of an entity is either of a type or a reference, not both:

```
(entity: AuthorRef (key: author) (value: string) (refers: Author))
```

```
Rule 17: entity AuthorRef has both a value type and a reference
```

And a reference designates exactly one node, so the entity it refers to must have an identity. Two authors may each have a serie named `books`, so `Serie` has none:

```
(entity: Serie (key: serie) (value: string)
	(contains: Book (occurs: oneOrMore)))
(entity: AuthorRef (key: author) (refers: Serie))
```

```
Rule 17: entity AuthorRef refers to Serie which has no identity
```

### Rule 18: children are shared by references

`sharedBy:` names a reference contained beside the shared children, and the entity it refers to must contain several of them. With `(sharedBy: Book)`, then `(sharedBy: Serie)`, and then an `Author` with at most one `Serie`:

```
Rule 18: entity Authors shares Serie by Book which it does not contain
Rule 18: entity Authors shares Serie by Serie which is not a reference
Rule 18: entity Authors shares Serie with Author which does not contain several Serie
```

### Rule 19: an identity is a value

The value of a node designates it, so an entity without value cannot have an identity. With `(entity: Authors (key: authors) (identity) ...)`:

```
Rule 19: entity Authors has an identity but no value
```

The test `DLSchemaTest>>testIssuesOfTheCheckerComment` checks these messages, and the tests of the protocols `tests - sharing` and `tests - identity` those of rules 18 and 19.

## Examples

```
DLSchemaChecker exampleTypo
```

## Usage

`DLSchema class>>problemsInNode:` creates me and sends me `check:` with the schema. I answer all the issues, as `DLSchemaIssue` instances, and do not stop at the first one. An instance checks one schema at a time.
"
Class {
	#name : 'DLSchemaChecker',
	#superclass : 'Object',
	#instVars : [
		'schema',
		'issues'
	],
	#category : 'DLittle-Schema',
	#package : 'DLittle-Schema'
}

{ #category : 'examples' }
DLSchemaChecker class >> exampleTypo [
	"Inspect the problem of the library schema when Style has the value type genres: no type has this name. The self-description cannot detect it, since built-in types are not nodes of the schema."

	<example>
	(self instanceDefault check: (DLSchema buildFrom: (DLittleLParser parse: DLSchema librarySchemaSourceWithTypeTypo))) inspect
]

{ #category : 'instances' }
DLSchemaChecker class >> instanceDefault [

	<sampleInstance>
	^ self new
]

{ #category : 'private' }
DLSchemaChecker >> addIssue: aString rule: aNumber [

	issues add: (DLSchemaIssue rule: aNumber message: aString node: nil)
]

{ #category : 'checking' }
DLSchemaChecker >> check: aSchema [
	"Answer the issues of aSchema that the meta-schema cannot find.
	The structure of aSchema may be wrong: I skip what is missing or is not a name, since the meta-schema reports it."

	schema := aSchema.
	issues := OrderedCollection new.
	self
		checkDeclarationNames;
		checkEntities;
		checkTypes.
	^ issues
]

{ #category : 'checking' }
DLSchemaChecker >> checkBaseOf: aType [

	(schema typeNamed: aType base)
		ifNil: [ self addIssue: 'type ' , aType name , ' has the unknown base ' , aType base rule: 6 ]
		ifNotNil: [
				self
					addIssue: 'type ' , aType name , ' is based on the declared type ' , aType base , ' but only built-in types can be a base'
					rule: 9 ]
]

{ #category : 'checking' }
DLSchemaChecker >> checkContainedKeysOf: anEntity [

	| keys |
	keys := Set new.
	anEntity containments do: [ :each |
		(schema entityNamed: each entityName) ifNotNil: [ :contained |
			contained key ifNotNil: [ :key |
				(keys includes: key)
					ifTrue: [ self addIssue: 'entity ' , anEntity name , ' contains two entities with the key ' , key rule: 11 ]
					ifFalse: [ keys add: key ] ] ] ]
]

{ #category : 'checking' }
DLSchemaChecker >> checkDeclarationNames [

	self reportDuplicates: (self namedTypes collect: [ :each | each name ]) kind: 'type'.
	self namedTypes do: [ :each |
		(schema isBuiltinType: each name) ifTrue: [ self addIssue: 'type ' , each name , ' redefines a built-in type' rule: 4 ] ]
]

{ #category : 'checking' }
DLSchemaChecker >> checkEntities [

	schema entities do: [ :each | each name ifNotNil: [ self checkEntity: each ] ]
]

{ #category : 'checking' }
DLSchemaChecker >> checkEntity: anEntity [

	((self isName: anEntity valueType) and: [ (schema hasType: anEntity valueType) not ]) ifTrue: [
		self addIssue: 'entity ' , anEntity name , ' has the unknown value type ' , anEntity valueType rule: 6 ].
	(anEntity hasIdentity and: [ anEntity hasValue not ]) ifTrue: [
		self addIssue: 'entity ' , anEntity name , ' has an identity but no value' rule: 19 ].
	anEntity isReference ifTrue: [ self checkReferenceOf: anEntity ].
	anEntity containments select: [ :each | each isReference ] thenDo: [ :each | self checkIdentityOf: each entityName referredBy: anEntity ].
	self checkContainedKeysOf: anEntity.
	self checkSharingOf: anEntity
]

{ #category : 'checking' }
DLSchemaChecker >> checkIdentityOf: anEntityName referredBy: anEntity [

	(schema entityNamed: anEntityName) ifNotNil: [ :referred |
		referred hasIdentity ifFalse: [
			self addIssue: 'entity ' , anEntity name , ' refers to ' , referred name , ' which has no identity' rule: 17 ] ]
]

{ #category : 'checking' }
DLSchemaChecker >> checkReferenceOf: anEntity [

	anEntity hasValueType ifTrue: [
		self addIssue: 'entity ' , anEntity name , ' has both a value type and a reference' rule: 17 ].
	self checkIdentityOf: anEntity referredEntityName referredBy: anEntity
]

{ #category : 'checking' }
DLSchemaChecker >> checkSharingOf: anEntity [

	anEntity containments
		select: [ :each | each isShared and: [ each entityName isNotNil ] ]
		thenDo: [ :each | self checkSharingOf: each in: anEntity ]
]

{ #category : 'checking' }
DLSchemaChecker >> checkSharingOf: aContainment in: anEntity [
	"The entity after sharedBy: is a reference beside the shared children, to an entity that contains several of them."

	| sharing sharedText |
	(schema entityNamed: aContainment sharingEntityName) ifNil: [ ^ self ].
	sharedText := 'entity ' , anEntity name , ' shares ' , aContainment entityName.
	sharing := schema sharingReferenceOf: aContainment in: anEntity.
	sharing ifNil: [
		^ self addIssue: sharedText , ' by ' , aContainment sharingEntityName , ' which it does not contain' rule: 18 ].
	sharing isReference ifFalse: [ ^ self addIssue: sharedText , ' by ' , sharing name , ' which is not a reference' rule: 18 ].
	(schema entityNamed: sharing referredEntityName) ifNotNil: [ :target |
			(target containments anySatisfy: [ :each | each entityName = aContainment entityName and: [ each isCollection ] ]) ifFalse: [
				self addIssue: sharedText , ' with ' , target name , ' which does not contain several ' , aContainment entityName rule: 18 ] ]
]

{ #category : 'checking' }
DLSchemaChecker >> checkType: aType [

	(self isName: aType base) ifFalse: [ ^ self ].
	(schema isBuiltinType: aType base)
		ifTrue: [ self checkValuesOf: aType ]
		ifFalse: [ self checkBaseOf: aType ]
]

{ #category : 'checking' }
DLSchemaChecker >> checkTypes [

	self namedTypes do: [ :each | self checkType: each ]
]

{ #category : 'checking' }
DLSchemaChecker >> checkValuesOf: aType [

	aType choices reject: [ :each | each isNil ] thenDo: [ :each |
			(DLSchema isValue: each validForBuiltin: aType base) ifFalse: [
				self addIssue: 'choice ' , each , ' of type ' , aType name , ' is not a valid ' , aType base rule: 10 ] ].
	aType aliases reject: [ :each | each key isNil or: [ each value isNil ] ] thenDo: [ :each |
			(aType acceptsCanonical: each value) ifFalse: [
					self
						addIssue: 'alias ' , each key , ' of type ' , aType name , ' stands for ' , each value printString
							, ' which is not a valid value of the type'
						rule: 10 ] ]
]

{ #category : 'private' }
DLSchemaChecker >> isName: aString [
	"Answer false for nil too."

	^ DLSchema isValue: aString validForBuiltin: 'name'
]

{ #category : 'private' }
DLSchemaChecker >> namedTypes [

	^ schema types select: [ :each | each name isNotNil ]
]

{ #category : 'private' }
DLSchemaChecker >> reportDuplicates: aCollection kind: aString [

	| seen |
	seen := Set new.
	aCollection do: [ :each |
			(seen includes: each)
				ifTrue: [ self addIssue: aString , ' ' , each , ' is declared more than once' rule: 6 ]
				ifFalse: [ seen add: each ] ]
]
