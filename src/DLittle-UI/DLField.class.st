"
I represent a value that a form or a table shows for a `DLNodeModel`. My subclasses are the value of the node itself, and a child that holds a single value. `choices` and `isFlag` tell which widget suits me.

## Examples

```
DLField instancePrice
```

## Usage

`DLDocumentModel>>fieldsOf:` creates me. `DLNodePresenter` makes a widget for me and writes what the user enters with `value:`.
"
Class {
	#name : 'DLField',
	#superclass : 'Object',
	#instVars : [
		'owner'
	],
	#category : 'DLittle-UI-Model',
	#package : 'DLittle-UI',
	#tag : 'Model'
}

{ #category : 'instances' }
DLField class >> instancePrice [

	<sampleInstance>
	^ DLNodeModel instanceBook fieldLabeled: 'price'
]

{ #category : 'instance creation' }
DLField class >> owner: aNodeModel [

	^ self new setOwner: aNodeModel; yourself
]

{ #category : 'accessing' }
DLField >> choices [
	"Answer the texts among which my value is chosen, nil when it is written freely."

	self isFlag ifTrue: [ ^ nil ].
	self entity isReference ifTrue: [ ^ owner document identitiesOf: self entity referredEntityName ].
	^ owner document schema choicesOf: self entity valueType
]

{ #category : 'accessing' }
DLField >> displayText [
	"Answer what a table shows."

	self isFlag ifTrue: [ ^ self isOn ifTrue: [ 'yes' ] ifFalse: [ '' ] ].
	^ self value ifNil: [ '' ]
]

{ #category : 'accessing' }
DLField >> entity [

	self subclassResponsibility
]

{ #category : 'testing' }
DLField >> isFlag [

	^ false
]

{ #category : 'testing' }
DLField >> isOn [
	"Answer whether the document says something about me."

	^ self value isNotNil
]

{ #category : 'testing' }
DLField >> isRequired [

	self subclassResponsibility
]

{ #category : 'accessing' }
DLField >> label [

	^ self entity key
]

{ #category : 'accessing' }
DLField >> owner [

	^ owner
]

{ #category : 'printing' }
DLField >> printOn: aStream [

	super printOn: aStream.
	aStream << ' ' << self label
]

{ #category : 'initialization' }
DLField >> setOwner: aNodeModel [

	owner := aNodeModel
]

{ #category : 'accessing' }
DLField >> value [
	"Answer the text in the document, nil when there is none."

	self subclassResponsibility
]

{ #category : 'accessing' }
DLField >> value: aString [

	self subclassResponsibility
]
