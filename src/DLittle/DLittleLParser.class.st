"
I parse DLittle, a little language to describe data, and answer a tree of `DLList`. My key message is `parse:`: a document is one node. `parseMultiple:` is a convenience to read several documents from one text.

A DLittle node has a key, and optionally a value and child nodes:

```
Node  ::= '(' Key ':' Value Node* ')'
        | '(' Key ':' Node+ ')'
        | '(' Key ')'
Key   ::= Text
Value ::= Text
```

The last form is a flag, such as `(signed)`: its key says everything.

## Examples

```
DLittleLParser exampleSerie
```

## Design Rationale

- There is one construct only. A list is a node with several children, which may have the same key, so there is no separate syntax for lists and dictionaries.
- A colon announces a value or children. `(price:)` is therefore an error and not a flag: its author probably forgot the price.
- `parse:` raises an error when something follows the node. A parenthesis closed too early would otherwise hide the end of the document.
- I do not interpret values: they are all strings. Checking them is the job of `DLSchema`, in the package `DLittle-Schema`.
- I am written by hand, as a recursive descent parser that reads one token at a time and never goes back.

## Usage

1. Clients send `parse:` to my class, or `parse:` and `parseMultiple:` to an instance. `DLSchema` and `DLImporter` send `parse:` to read schemas and documents.
2. For each of these messages I create a `DLittleLexer`, which gives me the tokens.
3. I answer the tree, or raise an `Error` at the first mistake.

An instance can parse several documents, one after the other. It should not be shared between processes, since it holds the current lexer.

## Implementation Notes

- A node without value has `nil` as value, whether it is a flag or has children. `DLList>>isFlag` distinguishes the two.
- Errors do not give the position of the mistake.
"
Class {
	#name : 'DLittleLParser',
	#superclass : 'Object',
	#instVars : [
		'l'
	],
	#category : 'DLittle-Parser',
	#package : 'DLittle',
	#tag : 'Parser'
}

{ #category : 'examples' }
DLittleLParser class >> exampleSerie [
	"Inspect the tree of a series: a node with a value, a flag and children."

	<example>
	(self instanceDefault parse: '(serie: Broken Earth
	(title: The fifth season (signed) (number: 1) (price: 23))
	(title: The obelisk gate (number: 2) (price: 23)))') inspect
]

{ #category : 'instances' }
DLittleLParser class >> instanceDefault [

	<sampleInstance>
	^ self new
]

{ #category : 'parsing' }
DLittleLParser class >> parse: aString [ 
	
	^ self new parse: aString
]

{ #category : 'parsing' }
DLittleLParser >> checkNothingFollows: aNode [
	"A parenthesis closed too early would otherwise hide the end of a document."

	| token |
	token := l nextToken.
	token = l atEndValue ifFalse: [ self error: 'Unexpected ' , token asString , ' after the end of ' , aNode key ]
]

{ #category : 'parsing' }
DLittleLParser >> isText: aToken [
	"Separators are characters, and the end of the input is an empty string."

	^ aToken isString and: [ aToken isNotEmpty ]
]

{ #category : 'parsing' }
DLittleLParser >> parse: aString [
	"Answer the only node of aString. Use parseMultiple: when there are several nodes."

	| node |
	l := DLittleLexer new.
	l on: aString.
	node := self scanPair.
	self checkNothingFollows: node.
	^ node
]

{ #category : 'parsing' }
DLittleLParser >> parseMultiple: aString [
	"Answer the nodes of aString, none when it is empty or has only spaces."

	| result |
	result := OrderedCollection new.
	l := DLittleLexer new.
	l on: aString.
	l eatWhitespace.
	[ l isAtEnd ] whileFalse: [
			result add: self scanPair.
			l eatWhitespace ].
	^ result
]

{ #category : 'parsing' }
DLittleLParser >> scanPair [
	| pair |
	l nextToken = $(
		ifFalse: [ self error: 'Missing (' ]
		ifTrue: [ 
			pair := self scanPairBody.
			^ pair ]
]

{ #category : 'parsing' }
DLittleLParser >> scanPairBody [
	"Answer the node whose opening parenthesis has just been read. A key alone, as in (signed), is a flag: a node without value and children."

	| node token |
	token := l nextToken.
	(self isText: token) ifFalse: [ self error: 'Missing key' ].
	node := DLList new key: token value: nil.
	token := l nextToken.
	token = $) ifTrue: [ ^ node ].
	token = $: ifFalse: [ self error: 'Missing :' ].
	self scanValueAndChildrenOf: node.
	^ node
]

{ #category : 'parsing' }
DLittleLParser >> scanValueAndChildrenOf: aNode [
	"A colon announces a value or children, so (price:) is an error."

	| token |
	token := l nextToken.
	token = $( ifFalse: [
			(self isText: token) ifFalse: [ self error: 'Missing value for ' , aNode key ].
			aNode value: token.
			token := l nextToken ].
	[ token = $( ] whileTrue: [
			aNode addPairToRest: self scanPairBody.
			token := l nextToken ].
	token = $) ifFalse: [ self error: 'Missing )' ]
]
