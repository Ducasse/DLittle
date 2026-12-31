Class {
	#name : 'DLSchemaTest',
	#superclass : 'DLSchemaTestCase',
	#category : 'DLittle-Schema-Tests',
	#package : 'DLittle-Schema-Tests'
}

{ #category : 'helpers' }
DLSchemaTest >> issuesOf: aSchemaString replacing: aString with: anotherString [

	self assert: (aSchemaString includesSubstring: aString).
	^ (DLSchema problemsIn: (aSchemaString copyReplaceAll: aString with: anotherString)) collect: [ :each | each printString ] as: Array
]

{ #category : 'tests' }
DLSchemaTest >> testAliasMustTargetAChoice [

	self
		assert: (self rulesOfSchema:
				 '(schema: s (root: A) (entity: A (key: a)) (type: genre (base: string) (choice: SF) (alias: scifi (for: SciFi))))')
		equals: #( 9 ) asSet
]

{ #category : 'tests' }
DLSchemaTest >> testAliasMustTargetAValidBaseValue [

	self
		assert:
		(self rulesOfSchema: '(schema: s (root: A) (entity: A (key: a)) (type: answer (base: boolean) (alias: yes (for: maybe))))')
		equals: #( 9 ) asSet
]

{ #category : 'tests' }
DLSchemaTest >> testBaseCannotBeADeclaredType [

	self
		assert: (self rulesOfSchema: '(schema: s (root: A) (entity: A (key: a))
		(type: answer (base: boolean))
		(type: frenchAnswer (base: answer) (alias: oui (for: true))))')
		equals: #( 5 ) asSet
]

{ #category : 'tests' }
DLSchemaTest >> testBaseMustBeKnown [

	self
		assert: (self rulesOfSchema: '(schema: s (root: A) (entity: A (key: a)) (type: colour (base: colourz)))')
		equals: #( 6 ) asSet
]

{ #category : 'tests' }
DLSchemaTest >> testBuiltinBoolean [

	self assert: (DLSchema isValue: 'true' validForBuiltin: 'boolean').
	self assert: (DLSchema isValue: 'false' validForBuiltin: 'boolean').
	self deny: (DLSchema isValue: 'yes' validForBuiltin: 'boolean')
]

{ #category : 'tests' }
DLSchemaTest >> testBuiltinName [

	#( 'Book' 'occurrence' 'science-fiction' 'x_1' ) do: [ :each | self assert: (DLSchema isValue: each validForBuiltin: 'name') ].
	#( '1abc' 'a b' ) do: [ :each | self deny: (DLSchema isValue: each validForBuiltin: 'name') ]
]

{ #category : 'tests' }
DLSchemaTest >> testBuiltinNumber [

	#( '1' '-3' '1.5' ) do: [ :each | self assert: (DLSchema isValue: each validForBuiltin: 'number') ].
	#( 'two' '1.' '' ) do: [ :each | self deny: (DLSchema isValue: each validForBuiltin: 'number') ]
]

{ #category : 'tests' }
DLSchemaTest >> testBuiltinString [

	self assert: (DLSchema isValue: 'Aldiss / Brian' validForBuiltin: 'string').
	self deny: (DLSchema isValue: nil validForBuiltin: 'string')
]

{ #category : 'tests' }
DLSchemaTest >> testBuiltinTypeCannotBeRedeclared [

	self
		assert: (self rulesOfSchema: '(schema: s (root: A) (entity: A (key: a)) (type: string (base: string)))')
		equals: #( 6 ) asSet
]

{ #category : 'tests' }
DLSchemaTest >> testChoiceMustBeValidForBase [

	self
		assert:
		(self rulesOfSchema: '(schema: s (root: A) (entity: A (key: a)) (type: rating (base: number) (choice: 1) (choice: two)))')
		equals: #( 9 ) asSet
]

{ #category : 'tests - comments' }
DLSchemaTest >> testCommentOfAnEntity [

	| schema |
	schema := DLSchema fromString: self commentedSchemaSource.
	self assert: (schema entityNamed: 'Book') comment equals: 'A book that I own, or that I would like to read.'.
	self assert: (schema entityNamed: 'Style') comment isNil
]

{ #category : 'tests - comments' }
DLSchemaTest >> testCommentOnSeveralLinesIsOneText [
	"The indentation of the schema is not a part of the comment."

	| schema |
	schema := DLSchema fromString: '(schema: s (root: A) (entity: A (key: a)
		(comment: first line
			second line)))'.
	self assert: schema rootEntity comment equals: 'first line second line'
]

{ #category : 'tests - comments' }
DLSchemaTest >> testCommentsAreAccepted [
	"In a schema, in an entity and in a type."

	self assertEmpty: (DLSchema problemsIn: self commentedSchemaSource)
]

{ #category : 'tests' }
DLSchemaTest >> testContainedEntityMustBeDeclared [
	"The self-description declares Contains with (refers: Entity)."

	self assert: (self rulesOfSchema: '(schema: s (root: A) (entity: A (key: a) (contains: Bok)))') equals: #( 18 ) asSet
]

{ #category : 'tests' }
DLSchemaTest >> testContainedKeysMustBeUnique [

	self
		assert: (self rulesOfSchema: '(schema: s (root: A)
		(entity: A (key: a) (contains: B) (contains: C))
		(entity: B (key: x))
		(entity: C (key: x)))')
		equals: #( 13 ) asSet
]

{ #category : 'tests - mentions' }
DLSchemaTest >> testContainedReferenceDeclaration [

	| schema library collaboration |
	schema := DLSchema fromString: self mentionedAuthorsSchemaSource.
	library := schema entityNamed: 'Library'.
	collaboration := schema entityNamed: 'Collaboration'.
	self deny: (schema entityOf: library containments first) isReference.
	self assert: (schema entityOf: collaboration containments first) isReference.
	self assert: (schema entityOf: collaboration containments first) referredEntityName equals: 'Author'.
	self assert: (schema entityOf: collaboration containments first) key equals: 'author'
]

{ #category : 'tests - mentions' }
DLSchemaTest >> testContainedReferenceNeedsAnIdentity [

	self
		assert: (self issuesOf: self mentionedAuthorsSchemaSource replacing: '(contains: Collaboration (occurs: zeroOrMore))' with: '(contains: Collaboration (occurs: zeroOrMore)) (contains: Serie (occurs: optional) (reference))')
		equals: #( 'Rule 18: entity Library refers to Serie which has no identity' )
]

{ #category : 'tests' }
DLSchemaTest >> testDeclaredTypeCanBeUsedAsValue [

	self assert:
		(DLSchema problemsIn: '(schema: s (root: A) (entity: A (key: a) (value: colour)) (type: colour (base: string) (choice: red)))')
			isEmpty
]

{ #category : 'tests - several problems' }
DLSchemaTest >> testDocumentThatIsNotASchemaHasOneProblem [

	self
	assert: ((DLSchema problemsIn: '(library: s (entity: A (key: a) (value: zed)))') collect: [ :each | each rule ] as: Array)
	equals: #( 1 )
]

{ #category : 'tests - references' }
DLSchemaTest >> testEntityCannotHaveBothAValueTypeAndAReference [

	self
		assert: (self rulesOfSchema: '(schema: s (root: A)
		(entity: A (key: a) (value: string) (contains: R))
		(entity: R (key: r) (value: string) (refers: A)))')
		equals: #( 18 ) asSet
]

{ #category : 'tests' }
DLSchemaTest >> testEntityDeclaration [

	| book |
	book := (DLSchema fromString: self librarySchemaSource) entityNamed: 'Book'.
	self assert: book key equals: 'title'.
	self assert: book valueType equals: 'string'.
	self assert: book isOpen.
	self assert: (book containments collect: [ :each | each entityName ]) asArray equals: #( 'Read' 'Style' 'Price' )
]

{ #category : 'tests' }
DLSchemaTest >> testEntityDeclaredTwiceIsReported [
	"The self-description gives an identity to Entity, so the names of entities are unique."

	self assert: (self rulesOfSchema: '(schema: s (root: A) (entity: A (key: a)) (entity: A (key: b)))') equals: #( 17 ) asSet
]

{ #category : 'tests' }
DLSchemaTest >> testEntityIsClosedByDefault [

	self deny: ((DLSchema fromString: self librarySchemaSource) entityNamed: 'Serie') isOpen
]

{ #category : 'tests' }
DLSchemaTest >> testFromStringSignalsAnInvalidSchema [

	self should: [ DLSchema fromString: '(schema: s (root: Missing) (entity: A (key: a)))' ] raise: DLSchemaError
]

{ #category : 'tests - identity' }
DLSchemaTest >> testIdentityDeclaration [

	| schema |
	schema := DLSchema fromString: self sharedAuthorsSchemaSource.
	self assert: (schema entityNamed: 'Author') hasIdentity.
	self deny: (schema entityNamed: 'Serie') hasIdentity
]

{ #category : 'tests - identity' }
DLSchemaTest >> testIdentityNeedsAValue [

	self
		assert: (self issuesOf: self sharedAuthorsSchemaSource replacing: '(key: authors)' with: '(key: authors) (identity)')
		equals: #( 'Rule 17: entity Authors has an identity but no value' )
]

{ #category : 'tests - several problems' }
DLSchemaTest >> testIncompleteDeclarationsAreReportedOnce [
	"An entity and a type without name, a choice without value and an alias without target."

	self
		assert: (self rulesOfSchema: '(schema: s (root: A)
		(entity: A (key: a) (contains: B) (contains: C))
		(entity: B) (entity: C (key))
		(entity: (key: d) (value: zed))
		(type: (base: zed)) (type: (base: zed))
		(type: t (base: number) (choice) (alias: x) (alias: (for: 1))))')
		equals: #( 3 10 ) asSet
]

{ #category : 'tests - several problems' }
DLSchemaTest >> testInvalidNamesAreReportedOnce [
	"They are not names, so it is useless to add that nothing has these names."

	| issues |
	issues := DLSchema problemsIn: '(schema: s (root: A) (entity: A (key: a) (value: 1abc)) (entity: B (key: b) (refers: 2abc)) (type: t (base: 3abc)))'.
	self assert: (issues collect: [ :each | each rule ] as: Array) sorted equals: #( 3 3 18 )
]

{ #category : 'tests' }
DLSchemaTest >> testIssuePrintsItsRule [

	| issue |
	issue := (DLSchema problemsIn: '(schema: s (root: A) (entity: A (key: a) (value: unknown)))') first.
	self assert: (issue printString beginsWith: 'Rule 6: ')
]

{ #category : 'tests' }
DLSchemaTest >> testIssuesOfTheCheckerComment [
	"The examples of the class comment of DLSchemaChecker, one per rule."

	self
		assert: (self issuesOf: self librarySchemaSource replacing: '(key: style)  (value: genre)' with: '(key: style)  (value: genres)')
		equals: #( 'Rule 6: entity Style has the unknown value type genres' ).
	self
		assert: (self issuesOf: self librarySchemaSource replacing: '(type: genre (base: string)' with: '(type: yesNo (base: answer)) (type: genre (base: string)')
		equals: #( 'Rule 5: type yesNo is based on the declared type answer but only built-in types can be a base' ).
	self
		assert: (self issuesOf: self librarySchemaSource replacing: '(choice: SF) (choice: fantaisie)' with: '(choice: SF) (choice: fantaisie) (alias: scifi (for: SciFi))')
		equals: #( 'Rule 9: alias scifi of type genre stands for ''SciFi'' which is not a valid value of the type' ).
	self
		assert: (self issuesOf: self librarySchemaSource replacing: '(contains: Price))' with: '(contains: Price) (contains: Cost)) (entity: Cost (key: price) (value: number))')
		equals: #( 'Rule 13: entity Book contains two entities with the key price' ).
	self
		assert: (self issuesOf: self sharedAuthorsSchemaSource replacing: '(refers: Author)' with: '(value: string) (refers: Author)')
		equals: #( 'Rule 18: entity AuthorRef has both a value type and a reference' ).
	self
		assert: (self issuesOf: self sharedAuthorsSchemaSource replacing: '(refers: Author)' with: '(refers: Serie)')
		equals: #( 'Rule 18: entity AuthorRef refers to Serie which has no identity' )
]

{ #category : 'tests' }
DLSchemaTest >> testIssuesOfTheLibrarySchemaWithATypo [
	"The issues shown in the class comment of DLSchemaError."

	| issues |
	issues := DLSchema problemsIn: DLSchema librarySchemaSourceWithTypo.
	self
		assert: (issues collect: [ :each | each printString ] as: Array)
		equals: #( 'Rule 18: contains ''Bok'' in entity ''Serie'' refers to no Entity'
			   'Rule 18: contains ''Bok'' in entity ''Standalone'' refers to no Entity' )
]

{ #category : 'tests' }
DLSchemaTest >> testKeysMayBeSharedAcrossParents [

	self assert: (DLSchema problemsIn: '(schema: s (root: Root)
		(entity: Root (key: root) (contains: Author) (contains: Publisher))
		(entity: AuthorName (key: name) (value: string))
		(entity: PublisherName (key: name) (value: string))
		(entity: Author (key: author) (contains: AuthorName))
		(entity: Publisher (key: publisher) (contains: PublisherName)))') isEmpty
]

{ #category : 'tests' }
DLSchemaTest >> testLibrarySchemaHasNoProblems [

	self assert: (DLSchema problemsIn: self librarySchemaSource) isEmpty
]

{ #category : 'tests' }
DLSchemaTest >> testMetaSchemaValidatesItself [

	self assert: (DLSchema problemsIn: DLSchema metaSource) isEmpty
]

{ #category : 'tests' }
DLSchemaTest >> testOccursBounds [

	| bounds |
	bounds := [ :occurs |
		          | containment |
		          containment := DLContainment fromNode: (DLittleLParser new parse: '(contains: X (occurs: ' , occurs , '))').
		          {
			          containment minimum.
			          containment maximum } ].
	self assert: (bounds value: 'optional') equals: #( 0 1 ).
	self assert: (bounds value: 'zeroOrMore') equals: #( 0 nil ).
	self assert: (bounds value: 'oneOrMore') equals: #( 1 nil )
]

{ #category : 'tests' }
DLSchemaTest >> testOccursDefaultsToOne [

	| containment |
	containment := DLContainment fromNode: (DLittleLParser new parse: '(contains: Price)').
	self assert: containment occurs equals: 'one'.
	self assert: containment minimum equals: 1.
	self assert: containment maximum equals: 1
]

{ #category : 'tests' }
DLSchemaTest >> testOccursMustBeAnOccurrence [

	self
		assert: (self rulesOfSchema: '(schema: s (root: A) (entity: A (key: a) (contains: A (occurs: twice))))')
		equals: #( 3 ) asSet
]

{ #category : 'tests' }
DLSchemaTest >> testOpenMustBeABoolean [

	self assert: (self rulesOfSchema: '(schema: s (root: A) (entity: A (key: a) (open: yes)))') equals: #( 3 ) asSet
]

{ #category : 'tests - references' }
DLSchemaTest >> testReferenceDeclaration [

	| schema |
	schema := DLSchema fromString: self coAuthorSchemaSource.
	self assert: (schema entityNamed: 'With') isReference.
	self assert: (schema entityNamed: 'With') referredEntityName equals: 'Author'.
	self deny: (schema entityNamed: 'Author') isReference
]

{ #category : 'tests - references' }
DLSchemaTest >> testReferredEntityMustBeDeclared [
	"The self-description declares Refers with (refers: Entity)."

	| issues |
	issues := DLSchema problemsIn: '(schema: s (root: A) (entity: A (key: a) (refers: Autor)))'.
	self
		assert: (issues collect: [ :each | each printString ] as: Array)
		equals: #( 'Rule 18: refers ''Autor'' in entity ''A'' refers to no Entity' )
]

{ #category : 'tests - identity' }
DLSchemaTest >> testReferredEntityMustHaveAnIdentity [
	"Referring to Style does not silently change what Style is: its declaration must say it."

	self
		assert: (self
				 issuesOf: self librarySchemaSource
				 replacing: '(contains: Price))'
				 with: '(contains: Price) (contains: Favourite (occurs: optional))) (entity: Favourite (key: favourite) (refers: Style))')
		equals: #( 'Rule 18: entity Favourite refers to Style which has no identity' )
]

{ #category : 'tests' }
DLSchemaTest >> testRootEntity [

	self assert: (DLSchema fromString: self librarySchemaSource) rootEntity name equals: 'Library'
]

{ #category : 'tests' }
DLSchemaTest >> testRootMustBeDeclared [
	"The self-description declares Root with (refers: Entity)."

	self assert: (self rulesOfSchema: '(schema: s (root: Missing) (entity: A (key: a)))') equals: #( 18 ) asSet
]

{ #category : 'tests' }
DLSchemaTest >> testSchemaMustHaveARoot [

	self assert: (self rulesOfSchema: '(schema: s (entity: A (key: a)))') equals: #( 10 ) asSet
]

{ #category : 'tests - mentions' }
DLSchemaTest >> testSharedByContainedEntityMustBeAReference [
	"The authors would be introduced by the collaboration, and not mentioned."

	self
		assert: (self issuesOf: self mentionedAuthorsSchemaSource replacing: ' (reference)' with: '')
		equals: #( 'Rule 19: entity Collaboration shares Serie by Author which is not a reference' )
]

{ #category : 'tests - sharing' }
DLSchemaTest >> testSharedByDeclaration [

	| authors |
	authors := (DLSchema fromString: self sharedSeriesSchemaSource) entityNamed: 'Authors'.
	self deny: authors containments first isShared.
	self assert: authors containments second isShared.
	self assert: authors containments second sharingEntityName equals: 'AuthorRef'
]

{ #category : 'tests - sharing' }
DLSchemaTest >> testSharedByDoesNotChangeTheDocuments [

	self assertEmpty: ((DLSchema fromString: self sharedSeriesSchemaSource) validateString: self sharedAuthorsDocumentSource)
]

{ #category : 'tests - sharing' }
DLSchemaTest >> testSharedByMustBeAReference [

	self
		assert: (self issuesOf: self sharedSeriesSchemaSource replacing: '(sharedBy: AuthorRef)' with: '(sharedBy: Serie)')
		equals: #( 'Rule 19: entity Authors shares Serie by Serie which is not a reference' )
]

{ #category : 'tests - sharing' }
DLSchemaTest >> testSharedByMustBeContained [

	self
		assert: (self issuesOf: self sharedSeriesSchemaSource replacing: '(sharedBy: AuthorRef)' with: '(sharedBy: Book)')
		equals: #( 'Rule 19: entity Authors shares Serie by Book which it does not contain' )
]

{ #category : 'tests - sharing' }
DLSchemaTest >> testSharedByUnknownEntityIsReported [

	self
		assert: (self issuesOf: self sharedSeriesSchemaSource replacing: '(sharedBy: AuthorRef)' with: '(sharedBy: AutorRef)')
		equals: #( 'Rule 18: sharedBy ''AutorRef'' in contains ''Serie'' refers to no Entity' )
]

{ #category : 'tests - sharing' }
DLSchemaTest >> testSharingWithAnEntityWithoutSuchChildrenIsReported [
	"An author with at most one serie cannot have the shared ones too."

	self
		assert: (self issuesOf: self sharedSeriesSchemaSource replacing: '(contains: Serie (occurs: zeroOrMore))' with: '(contains: Serie (occurs: optional))')
		equals: #( 'Rule 19: entity Authors shares Serie with Author which does not contain several Serie' ).
	self
		assert: (self issuesOf: self sharedSeriesSchemaSource replacing: '(contains: Serie (occurs: zeroOrMore))' with: '')
		equals: #( 'Rule 19: entity Authors shares Serie with Author which does not contain several Serie' )
]

{ #category : 'tests - several problems' }
DLSchemaTest >> testStructuralErrorDoesNotHideTheOthers [

	| issues |
	issues := DLSchema problemsIn: '(schema: s (root: A) (entity: A (key: a) (value: zed)) (type: t))'.
	self
		assert: (issues collect: [ :each | each printString ] as: Array)
		equals: #( 'Rule 10: type has 0 base but expects one' 'Rule 6: entity A has the unknown value type zed' )
]

{ #category : 'tests - texts of values' }
DLSchemaTest >> testTextOfNumberHasNoExponent [

	| schema |
	schema := DLSchema fromString: self librarySchemaSource.
	#( '10' '-3' '4.5' '0.00001' '-0.00001' '100000000000000000000.0' ) do: [ :each |
		self assert: (schema textOf: (schema valueOf: each as: 'number') as: 'number') equals: each ]
]

{ #category : 'tests - texts of values' }
DLSchemaTest >> testTextOfNumberIsTheOneOfTheChoice [
	"1.5 is not one of the choices."

	| schema |
	schema := DLSchema fromString: '(schema: s (root: A) (entity: A (key: a) (value: rate)) (type: rate (base: number) (choice: 1.50) (choice: 2.50)))'.
	self assert: (schema textOf: 1.5 as: 'rate') equals: '1.50'
]

{ #category : 'tests - comments' }
DLSchemaTest >> testTwoCommentsAreRejected [

	self
	assert: ((DLSchema problemsIn: '(schema: s (root: A) (entity: A (key: a) (comment: one) (comment: two)))')
		 collect: [ :each | each rule ]
		 as: Array)
	equals: #( 10 )
]

{ #category : 'tests' }
DLSchemaTest >> testTypeAcceptsOnlyOneBase [

	self
		assert: (self rulesOfSchema: '(schema: s (root: A) (entity: A (key: a)) (type: colour (base: string) (base: name)))')
		equals: #( 10 ) asSet
]

{ #category : 'tests' }
DLSchemaTest >> testTypeDeclaration [

	| answer |
	answer := (DLSchema fromString: self librarySchemaSource) typeNamed: 'answer'.
	self assert: answer base equals: 'boolean'.
	self assert: (answer canonicalValueOf: 'yes') equals: 'true'.
	self assert: (answer canonicalValueOf: 'false') equals: 'false'.
	self assert: (answer accepts: 'no').
	self deny: (answer accepts: 'maybe')
]

{ #category : 'tests' }
DLSchemaTest >> testTypeRequiresABase [

	self assert: (self rulesOfSchema: '(schema: s (root: A) (entity: A (key: a)) (type: colour (choice: red)))') equals: #( 10 ) asSet
]

{ #category : 'tests' }
DLSchemaTest >> testUndeclaredSchemaKeyIsReported [

	self assert: (self rulesOfSchema: '(schema: s (root: A) (entity: A (key: a)) (foo: bar))') equals: #( 12 ) asSet
]

{ #category : 'tests - several problems' }
DLSchemaTest >> testUnknownContainedEntityDoesNotHideTheOthers [

	| issues |
	issues := self issuesOf: DLSchema librarySchemaSourceWithTypo replacing: '(value: genre)' with: '(value: genres)'.
	self
		assert: issues
		equals: #( 'Rule 18: contains ''Bok'' in entity ''Serie'' refers to no Entity'
			   'Rule 18: contains ''Bok'' in entity ''Standalone'' refers to no Entity'
			   'Rule 6: entity Style has the unknown value type genres' )
]

{ #category : 'tests' }
DLSchemaTest >> testValidAliasIsAccepted [

	self assert:
		(DLSchema problemsIn: '(schema: s (root: A) (entity: A (key: a)) (type: answer (base: boolean) (alias: yes (for: true))))')
			isEmpty
]

{ #category : 'tests' }
DLSchemaTest >> testValueAs [

	| schema |
	schema := DLSchema fromString: self librarySchemaSource.
	self assert: (schema valueOf: '1.5' as: 'number') equals: 1.5.
	self assert: (schema valueOf: 'yes' as: 'answer') equals: true.
	self assert: (schema valueOf: 'false' as: 'boolean') equals: false.
	self assert: (schema valueOf: '12' as: 'string') equals: '12'
]

{ #category : 'tests' }
DLSchemaTest >> testValueTypeMustBeDeclared [

	self assert: (self rulesOfSchema: '(schema: s (root: A) (entity: A (key: a) (value: colour)))') equals: #( 6 ) asSet
]
