"
I represent one `contains:` of an entity declaration: which entity may appear as a child, and how often. In the library example, an author has any number of series and at most one group of standalone books:

```
(entity: Author (key: author) (value: string)
	(contains: Serie (occurs: zeroOrMore))
	(contains: Standalone (occurs: optional)))
```

Each `contains:` is one of my instances. `occurs` is one of `one` (exactly once, the default when it is omitted), `optional` (zero or one), `zeroOrMore` and `oneOrMore`.

In a document, Aldiss has one series and one group of standalone books. Another author could have no series at all:

```
(author: Aldiss / Brian
	(serie: helliconia
		(title: Le printemps d'helliconia (read: no) (style: SF) (price: 1)))
	(books: individual
		(title: L'instant de l'eclipse (read: no) (style: fantaisie) (price: 1))))
```

## Examples

```
DLContainment instanceSeriesOfAuthor
```
"
Class {
	#name : 'DLContainment',
	#superclass : 'Object',
	#instVars : [
		'entityName',
		'occurs'
	],
	#category : 'DLittle-Schema',
	#package : 'DLittle-Schema'
}

{ #category : 'instance creation' }
DLContainment class >> fromNode: aNode [

	^ self new initializeFrom: aNode
]

{ #category : 'instances' }
DLContainment class >> instanceSeriesOfAuthor [
	"In the library example, an author has any number of series."

	<sampleInstance>
	^ self fromNode: (DLittleLParser parse: '(contains: Serie (occurs: zeroOrMore))')
]

{ #category : 'testing' }
DLContainment >> acceptsCount: anInteger [

	^ anInteger >= self minimum and: [ self maximum isNil or: [ anInteger <= self maximum ] ]
]

{ #category : 'accessing' }
DLContainment >> entityName [

	^ entityName
]

{ #category : 'initialization' }
DLContainment >> initializeFrom: aNode [

	entityName := aNode value.
	occurs := 'one'.
	aNode restDo: [ :child | child key = 'occurs' ifTrue: [ occurs := child value ] ]
]

{ #category : 'testing' }
DLContainment >> isCollection [

	^ self maximum isNil
]

{ #category : 'accessing' }
DLContainment >> maximum [
	"Answer nil when the number of occurrences is unbounded."

	^ (#( 'one' 'optional' ) includes: occurs)
		  ifTrue: [ 1 ]
		  ifFalse: [ nil ]
]

{ #category : 'accessing' }
DLContainment >> minimum [

	^ (#( 'one' 'oneOrMore' ) includes: occurs)
		  ifTrue: [ 1 ]
		  ifFalse: [ 0 ]
]

{ #category : 'accessing' }
DLContainment >> occurs [

	^ occurs
]

{ #category : 'printing' }
DLContainment >> printOn: aStream [

	super printOn: aStream.
	aStream << ' ' << entityName asString << ' ' << occurs asString
]
