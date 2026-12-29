"
I represent a node of a `DLDocumentModel` with what the schema says about it. My `fields` are edited in a form and my `children` in a tree or a table.

## Examples

```
DLNodeModel instanceBook
```

## Design Rationale

- A parsed node (`DLList`) knows neither its parent nor its entity. I add them without changing the parser.
- A node that the schema does not declare has no entity and no fields, but it is shown, so that it can be removed.

## Usage

`DLDocumentModel` and I create instances each time they are asked for, and nobody keeps them up to date. Two of them are equal when they stand for the same parsed node: this is how the widgets find their selection again.
"
Class {
	#name : 'DLNodeModel',
	#superclass : 'Object',
	#instVars : [
		'document',
		'parent',
		'node',
		'entity'
	],
	#category : 'DLittle-UI-Model',
	#package : 'DLittle-UI',
	#tag : 'Model'
}

{ #category : 'instance creation' }
DLNodeModel class >> document: aDocumentModel parent: aNodeModel node: aNode entity: anEntity [
	"anEntity is nil when the schema does not declare the node."

	^ self new setDocument: aDocumentModel parent: aNodeModel node: aNode entity: anEntity
]

{ #category : 'instances' }
DLNodeModel class >> instanceBook [

	<sampleInstance>
	^ (DLDocumentModel instanceLibrary collectionNamed: 'Book') first
]

{ #category : 'comparing' }
DLNodeModel >> = anObject [

	^ self class = anObject class and: [ node == anObject node ]
]

{ #category : 'adding' }
DLNodeModel >> addChild: aContainment [
	"Answer the new child, which has no value yet."

	| childEntity child |
	childEntity := document schema entityOf: aContainment.
	child := DLList new key: childEntity key value: nil.
	node addPairToRest: child.
	^ self class document: document parent: self node: child entity: childEntity
]

{ #category : 'adding' }
DLNodeModel >> addableContainments [
	"Answer the declarations of the children that can be added now, without the fields."

	self isDeclared ifFalse: [ ^ #(  ) ].
	^ entity containments select: [ :each |
		  (document isField: each) not and: [ each acceptsCount: (self countOf: each) + 1 ] ]
]

{ #category : 'accessing' }
DLNodeModel >> allChildren [

	^ node rest asArray collect: [ :each |
		  self class
			  document: document
			  parent: self
			  node: each
			  entity: ((self containmentOf: each) ifNotNil: [ :containment | document schema entityOf: containment ]) ]
]

{ #category : 'iterating' }
DLNodeModel >> allNodesDo: aBlock [
	"Evaluate aBlock with me and all the nodes below me, fields included."

	aBlock value: self.
	self allChildren do: [ :each | each allNodesDo: aBlock ]
]

{ #category : 'private' }
DLNodeModel >> basicValue: aString [

	node value: aString
]

{ #category : 'accessing' }
DLNodeModel >> children [
	"Answer the nodes that have a place of their own, and not the ones edited as my fields. A field given twice stays among them, to be removed."

	| seen |
	seen := Set new.
	^ self allChildren select: [ :each |
		  | containment |
		  containment := self containmentOf: each node.
		  (containment isNil or: [ (document isField: containment) not or: [ seen includes: containment ] ]) or: [
			  seen add: containment.
			  false ] ]
]

{ #category : 'private' }
DLNodeModel >> containmentOf: aNode [

	^ self isDeclared ifTrue: [ document schema containmentOf: entity forKey: aNode key ]
]

{ #category : 'private' }
DLNodeModel >> countOf: aContainment [

	^ node rest count: [ :each | (self containmentOf: each) == aContainment ]
]

{ #category : 'accessing' }
DLNodeModel >> description [
	"Answer my label. When I have no value, the nodes I mention tell me apart from the others."

	| mentions |
	self value ifNotNil: [ ^ self label ].
	mentions := self children select: [ :each | each isMention and: [ each value isNotNil ] ].
	^ mentions
		  ifEmpty: [ self label ]
		  ifNotEmpty: [ self label , ': ' , ('; ' join: (mentions collect: [ :each | each value ])) ]
]

{ #category : 'accessing' }
DLNodeModel >> document [

	^ document
]

{ #category : 'accessing' }
DLNodeModel >> entity [

	^ entity
]

{ #category : 'accessing' }
DLNodeModel >> fieldLabeled: aString [
	"Answer nil when I have no such field."

	^ self fields detect: [ :each | each label = aString ] ifNone: [ nil ]
]

{ #category : 'accessing' }
DLNodeModel >> fields [

	^ self isDeclared
		  ifTrue: [ document fieldsOf: self ]
		  ifFalse: [ #(  ) ]
]

{ #category : 'comparing' }
DLNodeModel >> hash [

	^ node identityHash
]

{ #category : 'testing' }
DLNodeModel >> isDeclared [
	"Answer whether the schema describes me: the content of an open entity and mistakes are not."

	^ entity isNotNil
]

{ #category : 'testing' }
DLNodeModel >> isMention [
	"Answer whether I only stand for a node introduced elsewhere, as declared by (reference)."

	^ self isReference and: [ entity name = entity referredEntityName ]
]

{ #category : 'testing' }
DLNodeModel >> isReference [

	^ self isDeclared and: [ entity isReference ]
]

{ #category : 'testing' }
DLNodeModel >> isRoot [

	^ parent isNil
]

{ #category : 'accessing' }
DLNodeModel >> label [

	^ node value ifNil: [ node key ] ifNotNil: [ :value | node key , ' ' , value ]
]

{ #category : 'accessing' }
DLNodeModel >> location [
	"Answer the values of the nodes above me, without the root, which is always the same."

	self isRoot ifTrue: [ ^ '' ].
	^ ' > ' join: (parent path allButFirst collect: [ :each | each value ifNil: [ each description ] ])
]

{ #category : 'testing' }
DLNodeModel >> matches: aString [
	"Answer whether aString occurs in my key, my value or one of my fields."

	^ (self label includesSubstring: aString caseSensitive: false) or: [
		  self fields anySatisfy: [ :each | each value isNotNil and: [ each value includesSubstring: aString caseSensitive: false ] ] ]
]

{ #category : 'accessing' }
DLNodeModel >> node [

	^ node
]

{ #category : 'accessing' }
DLNodeModel >> parent [

	^ parent
]

{ #category : 'accessing' }
DLNodeModel >> path [
	"Answer the nodes from the root to me."

	^ parent ifNil: [ { self } ] ifNotNil: [ parent path , { self } ]
]

{ #category : 'printing' }
DLNodeModel >> printOn: aStream [

	super printOn: aStream.
	aStream << ' ' << self label
]

{ #category : 'removing' }
DLNodeModel >> remove [

	parent node removeFromRest: node
]

{ #category : 'initialization' }
DLNodeModel >> setDocument: aDocumentModel parent: aNodeModel node: aNode entity: anEntity [

	document := aDocumentModel.
	parent := aNodeModel.
	node := aNode.
	entity := anEntity
]

{ #category : 'accessing' }
DLNodeModel >> value [

	^ node value
]

{ #category : 'accessing' }
DLNodeModel >> value: aString [
	"An empty text is no value. When I have an identity, my mentions follow."

	| newValue |
	newValue := aString isEmptyOrNil ifFalse: [ aString ].
	(self isDeclared and: [ entity hasIdentity and: [ newValue isNotNil ] ])
		ifTrue: [ document rename: self to: newValue ]
		ifFalse: [ self basicValue: newValue ]
]

{ #category : 'iterating' }
DLNodeModel >> withDescendantsDo: aBlock [
	"Evaluate aBlock with me and the nodes below me that have a place of their own."

	aBlock value: self.
	self children do: [ :each | each withDescendantsDo: aBlock ]
]
