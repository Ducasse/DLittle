"
I check the rules of a schema that its self-description cannot express. The self-description declares `root:` and `contains:` with `(refers: Entity)`, so the generic validator already reports a contained entity that is not declared (`Rule 17: contains 'Bok' in entity 'Serie' refers to no Entity`) and an entity declared twice. What remains for me are names of types, which are not all nodes of the schema (built-in types), and rules about values. `DLSchema class>>problemsInNode:` uses me once the schema is valid against its self-description.

Each example below changes the library schema (`DLSchema librarySchemaSource`), or the schema with references of `DLSchemaTestCase>>sharedAuthorsSchemaSource`, and shows what I report.

### Rule 6: references resolve

A value type must be a built-in or a declared type, and an entity named by `refers:` must be declared. `genres` is a valid name, but no type has it:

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
	(choice: SF) (choice: fantaisie)
	(alias: scifi (for: SciFi)))
```

```
Rule 10: alias scifi of type genre stands for 'SciFi' which is not a valid value of the type
```

### Rule 11: contained keys are unique

Two entities contained by the same entity cannot have the same key, otherwise the validator could not tell which one a node is. Here `(price: 1)` could be a `Price` or a `Cost`:

```
(entity: Book (key: title) (value: string)
	(contains: Read) (contains: Style) (contains: Price) (contains: Cost))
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

And a reference designates a node by its value, so the entity it refers to must have one. `Authors` groups authors and has no value:

```
(entity: Authors (key: authors)
	(contains: AuthorRef (occurs: oneOrMore))
	(contains: Serie (occurs: oneOrMore)))
(entity: AuthorRef (key: author) (refers: Authors))
```

```
Rule 17: entity AuthorRef refers to Authors which has no value
```

The test `DLSchemaTest>>testIssuesOfTheCheckerComment` checks these messages.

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
	"Answer the issues of aSchema, whose structure is already valid against the meta-schema.
	The meta-schema already checks that root and contains name declared entities and that entity names are unique."

	schema := aSchema.
	issues := OrderedCollection new.
	self
		checkDeclarationNames;
		checkEntities;
		checkTypes.
	^ issues
]

{ #category : 'checking' }
DLSchemaChecker >> checkDeclarationNames [

	self reportDuplicates: (schema types collect: [ :each | each name ]) kind: 'type'.
	schema types do: [ :each |
		(schema isBuiltinType: each name) ifTrue: [ self addIssue: 'type ' , each name , ' redefines a built-in type' rule: 4 ] ]
]

{ #category : 'checking' }
DLSchemaChecker >> checkEntities [

	schema entities do: [ :each | self checkEntity: each ]
]

{ #category : 'checking' }
DLSchemaChecker >> checkEntity: anEntity [

	| keys |
	(anEntity hasValueType and: [ (schema hasType: anEntity valueType) not ]) ifTrue: [
		self addIssue: 'entity ' , anEntity name , ' has the unknown value type ' , anEntity valueType rule: 6 ].
	anEntity isReference ifTrue: [ self checkReferenceOf: anEntity ].
	keys := Set new.
	anEntity containments do: [ :each |
		| contained |
		contained := schema entityNamed: each entityName.
		(keys includes: contained key)
			ifTrue: [ self addIssue: 'entity ' , anEntity name , ' contains two entities with the key ' , contained key rule: 11 ]
			ifFalse: [ keys add: contained key ] ]
]

{ #category : 'checking' }
DLSchemaChecker >> checkReferenceOf: anEntity [

	anEntity hasValueType ifTrue: [
		self addIssue: 'entity ' , anEntity name , ' has both a value type and a reference' rule: 17 ].
	(schema entityNamed: anEntity referredEntityName)
		ifNil: [ self addIssue: 'entity ' , anEntity name , ' refers to the unknown entity ' , anEntity referredEntityName rule: 6 ]
		ifNotNil: [ :referred |
			referred hasValue ifFalse: [
				self addIssue: 'entity ' , anEntity name , ' refers to ' , referred name , ' which has no value' rule: 17 ] ]
]

{ #category : 'checking' }
DLSchemaChecker >> checkType: aType [

	(schema isBuiltinType: aType base) ifFalse: [
			(schema typeNamed: aType base)
				ifNil: [ self addIssue: 'type ' , aType name , ' has the unknown base ' , aType base rule: 6 ]
				ifNotNil: [
						self
							addIssue: 'type ' , aType name , ' is based on the declared type ' , aType base , ' but only built-in types can be a base'
							rule: 9 ].
			^ self ].
	aType choices do: [ :each |
			(DLSchema isValue: each validForBuiltin: aType base) ifFalse: [
				self addIssue: 'choice ' , each , ' of type ' , aType name , ' is not a valid ' , aType base rule: 10 ] ].
	aType aliases do: [ :each |
			(aType acceptsCanonical: each value) ifFalse: [
					self
						addIssue: 'alias ' , each key , ' of type ' , aType name , ' stands for ' , each value printString
							, ' which is not a valid value of the type'
						rule: 10 ] ]
]

{ #category : 'checking' }
DLSchemaChecker >> checkTypes [

	schema types do: [ :each | self checkType: each ]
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
