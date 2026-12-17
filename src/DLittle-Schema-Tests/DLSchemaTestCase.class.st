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
    (contains: Author (occurs: many)))
  (entity: Author (key: author) (value: string)
    (contains: Serie (occurs: many)))
  (entity: Serie (key: serie) (value: string)
    (contains: Book (occurs: some)))
  (entity: Book (key: title) (value: string)
    (contains: With (occurs: many))
    (contains: Number) (contains: Price) (contains: Read))
  (entity: With (key: with) (refers: Author))
  (entity: Number (key: number) (value: number))
  (entity: Price (key: price) (value: number))
  (entity: Read (key: read) (value: boolean)))'
]

{ #category : 'fixtures' }
DLSchemaTestCase >> libraryDocumentSource [

	^ DLSchema libraryDocumentSource
]

{ #category : 'fixtures' }
DLSchemaTestCase >> librarySchemaSource [

	^ DLSchema librarySchemaSource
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
    (serie: books
      (title: The Shining (number: 1) (price: 8) (read: true))))
  (author: Straub, Peter
    (serie: books
      (title: Ghost Story (number: 1) (price: 8) (read: false))))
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
    (contains: Author (occurs: many))
    (contains: Authors (occurs: many)))
  (entity: Author (key: author) (value: string)
    (contains: Serie (occurs: many)))
  (entity: Authors (key: authors)
    (contains: AuthorRef (occurs: some))
    (contains: Serie (occurs: some)))
  (entity: AuthorRef (key: author) (refers: Author))
  (entity: Serie (key: serie) (value: string)
    (contains: Book (occurs: some)))
  (entity: Book (key: title) (value: string)
    (contains: Number) (contains: Price) (contains: Read))
  (entity: Number (key: number) (value: number))
  (entity: Price (key: price) (value: number))
  (entity: Read (key: read) (value: boolean)))'
]
