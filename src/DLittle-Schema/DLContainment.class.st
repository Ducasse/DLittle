"
I represent a (contains: Entity (occurs: ...)) declaration. occurs is one of one (default), optional, zeroOrMore, oneOrMore.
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
