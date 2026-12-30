"
I represent an (entity: ...) declaration: the key that introduces me in data, the type of my value or the entity my value refers to (both nil when I have no value), whether I have an identity, whether I accept undeclared keys, and the entities I contain.

For example, this declaration of the library schema:

```
(entity: Book (key: title) (value: string)
	(open: true)
	(contains: Read) (contains: Style (occurs: optional))
	(contains: Price))
```

says that a node with the key `title` is a book, such as `(title: Dune (read: no) (style: SF) (price: 1))`. Its value is a string, it has exactly one read, at most one style and exactly one price, and it accepts other keys.

In a document, the books are the nodes with the key `title`. The second book has an extra key, `note`, which it accepts because it is open:

```
(serie: helliconia
	(title: Le printemps d'helliconia (read: no) (style: SF) (price: 1))
	(title: L'hiver d'helliconia (read: yes) (style: SF) (price: 1)
		(note: signed copy)))
```

## Examples

```
DLEntityDeclaration instanceBook
```
"
Class {
	#name : 'DLEntityDeclaration',
	#superclass : 'Object',
	#instVars : [
		'name',
		'key',
		'valueType',
		'isOpen',
		'containments',
		'referredEntityName',
		'hasIdentity',
		'comment'
	],
	#category : 'DLittle-Schema',
	#package : 'DLittle-Schema'
}

{ #category : 'instance creation' }
DLEntityDeclaration class >> fromNode: aNode [

	^ self new initializeFrom: aNode
]

{ #category : 'instances' }
DLEntityDeclaration class >> instanceBook [
	"The entity Book of the library example."

	<sampleInstance>
	^ self fromNode: (DLittleLParser parse: '(entity: Book (key: title) (value: string)
		(open: true)
		(contains: Read) (contains: Style (occurs: optional))
		(contains: Price))')
]

{ #category : 'converting' }
DLEntityDeclaration >> asReference [
	"Answer the declaration of the nodes that mention mine, with the same key and nothing but a value."

	^ self class new setReferenceTo: name key: key
]

{ #category : 'accessing' }
DLEntityDeclaration >> comment [
	"Answer what the schema says about me, or nil when it says nothing."

	^ comment
]

{ #category : 'accessing' }
DLEntityDeclaration >> containments [

	^ containments
]

{ #category : 'accessing' }
DLEntityDeclaration >> designation [
	"Answer how messages designate my nodes. A declaration made by asReference has the name of the entity it refers to."

	^ name = referredEntityName
		  ifTrue: [ 'a reference to ' , name ]
		  ifFalse: [ name ]
]

{ #category : 'testing' }
DLEntityDeclaration >> hasIdentity [
	"Answer whether my nodes are objects of their own, designated by their value: this value is unique in a document, and other nodes can refer to it."

	^ hasIdentity
]

{ #category : 'testing' }
DLEntityDeclaration >> hasValue [

	^ self hasValueType or: [ self isReference ]
]

{ #category : 'testing' }
DLEntityDeclaration >> hasValueType [

	^ valueType isNotNil
]

{ #category : 'initialization' }
DLEntityDeclaration >> initialize [

	super initialize.
	isOpen := false.
	hasIdentity := false.
	containments := OrderedCollection new
]

{ #category : 'initialization' }
DLEntityDeclaration >> initializeFrom: aNode [

	name := aNode value.
	aNode restDo: [ :child |
			child key = 'key' ifTrue: [ key := child value ].
			child key = 'value' ifTrue: [ valueType := child value ].
			child key = 'refers' ifTrue: [ referredEntityName := child value ].
			child key = 'identity' ifTrue: [ hasIdentity := true ].
			child key = 'open' ifTrue: [ isOpen := child value = 'true' ].
			child key = 'comment' ifTrue: [ comment := self oneLine: child value ].
			child key = 'contains' ifTrue: [ containments add: (DLContainment fromNode: child) ] ]
]

{ #category : 'accessing' }
DLEntityDeclaration >> isOpen [

	^ isOpen
]

{ #category : 'testing' }
DLEntityDeclaration >> isReference [
	"Answer whether my value is the value of a node of another entity."

	^ referredEntityName isNotNil
]

{ #category : 'accessing' }
DLEntityDeclaration >> key [

	^ key
]

{ #category : 'accessing' }
DLEntityDeclaration >> name [

	^ name
]

{ #category : 'initialization' }
DLEntityDeclaration >> oneLine: aString [
	"A comment may be written on several lines, whose indentation belongs to the layout of the schema."

	^ ' ' join: (aString lines collect: [ :each | each trimBoth ])
]

{ #category : 'printing' }
DLEntityDeclaration >> printOn: aStream [

	super printOn: aStream.
	aStream << ' ' << name asString
]

{ #category : 'accessing' }
DLEntityDeclaration >> referredEntityName [

	^ referredEntityName
]

{ #category : 'initialization' }
DLEntityDeclaration >> setReferenceTo: aName key: aKey [

	name := aName.
	key := aKey.
	referredEntityName := aName
]

{ #category : 'accessing' }
DLEntityDeclaration >> valueType [

	^ valueType
]
