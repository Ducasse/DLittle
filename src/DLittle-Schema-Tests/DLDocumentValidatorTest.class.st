Class {
	#name : 'DLDocumentValidatorTest',
	#superclass : 'DLSchemaTestCase',
	#category : 'DLittle-Schema-Tests',
	#package : 'DLittle-Schema-Tests'
}

{ #category : 'helpers' }
DLDocumentValidatorTest >> bookWith: aString [
	"Answer a document holding one book whose children are aString."

	^ '(author: Aldiss (serie: helliconia (title: Le printemps ' , aString , ')))'
]

{ #category : 'helpers' }
DLDocumentValidatorTest >> rulesOfDocument: aString [

	^ self rulesOf: (self schema validateString: aString)
]

{ #category : 'helpers' }
DLDocumentValidatorTest >> schema [

	^ DLSchema fromString: self librarySchemaSource
]

{ #category : 'tests' }
DLDocumentValidatorTest >> testAliasDoesNotApplyToOtherTypes [

	self assert: (self rulesOfDocument: (self bookWith: '(read: no) (style: yes) (price: 1)')) equals: #( 4 ) asSet
]

{ #category : 'tests' }
DLDocumentValidatorTest >> testAliasIsAccepted [

	self assert: (self rulesOfDocument: (self bookWith: '(read: yes) (style: SF) (price: 1)')) isEmpty
]

{ #category : 'tests' }
DLDocumentValidatorTest >> testCanonicalBooleanIsAccepted [

	self assert: (self rulesOfDocument: (self bookWith: '(read: true) (style: SF) (price: 1)')) isEmpty
]

{ #category : 'tests' }
DLDocumentValidatorTest >> testChildOrderIsFree [

	self assert: (self rulesOfDocument: (self bookWith: '(price: 1) (style: SF) (read: no)')) isEmpty
]

{ #category : 'tests' }
DLDocumentValidatorTest >> testErrorsInSeveralBooksAreAllReported [

	| issues |
	issues := self schema validateString: '(author: Aldiss (serie: h
		(title: A (read: no) (style: horror) (price: 1))
		(title: B (read: no) (style: SF) (price: one))))'.
	self assert: issues size equals: 2
]

{ #category : 'tests' }
DLDocumentValidatorTest >> testExtraKeyCanBeAnUncheckedSubtree [

	self assert:
		(self rulesOfDocument: (self bookWith: '(read: no) (style: SF) (price: 1) (note: signed copy (date: 1982) (place: Paris))'))
			isEmpty
]

{ #category : 'tests' }
DLDocumentValidatorTest >> testExtraKeyIsAcceptedInOpenEntity [

	self assert: (self rulesOfDocument: (self bookWith: '(read: no) (style: SF) (price: 1) (note: signed copy)')) isEmpty
]

{ #category : 'tests' }
DLDocumentValidatorTest >> testIsValid [

	self assert: (self schema isValid: (DLittleLParser new parse: self libraryDocumentSource))
]

{ #category : 'tests' }
DLDocumentValidatorTest >> testIssueKnowsItsNode [

	| issues |
	issues := self schema validateString: '(author: Aldiss (sere: helliconia))'.
	self assert: issues size equals: 1.
	self assert: issues first node key equals: 'sere'
]

{ #category : 'tests' }
DLDocumentValidatorTest >> testLibraryDocumentIsValid [

	self assert: (self schema validateString: self libraryDocumentSource) isEmpty
]

{ #category : 'tests' }
DLDocumentValidatorTest >> testMissingMandatoryChildIsRejected [

	self assert: (self rulesOfDocument: (self bookWith: '(read: no) (style: SF)')) equals: #( 2 ) asSet
]

{ #category : 'tests' }
DLDocumentValidatorTest >> testMissingValueIsRejected [

	self
		assert: (self rulesOfDocument: '(author: (serie: helliconia (title: A (read: no) (style: SF) (price: 1))))')
		equals: #( 4 ) asSet
]

{ #category : 'tests' }
DLDocumentValidatorTest >> testNumberIsChecked [

	self assert: (self rulesOfDocument: (self bookWith: '(read: no) (style: SF) (price: one)')) equals: #( 4 ) asSet
]

{ #category : 'tests' }
DLDocumentValidatorTest >> testOptionalAcceptsAtMostOne [

	self
		assert: (self rulesOfDocument: '(author: Aldiss
		(books: individual (title: A (read: no) (style: SF) (price: 1)))
		(books: other (title: B (read: no) (style: SF) (price: 1))))')
		equals: #( 2 ) asSet
]

{ #category : 'tests' }
DLDocumentValidatorTest >> testOptionalAndManyMayBeAbsent [

	self assert: (self rulesOfDocument: '(author: Aldiss)') isEmpty
]

{ #category : 'tests' }
DLDocumentValidatorTest >> testRepeatedExtraKeyIsRejected [

	self
		assert: (self rulesOfDocument: (self bookWith: '(read: no) (style: SF) (price: 1) (note: signed copy) (note: first edition)'))
		equals: #( 16 ) asSet
]

{ #category : 'tests' }
DLDocumentValidatorTest >> testSchemaValidatesItsOwnDocuments [

	self assert: (DLSchema meta validateString: self librarySchemaSource) isEmpty
]

{ #category : 'tests' }
DLDocumentValidatorTest >> testSomeRequiresAtLeastOne [

	self assert: (self rulesOfDocument: '(author: Aldiss (serie: helliconia))') equals: #( 2 ) asSet
]

{ #category : 'tests' }
DLDocumentValidatorTest >> testTooManyChildrenAreRejected [

	self assert: (self rulesOfDocument: (self bookWith: '(read: no) (style: SF) (price: 1) (price: 2)')) equals: #( 2 ) asSet
]

{ #category : 'tests' }
DLDocumentValidatorTest >> testUndeclaredKeyIsRejected [

	self assert: (self rulesOfDocument: '(author: Aldiss (sere: helliconia))') equals: #( 13 ) asSet
]

{ #category : 'tests' }
DLDocumentValidatorTest >> testUnexpectedValueIsRejected [

	| schema |
	schema := DLSchema fromString: '(schema: s (root: A) (entity: A (key: a)))'.
	self assert: (self rulesOf: (schema validateString: '(a: x)')) equals: #( 4 ) asSet.
	self assert: (schema validateString: '(a: (b: c))') size equals: 1
]

{ #category : 'tests' }
DLDocumentValidatorTest >> testUnknownChoiceIsRejected [

	self assert: (self rulesOfDocument: (self bookWith: '(read: no) (style: horror) (price: 1)')) equals: #( 4 ) asSet
]

{ #category : 'tests' }
DLDocumentValidatorTest >> testWrongRootIsRejected [

	self assert: (self rulesOfDocument: '(serie: helliconia (title: A (read: no) (style: SF) (price: 1)))') equals: #( 5 ) asSet
]
