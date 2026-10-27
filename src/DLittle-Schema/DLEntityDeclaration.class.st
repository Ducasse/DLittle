"
I represent an (entity: ...) declaration: the key that introduces me in data, the type of my value (nil when I have no value), whether I accept undeclared keys, and the entities I contain.
"
Class {
	#name : 'DLEntityDeclaration',
	#superclass : 'Object',
	#instVars : [
		'name',
		'key',
		'valueType',
		'isOpen',
		'containments'
	],
	#category : 'DLittle-Schema',
	#package : 'DLittle-Schema'
}

{ #category : 'instance creation' }
DLEntityDeclaration class >> fromNode: aNode [

	^ self new initializeFrom: aNode
]

{ #category : 'accessing' }
DLEntityDeclaration >> containments [

	^ containments
]

{ #category : 'testing' }
DLEntityDeclaration >> hasValue [

	^ valueType notNil
]

{ #category : 'initialization' }
DLEntityDeclaration >> initialize [

	super initialize.
	isOpen := false.
	containments := OrderedCollection new
]

{ #category : 'initialization' }
DLEntityDeclaration >> initializeFrom: aNode [

	name := aNode value.
	aNode restDo: [ :child |
			child key = 'key' ifTrue: [ key := child value ].
			child key = 'value' ifTrue: [ valueType := child value ].
			child key = 'open' ifTrue: [ isOpen := child value = 'true' ].
			child key = 'contains' ifTrue: [ containments add: (DLContainment fromNode: child) ] ]
]

{ #category : 'accessing' }
DLEntityDeclaration >> isOpen [

	^ isOpen
]

{ #category : 'accessing' }
DLEntityDeclaration >> key [

	^ key
]

{ #category : 'accessing' }
DLEntityDeclaration >> name [

	^ name
]

{ #category : 'printing' }
DLEntityDeclaration >> printOn: aStream [

	super printOn: aStream.
	aStream << ' ' << name asString
]

{ #category : 'accessing' }
DLEntityDeclaration >> valueType [

	^ valueType
]
