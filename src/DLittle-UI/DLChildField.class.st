"
I represent a child that holds a single value, such as the price of a book, or that is a flag. Without a value there is no child: I add the child when a value is written, and remove it when the value is emptied.
"
Class {
	#name : 'DLChildField',
	#superclass : 'DLField',
	#instVars : [
		'containment'
	],
	#category : 'DLittle-UI-Model',
	#package : 'DLittle-UI',
	#tag : 'Model'
}

{ #category : 'instance creation' }
DLChildField class >> owner: aNodeModel containment: aContainment [

	^ (self owner: aNodeModel) setContainment: aContainment; yourself
]

{ #category : 'private' }
DLChildField >> ensureNode [

	^ self node ifNil: [
		  | node |
		  node := DLList new key: self label value: nil.
		  owner node addPairToRest: node.
		  node ]
]

{ #category : 'accessing' }
DLChildField >> entity [

	^ owner document schema entityOf: containment
]

{ #category : 'testing' }
DLChildField >> isFlag [

	^ self entity hasValue not
]

{ #category : 'testing' }
DLChildField >> isOn [
	"Answer whether the document has the flag."

	^ self node isNotNil
]

{ #category : 'accessing' }
DLChildField >> isOn: aBoolean [

	aBoolean
		ifTrue: [ self ensureNode ]
		ifFalse: [ self removeNode ]
]

{ #category : 'testing' }
DLChildField >> isRequired [

	^ containment minimum > 0
]

{ #category : 'private' }
DLChildField >> node [
	"Answer nil when the document says nothing."

	^ owner node pairAtKey: self label ifAbsent: [ nil ]
]

{ #category : 'private' }
DLChildField >> removeNode [

	self node ifNotNil: [ :node | owner node removeFromRest: node ]
]

{ #category : 'initialization' }
DLChildField >> setContainment: aContainment [

	containment := aContainment
]

{ #category : 'accessing' }
DLChildField >> value [

	^ self node ifNotNil: [ :node | node value ]
]

{ #category : 'accessing' }
DLChildField >> value: aString [
	"Without a text there is no node at all, since (price:) is an error."

	aString isEmptyOrNil ifTrue: [ ^ self removeNode ].
	self ensureNode value: aString
]
