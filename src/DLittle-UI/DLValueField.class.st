"
I represent the value of the node itself, such as the title of a book. When the node has an identity, writing me renames the references to it.
"
Class {
	#name : 'DLValueField',
	#superclass : 'DLField',
	#category : 'DLittle-UI-Model',
	#package : 'DLittle-UI',
	#tag : 'Model'
}

{ #category : 'accessing' }
DLValueField >> entity [

	^ owner entity
]

{ #category : 'testing' }
DLValueField >> isRequired [

	^ true
]

{ #category : 'accessing' }
DLValueField >> value [

	^ owner value
]

{ #category : 'accessing' }
DLValueField >> value: aString [

	owner value: aString
]
