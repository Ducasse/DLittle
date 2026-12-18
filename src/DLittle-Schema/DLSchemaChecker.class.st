"
I check the rules of a schema that its self-description cannot express: references resolve (6), bases are built-in (9), choices and aliases are consistent (10), contained keys are unique (11), an entity has either a value type or a reference, to an entity with a value (17).

For example, in the library schema, the self-description accepts:

```
(entity: Serie (key: serie) (value: string)
	(contains: Bok (occurs: oneOrMore)))
```

since `Bok` is a valid name. I report that no entity has this name:

```
Rule 6: entity Serie contains the unknown entity Bok
```

## Examples

```
DLSchemaChecker exampleTypo
```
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
	"Inspect the problem of the library schema when Serie contains Bok: no entity has this name. The self-description cannot detect it, since Bok is a valid name."

	<example>
	(self instanceDefault check: (DLSchema buildFrom: (DLittleLParser parse: DLSchema librarySchemaSourceWithTypo))) inspect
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
	"Answer the issues of aSchema, whose structure is already valid against the meta-schema."

	schema := aSchema.
	issues := OrderedCollection new.
	self
		checkDeclarationNames;
		checkRoot;
		checkEntities;
		checkTypes.
	^ issues
]

{ #category : 'checking' }
DLSchemaChecker >> checkDeclarationNames [

	self reportDuplicates: (schema entities collect: [ :each | each name ]) kind: 'entity'.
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
			(schema entityNamed: each entityName)
				ifNil: [ self addIssue: 'entity ' , anEntity name , ' contains the unknown entity ' , each entityName rule: 6 ]
				ifNotNil: [ :contained |
						(keys includes: contained key)
							ifTrue: [ self addIssue: 'entity ' , anEntity name , ' contains two entities with the key ' , contained key rule: 11 ]
							ifFalse: [ keys add: contained key ] ] ]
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
DLSchemaChecker >> checkRoot [

	(schema entityNamed: schema rootName) ifNil: [ self addIssue: 'root ' , schema rootName , ' is not a declared entity' rule: 6 ]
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
