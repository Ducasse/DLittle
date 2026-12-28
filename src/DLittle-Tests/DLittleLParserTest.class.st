"
This class contains tests of a parser for a little parenthesised language.
"
Class {
	#name : 'DLittleLParserTest',
	#superclass : 'TestCase',
	#category : 'DLittle-Tests',
	#package : 'DLittle-Tests'
}

{ #category : 'helpers' }
DLittleLParserTest >> parseErrorOf: aString [
	"Answer the message of the error raised by parsing aString, nil when there is none."

	^ [
		  DLittleLParser parse: aString.
		  nil ]
		  on: Error
		  do: [ :error | error messageText ]
]

{ #category : 'tests' }
DLittleLParserTest >> testParse [
	| p list |
	p := DLittleLParser new. 
	list := p parse: '(author : Aldiss Brian 
  (serie : helliconia  
   		(title: Le printemps d''helliconia (read: no)  (style: SF) (price: 1))
  	 	(title: Helliconia l''ete (read: no)  (style: SF) (price: 1))
 	  	(title: L''hiver d''helliconia (read: no)  (style: SF) (price: 1))
  (books: individual
    	( title: L''instant de l''eclipse (read: no)  (style: fantaisie) (price: 1)))))'.	
	self assert: list printString equals: '(author : Aldiss Brian (serie : helliconia (title : Le printemps d''helliconia (read : no) (style : SF) (price : 1)) (title : Helliconia l''ete (read : no) (style : SF) (price : 1)) (title : L''hiver d''helliconia (read : no) (style : SF) (price : 1)) (books : individual (title : L''instant de l''eclipse (read : no) (style : fantaisie) (price : 1)))))'
]

{ #category : 'tests' }
DLittleLParserTest >> testParseClassSide [
	| list |
	list := DLittleLParser parse: '(author : Aldiss Brian 
  (serie : helliconia  
   		(title: Le printemps d''helliconia (read: no)  (style: SF) (price: 1))
  	 	(title: Helliconia l''ete (read: no)  (style: SF) (price: 1))
 	  	(title: L''hiver d''helliconia (read: no)  (style: SF) (price: 1))
  (books: individual
    	( title: L''instant de l''eclipse (read: no)  (style: fantaisie) (price: 1)))))'.	
	self assert: list printString equals: '(author : Aldiss Brian (serie : helliconia (title : Le printemps d''helliconia (read : no) (style : SF) (price : 1)) (title : Helliconia l''ete (read : no) (style : SF) (price : 1)) (title : L''hiver d''helliconia (read : no) (style : SF) (price : 1)) (books : individual (title : L''instant de l''eclipse (read : no) (style : fantaisie) (price : 1)))))'
]

{ #category : 'tests - errors' }
DLittleLParserTest >> testParseColonWithoutValueRaisesError [

	self should: [ DLittleLParser parse: '(price:)' ] raise: Error
]

{ #category : 'tests' }
DLittleLParserTest >> testParseComma [
	| p list |
	p := DLittleLParser new. 
	list := p parse: '(author : Aldiss Brian 
  (serie : helliconia  
   		(title: Le printemps d''helliconia (read: no)  (style: SF) (price: 1))
  	 	(title: Helliconia, l''ete (read: no)  (style: SF) (price: 1))
 	  	(title: L''hiver d''helliconia (read: no)  (style: SF) (price: 1))
  (books: individual
    	( title: L''instant de l''eclipse (read: no)  (style: fantaisie) (price: 1)))))'.	
	self assert: list printString equals: '(author : Aldiss Brian (serie : helliconia (title : Le printemps d''helliconia (read : no) (style : SF) (price : 1)) (title : Helliconia, l''ete (read : no) (style : SF) (price : 1)) (title : L''hiver d''helliconia (read : no) (style : SF) (price : 1)) (books : individual (title : L''instant de l''eclipse (read : no) (style : fantaisie) (price : 1)))))'
]

{ #category : 'tests' }
DLittleLParserTest >> testParseEmptyStringRaisesError [
	| p pair |
	p := DLittleLParser new. 
	self should: [ p parse: ''] raise: Error.	
	
]

{ #category : 'tests - errors' }
DLittleLParserTest >> testParseExtraClosingParenthesisRaisesError [

	self assert: (self parseErrorOf: '(a: b))') equals: 'Unexpected ) after the end of a'
]

{ #category : 'tests - flags' }
DLittleLParserTest >> testParseFlag [

	| node |
	node := DLittleLParser parse: '(signed)'.
	self assert: node key equals: 'signed'.
	self assert: node value isNil.
	self assert: node restIsEmpty
]

{ #category : 'tests - flags' }
DLittleLParserTest >> testParseFlagAsFirstChildOfNodeWithoutValue [

	| node |
	node := DLittleLParser parse: '(title: (signed) (price: 10))'.
	self assert: node value isNil.
	self assert: (node rest collect: [ :each | each key ] as: Array) equals: #( 'signed' 'price' )
]

{ #category : 'tests - flags' }
DLittleLParserTest >> testParseFlagsAmongChildren [

	| node |
	node := DLittleLParser parse: '(title: The Talisman (signed) (hardcover) (price: 10))'.
	self assert: (node rest collect: [ :each | each key ] as: Array) equals: #( 'signed' 'hardcover' 'price' ).
	self assert: (node rest collect: [ :each | each value ] as: Array) equals: #( nil nil '10' )
]

{ #category : 'tests' }
DLittleLParserTest >> testParseFullExample [
	| p list |
	p := DLittleLParser new. 
	list := p parse: '(author : Aldiss 
  (serie : helliconia  
   		(title: Printempts (read: no) (style: SF) (price: 1))
  	 	(title: Helliconia (read: no)  (style: SF) (price: 1)
 	  	(title: hiver (read: no)  (style: SF) (price: 1))))
  (books : bla
    	( title: eclipse (read: no)  (style: fantaisie) (price: 1))))'.
	self 
		assert: list prettyPrintString 
		equals: '(author : Aldiss', Character lf asString, 
'(serie : helliconia', Character lf asString, 
'(title : Printempts', Character lf asString, 
'(read : no) (style : SF) (price : 1)) (title : Helliconia', Character lf asString, 
'(read : no) (style : SF) (price : 1) (title : hiver', Character lf asString, 
'(read : no) (style : SF) (price : 1)))) (books : bla', Character lf asString, 
'(title : eclipse', Character lf asString, 
'(read : no) (style : fantaisie) (price : 1))))'
]

{ #category : 'tests' }
DLittleLParserTest >> testParseHashIsAnOrdinaryCharacter [

	| node |
	node := DLittleLParser parse: '(title: C# 4 (#tag: #1))'.
	self assert: node value equals: 'C# 4'.
	self assert: node rest first key equals: '#tag'.
	self assert: node rest first value equals: '#1'
]

{ #category : 'tests' }
DLittleLParserTest >> testParseIgnoresWhitespaceAfterNode [

	self assert: (DLittleLParser parse: '(a: b) ' , String crlf , String tab) printString equals: '(a : b)'
]

{ #category : 'tests - errors' }
DLittleLParserTest >> testParseInnerColonWithoutValueRaisesError [
	"The parentheses are balanced in excess so that only the missing value can be the cause of the error."

	self should: [ DLittleLParser parse: '(title: Dune (price:)))' ] raise: Error
]

{ #category : 'tests - multiple' }
DLittleLParserTest >> testParseMultiple [
	| p pair |
	p := DLittleLParser new. 
	pair := p parseMultiple: '(title: Le printemps d''helliconia (read: no)  (style: SF) (price: 1))
  	 	(title: Helliconia l''ete (read: no)  (style: SF) (price: 1))'.	
	self assert: pair size equals: 2.
	
	self assert: pair first printString equals: '(title : Le printemps d''helliconia (read : no) (style : SF) (price : 1))'.
	self assert: pair second printString equals: '(title : Helliconia l''ete (read : no) (style : SF) (price : 1))'.
]

{ #category : 'tests - multiple' }
DLittleLParserTest >> testParseMultipleEmptyString [
	| p pair |
	p := DLittleLParser new. 
	pair := p parseMultiple: ''.	
	self assert: pair size equals: 0.
]

{ #category : 'tests' }
DLittleLParserTest >> testParseMultipleFollowedBySpaces [

	| nodes |
	nodes := DLittleLParser new parseMultiple: '(a: b) (c: d) ' , String lf.
	self assert: (nodes collect: [ :each | each key ] as: Array) equals: #( 'a' 'c' )
]

{ #category : 'tests' }
DLittleLParserTest >> testParseMultipleOnlySpaces [

	self assertEmpty: (DLittleLParser new parseMultiple: ' ' , String lf)
]

{ #category : 'tests - multiple' }
DLittleLParserTest >> testParseMultipleSimplePair [
	| p pair |
	p := DLittleLParser new. 
	pair := p parseMultiple: '(read: 1) (price: 4)'.	
	self assert: pair size equals: 2.
	
	self assert: pair first key equals: 'read'.
	self assert: pair first value equals: '1'.
	self assert: pair first printString equals: '(read : 1)'.
	
	self assert: pair second key equals: 'price'.
	self assert: pair second value equals: '4'.
	self assert: pair second printString equals: '(price : 4)'
]

{ #category : 'tests - errors' }
DLittleLParserTest >> testParseMultipleTextAfterTheLastNodeRaisesError [

	self should: [ DLittleLParser new parseMultiple: '(a: b) c' ] raise: Error
]

{ #category : 'tests - errors' }
DLittleLParserTest >> testParseNodeClosedTooEarlyRaisesError [
	"An extra parenthesis after d closes the document before e."

	self assert: (self parseErrorOf: '(a: b (c: d)) (e: f))') equals: 'Unexpected ( after the end of a'
]

{ #category : 'tests - errors' }
DLittleLParserTest >> testParseNodeWithoutKeyRaisesError [

	self should: [ DLittleLParser parse: '(title: Dune ()))' ] raise: Error
]

{ #category : 'tests' }
DLittleLParserTest >> testParseSimplePair [
	| p pair |
	p := DLittleLParser new. 
	pair := p parse: '(read: 1)'.
	self assert: pair key equals: 'read'.
	self assert: pair value equals: '1'.
	self assert: pair printString equals: '(read : 1)'
]

{ #category : 'tests' }
DLittleLParserTest >> testParseSimplePairWithRest [
	| p list |
	p := DLittleLParser new. 
	list := p parse: '(firstKey : firstValue (secondKey: secondValue))'.
	self assert: list key equals: 'firstKey'.
	self assert: list value equals: 'firstValue'.
	self assert: list restIsEmpty not.
	self assert: list printString equals: '(firstKey : firstValue (secondKey : secondValue))'
]

{ #category : 'tests' }
DLittleLParserTest >> testParseSimplePairWithRest2 [
	| p list |
	p := DLittleLParser new. 
	list := p parse: '(firstKey : firstValue (secondKey : secondValue (key : val)))'.
	self assert: list printString equals: '(firstKey : firstValue (secondKey : secondValue (key : val)))'
]

{ #category : 'tests' }
DLittleLParserTest >> testParseSimplePairWithRestList [
	| p list |
	p := DLittleLParser new. 
	list := p parse: '(firstKey : firstValue (secondKey: secondValue) (thirdKey : thirdValue))'.
	self assert: list key equals: 'firstKey'.
	self assert: list value equals: 'firstValue'.
	self assert: list restIsEmpty not.
	
	self assert: list printString equals: '(firstKey : firstValue (secondKey : secondValue) (thirdKey : thirdValue))'
]

{ #category : 'tests' }
DLittleLParserTest >> testParseSimplePairWithoutValue [
	| p pair |
	p := DLittleLParser new. 
	pair := p parse: '(read: (details: none))'.
	self assert: pair key equals: 'read'.
	self assert: pair value equals: nil.
	self assert: pair printString equals: '(read : (details : none))'
]

{ #category : 'tests' }
DLittleLParserTest >> testParseStrangeCharacters [
	| p list |
	p := DLittleLParser new. 
	list := p parse: '(foo : a superb identifier t|,~/< >  ?)'.	
	self assert: list value equals: 'a superb identifier t|,~/< >  ?'
]

{ #category : 'tests - errors' }
DLittleLParserTest >> testParseTextAfterNodeRaisesError [

	self assert: (self parseErrorOf: '(a: b) zzz') equals: 'Unexpected zzz after the end of a'
]

{ #category : 'tests - printing' }
DLittleLParserTest >> testPrintedEscapeCharacterIsParsedBack [

	| node |
	node := DLittleLParser parse: '(path: C\\temp)'.
	self assert: node value equals: 'C\temp'.
	self assert: (DLittleLParser parse: node printString) value equals: 'C\temp'
]

{ #category : 'tests - flags' }
DLittleLParserTest >> testPrintedFlagIsParsedBack [

	| source |
	source := '(title : The Talisman (signed) (price : 10))'.
	self assert: (DLittleLParser parse: source) printString equals: source
]

{ #category : 'tests - printing' }
DLittleLParserTest >> testPrintedNodeWithoutValueIsParsedBack [

	| node |
	node := DLittleLParser parse: '(authors: (author: King))'.
	self assert: (DLittleLParser parse: node printString) value isNil.
	self assert: (DLittleLParser parse: node prettyPrintString) value isNil
]

{ #category : 'tests - printing' }
DLittleLParserTest >> testPrintedSeparatorsAreParsedBack [

	| node |
	node := DLittleLParser parse: '(title \(fr\): Dune \(1965\) \: a book)'.
	self assert: (DLittleLParser parse: node printString) key equals: 'title (fr)'.
	self assert: (DLittleLParser parse: node printString) value equals: 'Dune (1965) : a book'
]

{ #category : 'tests  skipped value' }
DLittleLParserTest >> testSkippingTopLevelValue [
	| p pair |
	p := DLittleLParser new. 
	pair := p parse: '(read: (details : none ) (zork : 4))'.
	self assert: pair key equals: 'read'.
	self assert: pair value equals: nil.
	self assert: pair printString equals: '(read : (details : none) (zork : 4))'
]

{ #category : 'tests  skipped value' }
DLittleLParserTest >> testSkippingTopLevelValue2 [
	| p pair |
	p := DLittleLParser new. 
	pair := p parse: '(mother :  (son : ( details : none ) (zork : 4)))'.
	self assert: pair key equals: 'mother'.
	self assert: pair value equals: nil.
	self assert: pair printString equals: '(mother : (son : (details : none) (zork : 4)))'
]
