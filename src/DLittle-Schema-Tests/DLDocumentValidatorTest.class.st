Class {
	#name : 'DLDocumentValidatorTest',
	#superclass : 'DLSchemaTestCase',
	#category : 'DLittle-Schema-Tests',
	#package : 'DLittle-Schema-Tests'
}

{ #category : 'helpers' }
DLDocumentValidatorTest >> bookWith: aString [
	"Answer a document holding one book whose children are aString."

	^ '(library: mine (author: Aldiss (serie: helliconia (title: Le printemps ' , aString , '))))'
]

{ #category : 'helpers' }
DLDocumentValidatorTest >> issuesOfSharedAuthorsIn: aString [

	^ (DLSchema fromString: self sharedAuthorsSchemaSource) validateString: aString
]

{ #category : 'helpers' }
DLDocumentValidatorTest >> messagesOfMentionedAuthorsIn: aString [

	^ ((DLSchema fromString: self mentionedAuthorsSchemaSource) validateString: aString) collect: [ :each | each printString ] as: Array
]

{ #category : 'helpers' }
DLDocumentValidatorTest >> rulesOfDocument: aString [

	^ self rulesOf: (self schema validateString: aString)
]

{ #category : 'helpers' }
DLDocumentValidatorTest >> rulesOfFlagDocument: aString [

	| schema |
	schema := DLSchema fromString: '(schema: books (root: Book)
		(entity: Book (key: title) (value: string)
			(contains: Signed (occurs: optional)) (contains: Price))
		(entity: Signed (key: signed))
		(entity: Price (key: price) (value: number)))'.
	^ self rulesOf: (schema validateString: aString)
]

{ #category : 'helpers' }
DLDocumentValidatorTest >> schema [

	^ DLSchema fromString: self librarySchemaSource
]

{ #category : 'tests' }
DLDocumentValidatorTest >> testAliasDoesNotApplyToOtherTypes [

	self assert: (self rulesOfDocument: (self bookWith: '(read: no) (style: yes) (price: 1)')) equals: #( 3 ) asSet
]

{ #category : 'tests' }
DLDocumentValidatorTest >> testAliasIsAccepted [

	self assert: (self rulesOfDocument: (self bookWith: '(read: yes) (style: SF) (price: 1)')) isEmpty
]

{ #category : 'tests' }
DLDocumentValidatorTest >> testBookWithoutStyleIsValid [
	"The first listing of the paper: Style is optional, format, number and comments are extras of an open entity."

	| schema |
	schema := DLSchema fromString: self librarySchemaSource.
	self assertEmpty: (schema validateString: '(library : mine
	(author : King, Stephen
		(serie : The Dark Tower
			(title : The Gunslinger (format : large) (number : 1) (price : 23) (read : true))
			(title : The Drawing of the Three (comments : next to read) (number : 2) (price : 23) (read : false)))
		(books : individual
			(title : The Shining (number : 1) (price : 8) (style : horror) (read : false))))
	(author : Straub, Peter
		(serie : Blue Rose
			(title : Koko (number : 1) (price : 8) (read : false)))))')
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
DLDocumentValidatorTest >> testDocumentsOfTheClassCommentsAreValid [
	"The documents shown in the class comments of DLContainment, DLEntityDeclaration and DLTypeDeclaration, wrapped in a library."

	self assertEmpty: (self schema validateString: '(library: mine (author: Aldiss / Brian
	(serie: helliconia
		(title: Le printemps d''helliconia (read: no) (style: SF) (price: 1)))
	(books: individual
		(title: L''instant de l''eclipse (read: no) (style: fantaisie) (price: 1)))))').
	self assertEmpty: (self schema validateString: '(library: mine (author: Aldiss / Brian (serie: helliconia
	(title: Le printemps d''helliconia (read: no) (style: SF) (price: 1))
	(title: L''hiver d''helliconia (read: yes) (style: SF) (price: 1)
		(note: signed copy)))))').
	self assertEmpty: (self schema validateString: '(library: mine (author: Aldiss / Brian (serie: helliconia
	(title: Le printemps d''helliconia (read: no) (style: SF) (price: 1))
	(title: Helliconia, l''ete (read: true) (style: SF) (price: 1)))))')
]

{ #category : 'tests' }
DLDocumentValidatorTest >> testErrorsInSeveralBooksAreAllReported [

	| issues |
	issues := self schema validateString: '(library: mine (author: Aldiss (serie: h
		(title: A (read: no) (style: western) (price: 1))
		(title: B (read: no) (style: SF) (price: one)))))'.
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

{ #category : 'tests - flags' }
DLDocumentValidatorTest >> testFlagInPlaceOfAValueIsRejected [

	self assert: (self rulesOfFlagDocument: '(title: Dune (price))') equals: #( 3 ) asSet
]

{ #category : 'tests - flags' }
DLDocumentValidatorTest >> testFlagIsAccepted [

	self assert: (self rulesOfFlagDocument: '(title: Dune (signed) (price: 8))') isEmpty
]

{ #category : 'tests - flags' }
DLDocumentValidatorTest >> testFlagWithAValueIsRejected [

	self assert: (self rulesOfFlagDocument: '(title: Dune (signed: by Herbert) (price: 8))') equals: #( 3 ) asSet
]

{ #category : 'tests - flags' }
DLDocumentValidatorTest >> testForgottenColonIsRejectedInClosedEntity [
	"(price 8) is a flag whose key is price 8."

	self assert: (self rulesOfFlagDocument: '(title: Dune (price: 8) (signed) (price 8))') equals: #( 12 ) asSet
]

{ #category : 'tests - identity' }
DLDocumentValidatorTest >> testIdentityIsUniqueWithoutReferences [
	"No entity refers to Author."

	| issues |
	issues := (DLSchema fromString: '(schema: s (root: Library)
		(entity: Library (key: library) (value: string) (contains: Author (occurs: zeroOrMore)))
		(entity: Author (key: author) (value: string) (identity)))') validateString: '(library: mine (author: King) (author: King))'.
	self
		assert: (issues collect: [ :each | each printString ] as: Array)
		equals: #( 'Rule 17: author ''King'' in library ''mine'' is defined more than once but Author has an identity' )
]

{ #category : 'tests' }
DLDocumentValidatorTest >> testIsValid [

	self assert: (self schema isValid: (DLittleLParser new parse: self libraryDocumentSource))
]

{ #category : 'tests' }
DLDocumentValidatorTest >> testIssueKnowsItsNode [

	| issues |
	issues := self schema validateString: '(library: mine (author: Aldiss (sere: helliconia)))'.
	self assert: issues size equals: 1.
	self assert: issues first node key equals: 'sere'
]

{ #category : 'tests' }
DLDocumentValidatorTest >> testIssuesOfTheBookWithMistakes [
	"The issues shown in the class comments of DLDocumentValidator and DLDocumentError."

	| issues |
	issues := self schema validateString: DLSchema libraryDocumentSourceWithMistakes.
	self assert: (issues collect: [ :each | each printString ] as: Array) equals: #( 'Rule 3: ''non'' is not a valid answer for read' 'Rule 3: ''sf'' is not a valid genre for style' 'Rule 10: title has 0 price but expects one' )
]

{ #category : 'tests' }
DLDocumentValidatorTest >> testLibraryDocumentIsValid [

	self assert: (self schema validateString: self libraryDocumentSource) isEmpty
]

{ #category : 'tests' }
DLDocumentValidatorTest >> testLibraryHasSeveralAuthors [

	self assertEmpty: (self schema validateString: '(library: mine
	(author: Aldiss / Brian (books: individual (title: A (read: no) (price: 1))))
	(author: King, Stephen (books: individual (title: The Shining (read: yes) (price: 8)))))')
]

{ #category : 'tests - mentions' }
DLDocumentValidatorTest >> testMentionCannotHaveChildren [
	"The series of an author are written where the author is introduced."

	self
		assert: (self messagesOfMentionedAuthorsIn: (self collaborationDocumentSource
				  copyReplaceAll: '(author: King, Stephen)'
				  with: '(author: King, Stephen (serie: Mr Mercedes))'))
		equals: #( 'Rule 12: ''serie'' is not declared in a reference to Author' )
]

{ #category : 'tests - mentions' }
DLDocumentValidatorTest >> testMentionOfAnUnknownAuthorIsRejected [

	self
		assert: (self messagesOfMentionedAuthorsIn: (self collaborationDocumentSource
				  copyReplaceAll: '(author: King, Stephen)'
				  with: '(author: King, Stefen)'))
		equals: #( 'Rule 18: author ''King, Stefen'' in collaboration refers to no Author' )
]

{ #category : 'tests - mentions' }
DLDocumentValidatorTest >> testMentionedAuthorsAreValid [

	self assertEmpty: (self messagesOfMentionedAuthorsIn: self collaborationDocumentSource)
]

{ #category : 'tests' }
DLDocumentValidatorTest >> testMissingMandatoryChildIsRejected [

	self assert: (self rulesOfDocument: (self bookWith: '(read: no) (style: SF)')) equals: #( 10 ) asSet
]

{ #category : 'tests' }
DLDocumentValidatorTest >> testMissingValueIsRejected [

	self
		assert: (self rulesOfDocument: '(library: mine (author: (serie: helliconia (title: A (read: no) (style: SF) (price: 1)))))')
		equals: #( 3 ) asSet
]

{ #category : 'tests' }
DLDocumentValidatorTest >> testNumberIsChecked [

	self assert: (self rulesOfDocument: (self bookWith: '(read: no) (style: SF) (price: one)')) equals: #( 3 ) asSet
]

{ #category : 'tests' }
DLDocumentValidatorTest >> testOneOrMoreRequiresAtLeastOne [

	self assert: (self rulesOfDocument: '(library: mine (author: Aldiss (serie: helliconia)))') equals: #( 10 ) asSet
]

{ #category : 'tests' }
DLDocumentValidatorTest >> testOptionalAcceptsAtMostOne [

	self
		assert: (self rulesOfDocument: '(library: mine (author: Aldiss
		(books: individual (title: A (read: no) (style: SF) (price: 1)))
		(books: other (title: B (read: no) (style: SF) (price: 1)))))')
		equals: #( 10 ) asSet
]

{ #category : 'tests' }
DLDocumentValidatorTest >> testOptionalAndZeroOrMoreMayBeAbsent [

	self assertEmpty: (self rulesOfDocument: '(library: mine)').
	self assertEmpty: (self rulesOfDocument: '(library: mine (author: Aldiss))')
]

{ #category : 'tests - references' }
DLDocumentValidatorTest >> testReferenceMayComeBeforeItsDefinition [

	self assert: ((DLSchema fromString: self coAuthorSchemaSource) validateString: self coAuthorDocumentSource) isEmpty
]

{ #category : 'tests - references' }
DLDocumentValidatorTest >> testReferenceWithoutValueIsRejected [

	| issues |
	issues := self issuesOfSharedAuthorsIn: '(library: mine
		(authors: (author)
			(serie: s (title: The Talisman (number: 1) (price: 10) (read: true)))))'.
	self assert: (self rulesOf: issues) equals: #( 3 ) asSet.
	self assert: issues size equals: 1
]

{ #category : 'tests - references' }
DLDocumentValidatorTest >> testReferenceWithoutValueNamesItsParent [

	| issues |
	issues := (DLSchema fromString: self coAuthorSchemaSource) validateString: '(library: mine
		(author: King, Stephen
			(serie: s (title: The Talisman (with) (number: 1) (price: 10) (read: true)))))'.
	self
		assert: (issues collect: [ :each | each printString ] as: Array)
		equals: #( 'Rule 3: with in title ''The Talisman'' has no value but refers to Author' )
]

{ #category : 'tests - references' }
DLDocumentValidatorTest >> testReferencesToSharedAuthorsAreValid [
	"Both authors have a series named books: values may repeat when their entity has no identity."

	self assert: (self issuesOfSharedAuthorsIn: self sharedAuthorsDocumentSource) isEmpty
]

{ #category : 'tests - references' }
DLDocumentValidatorTest >> testRepeatedDefinitionIsRejected [

	| issues |
	issues := self issuesOfSharedAuthorsIn: '(library: mine (author: Straub, Peter) (author: Straub, Peter))'.
	self assert: (self rulesOf: issues) equals: #( 17 ) asSet.
	self assert: issues size equals: 1
]

{ #category : 'tests - references' }
DLDocumentValidatorTest >> testRepeatedDefinitionNamesItsParent [

	| issues |
	issues := (DLSchema fromString: self coAuthorSchemaSource) validateString: '(library: mine (author: King, Stephen) (author: King, Stephen))'.
	self
		assert: (issues collect: [ :each | each printString ] as: Array)
		equals: #( 'Rule 17: author ''King, Stephen'' in library ''mine'' is defined more than once but Author has an identity' )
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
DLDocumentValidatorTest >> testTooManyChildrenAreRejected [

	self assert: (self rulesOfDocument: (self bookWith: '(read: no) (style: SF) (price: 1) (price: 2)')) equals: #( 10 ) asSet
]

{ #category : 'tests' }
DLDocumentValidatorTest >> testUndeclaredKeyIsRejected [

	self assert: (self rulesOfDocument: '(library: mine (author: Aldiss (sere: helliconia)))') equals: #( 12 ) asSet
]

{ #category : 'tests' }
DLDocumentValidatorTest >> testUnexpectedValueIsRejected [

	| schema |
	schema := DLSchema fromString: '(schema: s (root: A) (entity: A (key: a)))'.
	self assert: (self rulesOf: (schema validateString: '(a: x)')) equals: #( 3 ) asSet.
	self assert: (schema validateString: '(a: (b: c))') size equals: 1
]

{ #category : 'tests' }
DLDocumentValidatorTest >> testUnknownChoiceIsRejected [

	self assert: (self rulesOfDocument: (self bookWith: '(read: no) (style: western) (price: 1)')) equals: #( 3 ) asSet
]

{ #category : 'tests - references' }
DLDocumentValidatorTest >> testUnknownReferenceIsRejected [

	| issues |
	issues := self issuesOfSharedAuthorsIn: '(library: mine
		(author: King, Stephen)
		(authors: (author: King, Stephen) (author: Straub, Petre)
			(serie: s (title: The Talisman (number: 1) (price: 10) (read: true)))))'.
	self assert: (self rulesOf: issues) equals: #( 18 ) asSet.
	self assert: issues size equals: 1.
	self assert: issues first node value equals: 'Straub, Petre'
]

{ #category : 'tests - references' }
DLDocumentValidatorTest >> testUnknownReferenceNamesItsParent [

	| issues |
	issues := (DLSchema fromString: self coAuthorSchemaSource) validateString: '(library: mine
		(author: King, Stephen
			(serie: s (title: The Talisman (with: Straub, Petre) (number: 1) (price: 10) (read: true)))))'.
	self
		assert: (issues collect: [ :each | each printString ] as: Array)
		equals: #( 'Rule 18: with ''Straub, Petre'' in title ''The Talisman'' refers to no Author' )
]

{ #category : 'tests - references' }
DLDocumentValidatorTest >> testUnknownReferenceNamesItsParentWithoutValue [

	| issues |
	issues := self issuesOfSharedAuthorsIn: '(library: mine
		(authors: (author: Straub, Petre)
			(serie: s (title: The Talisman (number: 1) (price: 10) (read: true)))))'.
	self
		assert: (issues collect: [ :each | each printString ] as: Array)
		equals: #( 'Rule 18: author ''Straub, Petre'' in authors refers to no Author' )
]

{ #category : 'tests - references' }
DLDocumentValidatorTest >> testUnknownReferenceOfTheRootHasNoParent [

	| issues |
	issues := (DLSchema fromString: '(schema: s (root: Favorite)
		(entity: Favorite (key: favorite) (refers: Book) (contains: Book (occurs: zeroOrMore)))
		(entity: Book (key: title) (value: string) (identity)))') validateString: '(favorite: Dune (title: Emma))'.
	self assert: (issues collect: [ :each | each printString ] as: Array) equals: #( 'Rule 18: favorite ''Dune'' refers to no Book' )
]

{ #category : 'tests' }
DLDocumentValidatorTest >> testWrongRootIsRejected [

	self assert: (self rulesOfDocument: '(serie: helliconia (title: A (read: no) (style: SF) (price: 1)))') equals: #( 1 ) asSet
]
