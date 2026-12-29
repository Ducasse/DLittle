"
I am the form that edits the fields of a `DLNodeModel`. The schema decides of the widgets: a check box for a flag, a list for a type with choices or a reference, and a text otherwise.

## Examples

```
DLNodePresenter exampleBook
```

## Design Rationale

- A text is written on Enter, when it loses the focus, or with `accept`, and not at each key. Renaming an author letter by letter could meet the name of another one.
- An invalid value is written and reported as a problem of the document. Only a value that would confuse two identities is refused, and I say why.

## Usage

`DLDocumentPresenter` creates me, gives me the selected node with `model:`, and is told of the changes with `whenNodeChangedDo:`.
"
Class {
	#name : 'DLNodePresenter',
	#superclass : 'SpPresenterWithModel',
	#instVars : [
		'fieldPresenters',
		'messageLabel',
		'changeBlock'
	],
	#category : 'DLittle-UI-Presenters',
	#package : 'DLittle-UI',
	#tag : 'Presenters'
}

{ #category : 'examples' }
DLNodePresenter class >> exampleBook [
	"The form of a book: a text, a choice or a check box, depending on the schema."

	<example>
	^ self instanceBook open
]

{ #category : 'instances' }
DLNodePresenter class >> instanceBook [

	<sampleInstance>
	^ self on: DLNodeModel instanceBook
]

{ #category : 'actions' }
DLNodePresenter >> accept [
	"Write the texts being edited."

	fieldPresenters copy keysAndValuesDo: [ :field :each |
		(field isFlag or: [ field choices isNotNil ]) ifFalse: [ self write: each text to: field ] ]
]

{ #category : 'layout' }
DLNodePresenter >> defaultLayout [

	| grid |
	grid := SpGridLayout build: [ :builder |
		        builder
			        borderWidth: 5;
			        column: 2 expand: true.
		        fieldPresenters keysAndValuesDo: [ :field :each |
			        builder
				        add: (self titleOf: field);
				        add: each;
				        nextRow ] ].
	^ SpBoxLayout newTopToBottom
		  spacing: 5;
		  add: grid expand: false;
		  add: messageLabel expand: false;
		  yourself
]

{ #category : 'accessing' }
DLNodePresenter >> fieldPresenterFor: aString [
	"Answer the widget of the field with this label, nil when there is none."

	fieldPresenters keysAndValuesDo: [ :field :each | field label = aString ifTrue: [ ^ each ] ].
	^ nil
]

{ #category : 'initialization' }
DLNodePresenter >> initialize [

	fieldPresenters := OrderedDictionary new.
	changeBlock := [  ].
	super initialize
]

{ #category : 'initialization' }
DLNodePresenter >> initializeFieldPresenters [

	fieldPresenters := OrderedDictionary new.
	self model ifNil: [ ^ self ].
	self model fields do: [ :each | fieldPresenters at: each put: (self newPresenterFor: each) ]
]

{ #category : 'initialization' }
DLNodePresenter >> initializePresenters [

	messageLabel := self newLabel.
	self initializeFieldPresenters
]

{ #category : 'accessing' }
DLNodePresenter >> message [

	^ messageLabel label
]

{ #category : 'updating' }
DLNodePresenter >> modelChanged [

	messageLabel label: ''.
	self initializeFieldPresenters.
	self layout: self defaultLayout
]

{ #category : 'private' }
DLNodePresenter >> newCheckBoxFor: aField [

	^ self newCheckBox
		  state: aField isOn;
		  whenChangedDo: [ :state |
			  aField isOn = state ifFalse: [
				  aField isOn: state.
				  changeBlock value ] ];
		  yourself
]

{ #category : 'private' }
DLNodePresenter >> newDropListFor: aField choices: aCollection [
	"The empty text stands for no value. A value that is not among the choices is a mistake, listed to be seen."

	| items current |
	current := aField value ifNil: [ '' ].
	items := aCollection asOrderedCollection.
	(aField isRequired and: [ current isNotEmpty ]) ifFalse: [ items addFirst: '' ].
	(items includes: current) ifFalse: [ items addFirst: current ].
	^ self newDropList
		  items: items;
		  selectItem: current;
		  whenSelectedItemChangedDo: [ :item | item ifNotNil: [ self write: item to: aField ] ];
		  yourself
]

{ #category : 'private' }
DLNodePresenter >> newPresenterFor: aField [
	"The type of the field decides of the widget."

	aField isFlag ifTrue: [ ^ self newCheckBoxFor: aField ].
	^ aField choices
		  ifNil: [ self newTextInputFor: aField ]
		  ifNotNil: [ :choices | self newDropListFor: aField choices: choices ]
]

{ #category : 'private' }
DLNodePresenter >> newTextInputFor: aField [
	"The text is written when it is complete, not at each key: renaming an author letter by letter could meet the name of another one."

	| input |
	input := self newTextInput.
	input
		text: (aField value ifNil: [ '' ]);
		whenSubmitDo: [ :text | self write: text to: aField ].
	input eventHandler whenFocusLostDo: [ self write: input text to: aField ].
	^ input
]

{ #category : 'private' }
DLNodePresenter >> titleOf: aField [
	"A star marks what the schema requires."

	^ aField isRequired
		  ifTrue: [ aField label , ' *' ]
		  ifFalse: [ aField label ]
]

{ #category : 'events' }
DLNodePresenter >> whenNodeChangedDo: aBlock [

	changeBlock := aBlock
]

{ #category : 'private' }
DLNodePresenter >> write: aString to: aField [

	| text |
	text := aString trimBoth.
	(aField value ifNil: [ '' ]) = text ifTrue: [ ^ self ].
	[
		aField value: text.
		messageLabel label: '' ]
		on: DLDocumentError
		do: [ :error |
			messageLabel label: error messageText.
			fieldPresenters at: aField ifPresent: [ :each | each text: (aField value ifNil: [ '' ]) ].
			^ self ].
	changeBlock value
]
