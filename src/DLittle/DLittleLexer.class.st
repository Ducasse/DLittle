"
I split a DLittle document into tokens for `DLittleLParser`, which creates me and asks me for each `nextToken`.

I recognise:
- separators: `(`, `)` and `:`, answered as characters;
- texts: everything up to the next separator, answered as strings. The spaces inside a text are kept, and those around it are removed. Texts need no quotes: `Aldiss / Brian` and `C# 4` are texts;
- the escape character `\`: the character that follows it belongs to the text, even when it is a separator.

I answer an empty string at the end of the input.

Whitespaces and separators can be customised using setters. There is no syntax for comments.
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
