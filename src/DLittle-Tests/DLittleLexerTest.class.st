"
I test `DLittleLexer`: separators, unquoted texts with spaces, and escaped characters.
"
Class {
	#name : 'DLittleLexerTest',
	#superclass : 'TestCase',
	#instVars : [
		'l'
	],
	#category : 'DLittle-Tests',
	#package : 'DLittle-Tests'
}

{ #category : 'tests consume' }
DLittleLexerTest >> lexer [

	^ DLittleLexer new
]

{ #category : 'tests consume' }
DLittleLexerTest >> setUp [

	l := self lexer
]

{ #category : 'tests' }
DLittleLexerTest >> testAllTokens [

	l on: '(author : Aldiss Brian 
  (serie : helliconia  
   		(title: Le printemps d''helliconia (read: no)  (style: SF) (price: 1))
  	 	(title: Helliconia l''ete (read: no)  (style: SF) (price: 1))
 	  	(title: L''hiver d''helliconia (read: no)  (style: SF) (price: 1))
  (books:
    	( title: L''instant de l''eclipse (read: no)  (style: fantaisie) (price: 1))'.

	self assert: l allTokens equals:  #($( 'author' $: 'Aldiss Brian' $( 'serie' $: 'helliconia' $( 'title' $: 'Le printemps d''helliconia' $( 'read' $: 'no' $) $( 'style' $: 'SF' $) $( 'price' $: '1' $) $) $( 'title' $: 'Helliconia l''ete' $( 'read' $: 'no' $) $( 'style' $: 'SF' $) $( 'price' $: '1' $) $) $( 'title' $: 'L''hiver d''helliconia' $( 'read' $: 'no' $) $( 'style' $: 'SF' $) $( 'price' $: '1' $) $) $( 'books' $: $( 'title' $: 'L''instant de l''eclipse' $( 'read' $: 'no' $) $( 'style' $: 'fantaisie' $) $( 'price' $: '1' $) $) )
]

{ #category : 'tests consume' }
DLittleLexerTest >> testConsume [
	
	l on: 'abc'.
	self assert: l currentChar equals: $a.
	l consume.
	self assert: l currentChar equals: $b.
	l consume.
	self assert: l currentChar equals: $c.
	l consume.
	self assert: l isAtEnd
]

{ #category : 'tests' }
DLittleLexerTest >> testEmpty [

	l on: ''.
	self assert: l nextToken equals: ''.
	
]

{ #category : 'tests consume' }
DLittleLexerTest >> testEmptyConsume [

	l on: ''.
	self assert: l currentChar isNil.
	l consume.
	
]

{ #category : 'tests escape' }
DLittleLexerTest >> testEscape [

	l on: '(title\(Titre\): '.
	self assert: l nextToken equals: $(.
	self assert: l nextToken equals: 'title(Titre)'.
	self assert: l nextToken equals: $:
]

{ #category : 'tests escape' }
DLittleLexerTest >> testEscape2 [

	l on: '(title : Les \vents du changement (read : no) (style : SF) (price : 2.39))'').'.
	self assert: l nextToken equals: $(.
	self assert: l nextToken equals: 'title'.
	self assert: l nextToken equals: $:.
	self assert: l nextToken equals:  'Les vents du changement' 
]

{ #category : 'tests escape' }
DLittleLexerTest >> testEscapeOnLast [

	l on: '(ve \))'.
	self assert: l nextToken equals: $(.
	self assert: l nextToken equals:  've )'. 
	self assert: l nextToken equals: $).
]

{ #category : 'tests escape' }
DLittleLexerTest >> testEscapeOnWhiteSpace [

	l on: '(title : Les\ vents du changement \(read \: no\) (style : SF) (price : 2.39))'').'.
	self assert: l nextToken equals: $(.
	self assert: l nextToken equals: 'title'.
	self assert: l nextToken equals: $:.
	self assert: l nextToken equals:  'Les vents du changement (read : no)' 
]

{ #category : 'tests' }
DLittleLexerTest >> testIsCurrentSeparator [
	
	l on: 'a'.
	self assert: l isCurrentSeparator not. 
	l on: ')'.
	self assert: l isCurrentSeparator. 
]

{ #category : 'tests' }
DLittleLexerTest >> testIsCurrentSpace [

	l on: ' '.
	self assert: l isCurrentSpace
]

{ #category : 'tests' }
DLittleLexerTest >> testNextTokens [

	l on: '(author : Aldiss Brian 
  (serie : helliconia  
   		(title: Le printemps d''helliconia (read: no)  (style: SF) (price: 1))
  	 	(title: Helliconia l''ete (read: no)  (style: SF) (price: 1))
 	  	(title: L''hiver d''helliconia (read: no)  (style: SF) (price: 1))
  (books:
    	( title: L''instant de l''eclipse (read: no)  (style: fantaisie) (price: 1))'.

	self assert: (l nextTokens: 92)  equals:  #($( 'author' $: 'Aldiss Brian' $( 'serie' $: 'helliconia' $( 'title' $: 'Le printemps d''helliconia' $( 'read' $: 'no' $) $( 'style' $: 'SF' $) $( 'price' $: '1' $) $) $( 'title' $: 'Helliconia l''ete' $( 'read' $: 'no' $) $( 'style' $: 'SF' $) $( 'price' $: '1' $) $) $( 'title' $: 'L''hiver d''helliconia' $( 'read' $: 'no' $) $( 'style' $: 'SF' $) $( 'price' $: '1' $) $) $( 'books' $: $( 'title' $: 'L''instant de l''eclipse' $( 'read' $: 'no' $) $( 'style' $: 'fantaisie' $) $( 'price' $: '1' $) $) '')
]

{ #category : 'tests' }
DLittleLexerTest >> testOnlySpace [
	
	l on: '   	
		'.
	self assert: l nextToken equals: ''.
	
]

{ #category : 'tests consume' }
DLittleLexerTest >> testSepConsume [

	l on: '('.
	self assert: l currentChar equals: $(.
	
]

{ #category : 'tests' }
DLittleLexerTest >> testSimple [ 

	l on: '(title: '.
	self assert: l nextToken equals: $(.
	self assert: l nextToken equals: 'title'.
	self assert: l nextToken equals: $:
	
	
]

{ #category : 'tests' }
DLittleLexerTest >> testSimple2 [

	l on: '(title: Le lrintemls d''helliconia (read: no) (price: 1))'.
	self assert: l nextToken equals: $(.
	self assert: l nextToken equals: 'title'.
	self assert: l nextToken equals: $:.
	self assert: l nextToken equals: 'Le lrintemls d''helliconia'.
	self assert: l nextToken equals: $(.
	self assert: l nextToken equals: 'read'.
	self assert: l nextToken equals: $:.
	self assert: l nextToken equals: 'no'.
	self assert: l nextToken equals: $).
	self assert: l nextToken equals: $(.
	self assert: l nextToken equals: 'price'.
	self assert: l nextToken equals: $:.
	self assert: l nextToken equals: '1'.
	self assert: l nextToken equals: $).
	self assert: l nextToken equals: $).
]

{ #category : 'tests' }
DLittleLexerTest >> testSpaceAndSep [

	l on: '    (    '.
	self assert: l nextToken equals: $(.
	
]

{ #category : 'tests' }
DLittleLexerTest >> testSpaceAndSep2 [

	l on: '    (       )   '.
	self assert: l nextToken equals: $(.
	self assert: l nextToken equals: $).
	
]

{ #category : 'tests consume' }
DLittleLexerTest >> testSpaceConsume [

	l on: '  '.
	self assert: l currentChar equals: Character space.
	l consume.
	self assert: l currentChar equals: Character space.
	l consume. 
	self assert: l isAtEnd
]
