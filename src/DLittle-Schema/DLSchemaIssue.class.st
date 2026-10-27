"
I am one problem found while checking a schema or validating a document. rule is the number of the design rule I break; node is the offending DLittle node when known.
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
