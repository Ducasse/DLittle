"
I validate a parsed DLittle document against a DLSchema and collect DLSchemaIssues: root (5), values (4), undeclared keys (13, 14), repeated extras (16) and occurrences (2), in any child order (12).


### How to use it:
  
```
schema := DLSchema fromString: aSchemaString.   ""signals DLSchemaError if the schema has problems""
  schema validateString: aDocumentString.          ""answers the problems, empty when the document is valid""
  DLSchema problemsIn: aSchemaString.              ""the problems of a schema, without signalling""
  Each problem is a DLSchemaIssue that prints as Rule 13: ""sere"" is not declared in Author and also gives you the
  offending node.
```

### How a schema is checked

first it is validated as an ordinary document against the self-description (DLSchema
  metaSource). That covers rules 2, 5 and 8, the open value being a boolean, and occurs being one of the four words. Then
  DLSchemaChecker applies the rules the self-description can't express: 6, 9, 10 and 11. The self-description validates
  against itself, and there is a test for that.

Collaborating Classes:

- DLSchema: the entry point, built-in types and self-description.
- DLEntityDeclaration, DLContainment and DLTypeDeclaration: one class per kind of declaration.
- DLSchemaChecker: the checks on a schema.
- DLDocumentValidator: the checks on a data document.
- DLSchemaIssue and DLSchemaError.

Decisions I made that the design didn't cover:
- If a schema's structure is wrong, only the structural problems are reported. For example, a type with no base: hides an unknown contains: until the base is fixed.
- An entity with no (value: …) rejects data nodes that have a value.
- number means an optional minus sign and digits, with an optional decimal part (1, -3, 1.5). name is an identifier
    that may contain - and _.
- Declaring the same entity or type twice is reported under rule 6, and redefining a built-in type under rule 4.
- Storing extras in properties (rule 15) isn't implemented. It belongs to converting documents to Pharo objects, which we postponed. The validator only accepts extras in open entities and rejects repeated ones (rules 14 and 16).




"
Class {
	#name : 'DLDocumentValidator',
	#superclass : 'Object',
	#instVars : [
		'schema',
		'issues'
	],
	#category : 'DLittle-Schema',
	#package : 'DLittle-Schema'
}

{ #category : 'private' }
DLDocumentValidator >> addIssue: aString rule: aNumber node: aNode [

	issues add: (DLSchemaIssue rule: aNumber message: aString node: aNode)
]

{ #category : 'accessing' }
DLDocumentValidator >> schema: aSchema [

	schema := aSchema
]

{ #category : 'validating' }
DLDocumentValidator >> validate: aNode [
	"Answer the issues of the parsed document aNode."

	| root |
	issues := OrderedCollection new.
	root := schema rootEntity.
	aNode key = root key
		ifTrue: [ self validate: aNode as: root ]
		ifFalse: [
				self
					addIssue:
					'document starts with ' , aNode key printString , ' but the root entity ' , root name , ' expects ' , root key printString
					rule: 5
					node: aNode ].
	^ issues
]

{ #category : 'validating' }
DLDocumentValidator >> validate: aNode as: anEntity [

	self validateValueOf: aNode as: anEntity.
	self validateChildrenOf: aNode as: anEntity
]

{ #category : 'validating' }
DLDocumentValidator >> validateChildrenOf: aNode as: anEntity [
	"Children may come in any order: only how often each contained entity occurs is checked."

	| counts extras |
	counts := Dictionary new.
	extras := Set new.
	aNode restDo: [ :child |
			(schema containmentOf: anEntity forKey: child key)
				ifNil: [
						self
							validateExtra: child
							in: aNode
							as: anEntity
							seen: extras ]
				ifNotNil: [ :containment |
						counts at: containment put: (counts at: containment ifAbsent: [ 0 ]) + 1.
						self validate: child as: (schema entityNamed: containment entityName) ] ].
	anEntity containments do: [ :containment |
			| count |
			count := counts at: containment ifAbsent: [ 0 ].
			(containment acceptsCount: count) ifFalse: [
					self
						addIssue:
							aNode key , ' has ' , count printString , ' ' , (schema entityNamed: containment entityName) key , ' but expects '
							, containment occurs
						rule: 2
						node: aNode ] ]
]

{ #category : 'validating' }
DLDocumentValidator >> validateExtra: aChild in: aNode as: anEntity seen: aSet [
	"aChild has a key anEntity does not declare: it is only accepted, unchecked, in an open entity, once."

	anEntity isOpen ifFalse: [
		^ self addIssue: aChild key printString , ' is not declared in ' , anEntity name rule: 13 node: aChild ].
	(aSet includes: aChild key) ifTrue: [
		^ self addIssue: 'extra key ' , aChild key printString , ' appears more than once in ' , aNode key rule: 16 node: aChild ].
	aSet add: aChild key
]

{ #category : 'validating' }
DLDocumentValidator >> validateValueOf: aNode as: anEntity [

	anEntity hasValue ifFalse: [
			aNode value ifNotNil: [
				self addIssue: anEntity name , ' declares no value but ' , aNode key , ' has ' , aNode value printString rule: 4 node: aNode ].
			^ self ].
	(schema isValue: aNode value validForType: anEntity valueType) ifFalse: [
		self addIssue: aNode value printString , ' is not a valid ' , anEntity valueType , ' for ' , aNode key rule: 4 node: aNode ]
]
