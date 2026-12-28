Class {
	#name : 'DLPrinterTest',
	#superclass : 'TestCase',
	#category : 'DLittle-Tests',
	#package : 'DLittle-Tests'
}

{ #category : 'tests' }
DLPrinterTest >> testPrinterEscapesSeparators [

	self assert: (DLPrinter new print: (DLList key: 'title' value: 'Dune (1965)')) equals: '(title : Dune \(1965\))'
]

{ #category : 'tests' }
DLPrinterTest >> testPrinterFlag [

	| list |
	list := DLList key: 'title' value: 'Dune'.
	list addPairToRest: (DLList key: 'signed' value: nil).
	self assert: (DLPrinter new print: list) equals: '(title : Dune' , String cr , String tab , '(signed))'
]

{ #category : 'tests' }
DLPrinterTest >> testPrinterMorePair [
	| l |
	l := DLList key: 'author' value: 'Bob'.
	l addPairToRest: ((DLList key: 'serie' value: 'Wargames') addPairToRest: (DLPair key: 'title' value: 'JolyJumper')).
	l addPairToRest: (DLPair key: 'serie'  value: 'Foobar').
	self 
		assert: (DLPrinter new print: l)
		equals:
 '(author : Bob
	(serie : Wargames
		(title : JolyJumper))
	(serie : Foobar))'		
]

{ #category : 'tests' }
DLPrinterTest >> testPrinterNodeWithoutValue [

	| list |
	list := DLList key: 'authors' value: nil.
	list addPairToRest: (DLList key: 'author' value: 'King').
	self assert: (DLPrinter new print: list) equals: '(authors :' , String cr , String tab , '(author : King))'
]

{ #category : 'tests' }
DLPrinterTest >> testPrinterSimplePair [
	| p |
	p := DLPair key: 'olala' value: 'itscool'.
	self assert: (DLPrinter new print: p) equals: '(olala : itscool)'
]

{ #category : 'tests' }
DLPrinterTest >> testPrinterTwoRealSubList [
	| l |
	l := DLList key: 'author' value: 'Bob'.
	l addPairToRest: ((DLList key: 'serie' value: 'Wargames') addPairToRest: (DLList key: 'title' value: 'JolyJumper')).
	l addPairToRest: ((DLList key: 'serie'  value: 'Foobar') addPairToRest: (DLList key: 'title' value: 'Foobar attacks')).
	self 
		assert: (DLPrinter new print: l)
		equals: 
 '(author : Bob
	(serie : Wargames
		(title : JolyJumper))
	(serie : Foobar
		(title : Foobar attacks)))'		
]

{ #category : 'tests' }
DLPrinterTest >> testPrinterTwoSubList [
	| l |
	l := DLList key: 'author' value: 'Bob'.
	l addPairToRest: ((DLList key: 'serie' value: 'Wargames') addPairToRest: (DLPair key: 'title' value: 'JolyJumper')).
	l addPairToRest: ((DLList key: 'serie'  value: 'Foobar') addPairToRest: (DLPair key: 'title' value: 'Foobar attacks')).
	self 
		assert: (DLPrinter new print: l)
		equals:
 '(author : Bob
	(serie : Wargames
		(title : JolyJumper))
	(serie : Foobar
		(title : Foobar attacks)))'	
]
