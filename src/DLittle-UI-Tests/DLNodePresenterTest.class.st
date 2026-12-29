Class {
	#name : 'DLNodePresenterTest',
	#superclass : 'TestCase',
	#instVars : [
		'document',
		'presenter'
	],
	#category : 'DLittle-UI-Tests',
	#package : 'DLittle-UI-Tests'
}

{ #category : 'running' }
DLNodePresenterTest >> setUp [

	super setUp.
	document := DLDocumentModel instanceLibrary.
	presenter := DLNodePresenter on: (document collectionNamed: 'Book') first
]

{ #category : 'tests' }
DLNodePresenterTest >> testAcceptWithoutChangeIsSilent [

	presenter whenNodeChangedDo: [ self fail ].
	presenter accept.
	self assert: (presenter model fieldLabeled: 'price') value equals: '8'
]

{ #category : 'tests' }
DLNodePresenterTest >> testAcceptWritesTheTexts [

	| changes |
	changes := 0.
	presenter whenNodeChangedDo: [ changes := changes + 1 ].
	(presenter fieldPresenterFor: 'price') text: '9'.
	presenter accept.
	self assert: (presenter model fieldLabeled: 'price') value equals: '9'.
	self assert: changes equals: 1
]

{ #category : 'tests' }
DLNodePresenterTest >> testFlagIsRemoved [

	(presenter fieldPresenterFor: 'signed') state: false.
	self deny: (presenter model fieldLabeled: 'signed') isOn
]

{ #category : 'tests' }
DLNodePresenterTest >> testInvalidChoiceIsShown [
	"The user has to see the mistake to fix it."

	presenter model fields fourth value: 'truc'.
	presenter modelChanged.
	self assert: (presenter fieldPresenterFor: 'read') selectedItem equals: 'truc'
]

{ #category : 'tests' }
DLNodePresenterTest >> testNoNodeNoField [

	presenter model: nil.
	self assert: (presenter fieldPresenterFor: 'price') isNil
]

{ #category : 'tests' }
DLNodePresenterTest >> testSelectingAChoiceWritesIt [

	(presenter fieldPresenterFor: 'style') selectItem: 'SF'.
	self assert: (presenter model fieldLabeled: 'style') value equals: 'SF'
]

{ #category : 'tests' }
DLNodePresenterTest >> testTakenIdentityIsRefused [
	"The author keeps its name and the form says why."

	presenter model: (document collectionNamed: 'Author') first.
	(presenter fieldPresenterFor: 'author') text: 'Straub, Peter'.
	presenter accept.
	self assert: presenter model value equals: 'King, Stephen'.
	self assert: (presenter fieldPresenterFor: 'author') text equals: 'King, Stephen'.
	self assert: (presenter message includesSubstring: 'Straub, Peter')
]

{ #category : 'tests' }
DLNodePresenterTest >> testWidgetsFollowTheTypes [

	self assert: (presenter fieldPresenterFor: 'price') class equals: SpTextInputFieldPresenter.
	self assert: (presenter fieldPresenterFor: 'read') class equals: SpDropListPresenter.
	self assert: (presenter fieldPresenterFor: 'signed') class equals: SpCheckBoxPresenter
]

{ #category : 'tests' }
DLNodePresenterTest >> testWidgetsShowTheValues [

	self assert: (presenter fieldPresenterFor: 'price') text equals: '8'.
	self assert: (presenter fieldPresenterFor: 'read') selectedItem equals: 'true'.
	self assert: (presenter fieldPresenterFor: 'signed') state
]
