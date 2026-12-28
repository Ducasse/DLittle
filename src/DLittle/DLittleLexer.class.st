"
I split a DLittle document into tokens. `DLittleLParser` asks me for them one by one with `nextToken`.

A token is either a separator (`(`, `)` or `:`) or a text, i.e., everything up to the next separator. Texts need no quotes: `Aldiss / Brian`, `Dune, the book` and `C# 4` are texts.

## Examples

```
DLittleLexer instanceBook allTokens
```

## Design Rationale

- Texts are not quoted because DLittle documents are written by hand. The price is that a separator inside a text must be escaped with `\`.
- The spaces inside a text are kept, and those around it are removed, so documents can be indented freely.
- I do not interpret texts: `1`, `true` and `signed` are all strings. Giving them a type is the job of a schema.
- There is no syntax for comments: `#` is an ordinary character.

## Usage

1. `DLittleLParser>>parse:` and `DLittleLParser>>parseMultiple:` create me and give me the document with `on:`.
2. The parser sends me `nextToken` until it has read what it needs.
3. I am then no longer useful: I keep my position in the document, so I read one document only.

## Implementation Notes

- Separators are answered as characters and texts as strings. The parser relies on this difference: an escaped `\(` is a text, and not an opening parenthesis.
- At the end of the document I answer an empty string (`atEndValue`).
"
Class {
	#name : 'DLittleLexer',
	#superclass : 'Object',
	#instVars : [
		'stream',
		'white',
		'sep',
		'escape',
		'currentChar'
	],
	#category : 'DLittle-Parser',
	#package : 'DLittle',
	#tag : 'Parser'
}

{ #category : 'instances' }
DLittleLexer class >> instanceBook [
	"A lexer ready to read a book whose title contains spaces, a comma and escaped parentheses."

	<sampleInstance>
	^ self new
		  on: '(title: Dune, the book \(1965\) (signed) (price: 8))';
		  yourself
]

{ #category : 'token' }
DLittleLexer >> allTokens [
  "Return all the tokens"
  | tokens |
  tokens := OrderedCollection new.
  [ self isNotAtEnd ] whileTrue: [ tokens add: self nextToken ].
  ^ tokens asArray
]

{ #category : 'accessing' }
DLittleLexer >> atEndValue [

	^ ''
]

{ #category : 'eating' }
DLittleLexer >> consume [
	
	currentChar := stream next 
]

{ #category : 'accessing' }
DLittleLexer >> currentChar [

	^ currentChar 
]

{ #category : 'initialization' }
DLittleLexer >> defaultEscapeChars [
	^ { $\ }
]

{ #category : 'initialization' }
DLittleLexer >> defaultSeparators [
	^ { $( . $) . $: }
]

{ #category : 'initialization' }
DLittleLexer >> defaultWhitespaces [
	^  { Character space. Character tab . Character lf . Character cr }. 

]

{ #category : 'eating' }
DLittleLexer >> eatFromExpectedCharacter: expectedCharacter [
	currentChar = expectedCharacter
		ifTrue: [ self consume ]
      ifFalse: [ Error new messageText: 'Expecting ', expectedCharacter asString, 'and got ', currentChar asString] 
]

{ #category : 'eating' }
DLittleLexer >> eatWhitespace [
	[ white includes: currentChar ] whileTrue: [ self consume ]
]

{ #category : 'accessing' }
DLittleLexer >> escape [
	^ escape
]

{ #category : 'escaping' }
DLittleLexer >> escaped: aString [
	"Answer aString as it must be written in a document so that I read it back."

	^ String streamContents: [ :str |
		  aString do: [ :each |
			  ((sep includes: each) or: [ escape includes: each ]) ifTrue: [ str nextPut: escape first ].
			  str nextPut: each ] ]
]

{ #category : 'initialization' }
DLittleLexer >> initialize [ 
	white := self defaultWhitespaces. 
	sep := self defaultSeparators.
	escape := self defaultEscapeChars 
]

{ #category : 'testing' }
DLittleLexer >> isAtEnd [

	^ currentChar isNil
]

{ #category : 'testing' }
DLittleLexer >> isCurrentALetter [
	"The end of the input is not a letter: a text stops there."

	^ self isNotAtEnd and: [ self isCurrentSeparator not ]
]

{ #category : 'eating' }
DLittleLexer >> isCurrentEscapeChar [

	^ escape includes: currentChar 
]

{ #category : 'eating' }
DLittleLexer >> isCurrentSeparator [

	^ sep includes: currentChar 
]

{ #category : 'eating' }
DLittleLexer >> isCurrentSpace [

	^ white includes: currentChar 
]

{ #category : 'testing' }
DLittleLexer >> isNotAtEnd [

	^ currentChar isNotNil
]

{ #category : 'accessing' }
DLittleLexer >> name [
	"Answer the text up to the next separator. An escaped character belongs to the text, even when it is a separator."

	| token |
	token := (String new: 100) writeStream.
	[ self isCurrentALetter or: [ self isCurrentSpace or: [ self isCurrentEscapeChar ] ] ] whileTrue: [
			self isCurrentEscapeChar ifTrue: [
					self isAtEnd ifTrue: [ self error: 'No character to be escaped' ].
					self consume ].
			token nextPut: currentChar.
			self consume ].
	^ token contents
]

{ #category : 'token' }
DLittleLexer >> nextToken [
	"Return a token or an empty string"

	| gotSep |
	self isAtEnd ifTrue: [ ^ self atEndValue ].
	[ self isNotAtEnd ]
		whileTrue: [ 
		 	(white includes: currentChar)
				ifTrue: [ self eatWhitespace ].
			self isAtEnd ifTrue: [ ^ self atEndValue ].	
			gotSep := sep includes: currentChar.
			gotSep
				ifTrue: [ | tmp | 
							tmp := currentChar. 
							self consume. 
							^ tmp.]
				ifFalse: [ 
							^ self name trimBoth.
							]
			]
	



]

{ #category : 'token' }
DLittleLexer >> nextTokens: aNumber [
  "Return some  tokens"
  | tokens |
  tokens := OrderedCollection new.
  aNumber timesRepeat: [ tokens add: self nextToken ].
  ^ tokens asArray
]

{ #category : 'initialization' }
DLittleLexer >> on: aString [

	stream := aString readStream.
	aString ifNotEmpty: [ 
		self consume ]
]

{ #category : 'accessing' }
DLittleLexer >> sep [
	^ sep
]

{ #category : 'accessing' }
DLittleLexer >> sep: anObject [
	sep := anObject
]

{ #category : 'initialization' }
DLittleLexer >> separatorCharacters: aCol [
	sep := aCol
	
]

{ #category : 'accessing' }
DLittleLexer >> white [
	^ white
]

{ #category : 'accessing' }
DLittleLexer >> white: anObject [
	white := anObject
]

{ #category : 'initialization' }
DLittleLexer >> whitespaceCharacters: aCol [
	white := aCol
	
]
