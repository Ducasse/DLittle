"
I am signaled when a schema with problems is built with DLSchema class>>fromString: or fromNode:.
"
Class {
	#name : 'DLSchemaError',
	#superclass : 'Error',
	#instVars : [
		'issues'
	],
	#category : 'DLittle-Schema',
	#package : 'DLittle-Schema'
}

{ #category : 'accessing' }
DLSchemaError >> issues [

	^ issues
]

{ #category : 'accessing' }
DLSchemaError >> issues: aCollection [

	issues := aCollection
]

{ #category : 'accessing' }
DLSchemaError >> messageText [

	^ 'Invalid schema: ' , ('; ' join: (issues collect: [ :each | each printString ]))
]
