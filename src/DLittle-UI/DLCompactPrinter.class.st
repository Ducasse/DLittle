"
I print a node on one line when its children have no children themselves, as people write their books. Other nodes are printed as `DLPrinter` does. `DLDocumentModel>>contents` uses me.
"
Class {
	#name : 'DLCompactPrinter',
	#superclass : 'DLPrinter',
	#category : 'DLittle-UI-Model',
	#package : 'DLittle-UI',
	#tag : 'Model'
}

{ #category : 'visiting' }
DLCompactPrinter >> visitRest: aCollection [

	(aCollection allSatisfy: [ :each | each rest isEmpty ]) ifFalse: [ ^ super visitRest: aCollection ].
	aCollection do: [ :each |
		stream space.
		each accept: self ]
]
