"
I am one problem found while checking a schema or validating a document. rule is the number of the design rule I break; node is the offending DLittle node when known.

For example, when the price of a book of the library is missing, I print as:

```
Rule 10: title has 0 price but expects one
```

and my node is the book, `(title: L'hiver d'helliconia ...)`.

## Examples

```
DLSchemaIssue instanceMissingPrice
```
"
Class {
	#name : 'DLSchemaIssue',
	#superclass : 'Object',
	#instVars : [
		'rule',
		'message',
		'node'
	],
	#category : 'DLittle-Schema',
	#package : 'DLittle-Schema'
}

{ #category : 'instances' }
DLSchemaIssue class >> instanceMissingPrice [
	"The issue reported when a book of the library example has no price."

	<sampleInstance>
	| document book |
	document := DLittleLParser parse: DLSchema libraryDocumentSourceWithMistakes.
	book := ((document pairAtKey: 'author') pairAtKey: 'serie') pairAtKey: 'title'.
	^ self rule: 10 message: 'title has 0 price but expects one' node: book
]

{ #category : 'instance creation' }
DLSchemaIssue class >> rule: aNumber message: aString node: aNode [

	^ self new setRule: aNumber message: aString node: aNode
]

{ #category : 'accessing' }
DLSchemaIssue >> message [

	^ message
]

{ #category : 'accessing' }
DLSchemaIssue >> node [

	^ node
]

{ #category : 'printing' }
DLSchemaIssue >> printOn: aStream [

	aStream << 'Rule ' << rule printString << ': ' << message
]

{ #category : 'accessing' }
DLSchemaIssue >> rule [

	^ rule
]

{ #category : 'initialization' }
DLSchemaIssue >> setRule: aNumber message: aString node: aNode [

	rule := aNumber.
	message := aString.
	node := aNode
]
