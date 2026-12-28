"
I check that a parsed DLittle document follows a `DLSchema`. My key message is `validate:`, which answers all the problems as `DLSchemaIssue` instances, and an empty collection when the document is valid.

I report a wrong root (rule 5), wrong values (rule 4), undeclared keys (rule 13), extra keys that are repeated in an open entity (rule 16), wrong numbers of occurrences (rule 2) and wrong references (rule 17).

For example, validating this book against the library schema:

```
(author: Aldiss / Brian
	(serie: helliconia
		(title: L'hiver d'helliconia (read: non) (style: sf) (prise: 1))))
```

answers three issues. Since a book is open, `prise` is accepted as an extra key, and the mistake shows up as a missing price:

```
Rule 4: 'non' is not a valid answer for read
Rule 4: 'sf' is not a valid genre for style
Rule 2: title has 0 price but expects one
```

## Examples

```
DLDocumentValidator exampleMistakes
```

## Design Rationale

- I do not stop at the first problem, so that the author of a document can fix them all at once. Only a wrong root stops me, because nothing below it can be interpreted.
- Children may come in any order (rule 12): I only count them.
- An entity declared without `value:` and `refers:` has no value, so I reject a node that gives it one.
- I accept the undeclared keys of an open entity without checking what they contain (rule 14). `DLImporter` subclasses keep them in the `properties` of the domain object (rule 15).
- A schema is a DLittle document too, so I also validate schemas, against their self-description (`DLSchema class>>metaSource`). `DLSchemaChecker` checks only what the self-description cannot express, and only once I have found no problem.

## Usage

`DLSchema>>validate:` creates me, gives me the schema with `schema:` and sends me `validate:`. Clients use `DLSchema>>validate:` or `DLSchema>>validateString:` rather than me. `DLImporter>>import:` does so before it builds any object.

An instance can validate several documents, one after the other. It should not be shared between processes, since it holds the issues of the current document.

## Implementation Notes

- References are checked once all the nodes are visited, because a reference may come before its definition. A node does not know its parent, so I remember it to say where a wrong reference is.
- The values of an entity that others refer to must be unique, even when no node of the document refers to the repeated one. Values are compared as strings: `1` and `1.0` differ.
"
Class {
	#name : 'DLDocumentValidator',
	#superclass : 'Object',
	#instVars : [
		'schema',
		'issues',
		'definitions',
		'references',
		'parents'
	],
	#category : 'DLittle-Schema',
	#package : 'DLittle-Schema'
}

{ #category : 'examples' }
DLDocumentValidator class >> exampleMistakes [
	"Inspect the three problems of a book of the library: non is not an answer, sf is not a genre, and the price is missing since prise is accepted as an extra."

	<example>
	(self instanceLibrary validate: (DLittleLParser parse: DLSchema libraryDocumentSourceWithMistakes)) inspect
]

{ #category : 'instances' }
DLDocumentValidator class >> instanceLibrary [
	"A validator for the documents of the library example."

	<sampleInstance>
	^ self new
		  schema: DLSchema instanceLibrary;
		  yourself
]

{ #category : 'private' }
DLDocumentValidator >> addIssue: aString rule: aNumber node: aNode [

	issues add: (DLSchemaIssue rule: aNumber message: aString node: aNode)
]

{ #category : 'private' }
DLDocumentValidator >> describe: aNode [
	"Answer how messages designate aNode: title 'Dune', or authors when it has no value."

	^ aNode value ifNil: [ aNode key ] ifNotNil: [ :value | aNode key , ' ' , value printString ]
]

{ #category : 'private' }
DLDocumentValidator >> describeParentOf: aNode [
	"Answer where aNode is, to add to its description. The root has no parent."

	^ parents at: aNode ifPresent: [ :parent | ' in ' , (self describe: parent) ] ifAbsent: [ '' ]
]

{ #category : 'private' }
DLDocumentValidator >> describeWithParent: aNode [

	^ (self describe: aNode) , (self describeParentOf: aNode)
]

{ #category : 'validating' }
DLDocumentValidator >> recordValueOf: aNode as: anEntity [
	"Remember what validateReferences needs, and report a second definition of the same value."

	| values |
	anEntity isReference ifTrue: [ references add: aNode -> anEntity referredEntityName ].
	(schema isReferred: anEntity) ifFalse: [ ^ self ].
	values := definitions at: anEntity name ifAbsentPut: [ Set new ].
	(values includes: aNode value)
		ifTrue: [
			self
				addIssue: (self describeWithParent: aNode) , ' is defined more than once but other nodes refer to ' , anEntity name
				rule: 17
				node: aNode ]
		ifFalse: [ values add: aNode value ]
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
	definitions := Dictionary new.
	references := OrderedCollection new.
	parents := IdentityDictionary new.
	root := schema rootEntity.
	aNode key = root key
		ifTrue: [
				self validate: aNode as: root.
				self validateReferences ]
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
			parents at: child put: aNode.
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
DLDocumentValidator >> validateReference: aNode to: anEntityName [

	((definitions at: anEntityName ifAbsent: [ #( ) ]) includes: aNode value) ifFalse: [
		self addIssue: (self describeWithParent: aNode) , ' refers to no ' , anEntityName rule: 17 node: aNode ]
]

{ #category : 'validating' }
DLDocumentValidator >> validateReferences [
	"A reference may come before its definition: this is done once all the nodes are visited."

	references do: [ :each | self validateReference: each key to: each value ]
]

{ #category : 'validating' }
DLDocumentValidator >> validateValueOf: aNode as: anEntity [

	anEntity hasValue ifFalse: [
			aNode value ifNotNil: [
				self addIssue: anEntity name , ' declares no value but ' , aNode key , ' has ' , aNode value printString rule: 4 node: aNode ].
			^ self ].
	aNode value ifNotNil: [ self recordValueOf: aNode as: anEntity ].
	anEntity isReference ifTrue: [
			aNode value ifNil: [
				self addIssue: (self describeWithParent: aNode) , ' has no value but refers to ' , anEntity referredEntityName rule: 4 node: aNode ].
			^ self ].
	(schema isValue: aNode value validForType: anEntity valueType) ifFalse: [
		self addIssue: aNode value printString , ' is not a valid ' , anEntity valueType , ' for ' , aNode key rule: 4 node: aNode ]
]
