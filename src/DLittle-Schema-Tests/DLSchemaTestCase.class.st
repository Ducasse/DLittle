"
I hold the library schema and document shared by the DLittle-Schema tests, and helpers answering the rule numbers of the issues found.
"
Class {
	#name : 'DLSchemaTestCase',
	#superclass : 'TestCase',
	#category : 'DLittle-Schema-Tests',
	#package : 'DLittle-Schema-Tests'
}

{ #category : 'testing' }
DLSchemaTestCase class >> isAbstract [

	^ self == DLSchemaTestCase
]

{ #category : 'fixtures' }
DLSchemaTestCase >> coAuthorDocumentSource [
	"A document conforming to the coAuthorSchemaSource schema. The reference comes before its definition."

	^ '(library: mine
  (author: King, Stephen
    (serie: The Talisman
      (title: The Talisman (with: Straub, Peter)
        (number: 1) (price: 10) (read: true))
      (title: Black House (with: Straub, Peter)
        (number: 2) (price: 10) (read: false))))
  (author: Straub, Peter))'
]

{ #category : 'fixtures' }
DLSchemaTestCase >> coAuthorSchemaSource [
	"A book refers to its other authors."

	^ '(schema: library
  (root: Library)
  (entity: Library (key: library) (value: string)
    (contains: Author (occurs: zeroOrMore)))
  (entity: Author (key: author) (value: string) (identity)
    (contains: Serie (occurs: zeroOrMore)))
  (entity: Serie (key: serie) (value: string)
    (contains: Book (occurs: oneOrMore)))
  (entity: Book (key: title) (value: string)
    (contains: With (occurs: zeroOrMore))
    (contains: Number) (contains: Price) (contains: Read))
  (entity: With (key: with) (refers: Author))
  (entity: Number (key: number) (value: number))
  (entity: Price (key: price) (value: number))
  (entity: Read (key: read) (value: boolean)))'
]

{ #category : 'fixtures' }
DLSchemaTestCase >> collaborationDocumentSource [

	^ self sharedAuthorsDocumentSource copyReplaceAll: '(authors:' with: '(collaboration:'
]

{ #category : 'fixtures' }
DLSchemaTestCase >> commentedSchemaSource [

	^ '(schema: library
  (comment: My books)
  (root: Book)
  (entity: Book (key: title) (value: string)
    (comment: A book that I own, or that I would like to read.)
    (contains: Style (occurs: optional)))
  (entity: Style (key: style) (value: genre))
  (type: genre (base: string)
    (comment: The shelves of my library)
    (choice: SF) (choice: horror)))'
]

{ #category : 'fixtures' }
DLSchemaTestCase >> libraryDocumentSource [

	^ DLSchema libraryDocumentSource
]

{ #category : 'fixtures' }
DLSchemaTestCase >> librarySchemaSource [

	^ DLSchema librarySchemaSource
]

{ #category : 'fixtures' }
DLSchemaTestCase >> mentionedAuthorsSchemaSource [
	"A collaboration mentions authors with (reference), without an intermediate entity."

	^ '(schema: library
  (root: Library)
  (entity: Library (key: library) (value: string)
    (contains: Author (occurs: zeroOrMore))
    (contains: Collaboration (occurs: zeroOrMore)))
  (entity: Author (key: author) (value: string) (identity)
    (contains: Serie (occurs: zeroOrMore)))
  (entity: Collaboration (key: collaboration)
    (contains: Author (occurs: oneOrMore) (reference))
    (contains: Serie (occurs: oneOrMore) (sharedBy: Author)))
  (entity: Serie (key: serie) (value: string)
    (contains: Book (occurs: oneOrMore)))
  (entity: Book (key: title) (value: string)
    (contains: Number) (contains: Price) (contains: Read))
  (entity: Number (key: number) (value: number))
  (entity: Price (key: price) (value: number))
  (entity: Read (key: read) (value: boolean)))'
]

{ #category : 'helpers' }
DLSchemaTestCase >> rulesOf: anIssueCollection [

	^ (anIssueCollection collect: [ :each | each rule ]) asSet
]

{ #category : 'helpers' }
DLSchemaTestCase >> rulesOfSchema: aString [

	^ self rulesOf: (DLSchema problemsIn: aString)
]

{ #category : 'fixtures' }
DLSchemaTestCase >> sharedAuthorsDocumentSource [
	"A document conforming to the sharedAuthorsSchemaSource schema."

	^ '(library: mine
  (author: King, Stephen
    (serie: The Dark Tower
      (title: The Gunslinger (number: 1) (price: 23) (read: true))))
  (author: Straub, Peter
    (serie: Blue Rose
      (title: Koko (number: 1) (price: 8) (read: false))))
  (authors:
    (author: King, Stephen)
    (author: Straub, Peter)
    (serie: The Talisman
      (title: The Talisman (number: 1) (price: 10) (read: true))
      (title: Black House (number: 2) (price: 10) (read: false)))))'
]

{ #category : 'fixtures' }
DLSchemaTestCase >> sharedAuthorsSchemaSource [
	"Authors share a series: the key author introduces an Author in a library, and a reference in authors."

	^ '(schema: library
  (root: Library)
  (entity: Library (key: library) (value: string)
    (contains: Author (occurs: zeroOrMore))
    (contains: Authors (occurs: zeroOrMore)))
  (entity: Author (key: author) (value: string) (identity)
    (contains: Serie (occurs: zeroOrMore)))
  (entity: Authors (key: authors)
    (contains: AuthorRef (occurs: oneOrMore))
    (contains: Serie (occurs: oneOrMore)))
  (entity: AuthorRef (key: author) (refers: Author))
  (entity: Serie (key: serie) (value: string)
    (contains: Book (occurs: oneOrMore)))
  (entity: Book (key: title) (value: string)
    (contains: Number) (contains: Price) (contains: Read))
  (entity: Number (key: number) (value: number))
  (entity: Price (key: price) (value: number))
  (entity: Read (key: read) (value: boolean)))'
]

{ #category : 'fixtures' }
DLSchemaTestCase >> sharedSeriesSchemaSource [
	"The schema sharedAuthorsSchemaSource, which also says that the series of Authors belong to each of the authors."

	^ self sharedAuthorsSchemaSource copyReplaceAll: '(contains: Serie (occurs: oneOrMore))' with: '(contains: Serie (occurs: oneOrMore) (sharedBy: AuthorRef))'
]
