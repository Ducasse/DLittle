"
I generate classes in my own environment, without installing them or logging their methods, so that the tests leave no trace in the image. `DLDomainGeneratorTest` uses me.
"
Class {
	#name : 'DLPrivateDomainGenerator',
	#superclass : 'DLDomainGenerator',
	#instVars : [
		'environment'
	],
	#category : 'DLittle-Generator-Tests',
	#package : 'DLittle-Generator-Tests'
}

{ #category : 'installing' }
DLPrivateDomainGenerator >> compile: aString in: aClass [

	aClass compile: aString classified: self generatedProtocol withStamp: nil logSource: false
]

{ #category : 'accessing' }
DLPrivateDomainGenerator >> environment [

	^ environment
]

{ #category : 'initialization' }
DLPrivateDomainGenerator >> initialize [

	super initialize.
	packageName := 'DLittle-Generated-Fixture'.
	environment := SystemEnvironment new.
	environment codeChangeAnnouncer: SystemAnnouncer new.
	{ Object. FixedLayout. OrderedCollection. Dictionary. DLSchema } do: [ :each | environment at: each name put: each ]
]

{ #category : 'installing' }
DLPrivateDomainGenerator >> install: aClassBuilder [

	| class |
	class := aClassBuilder
		         environment: environment;
		         build.
	environment at: class name put: class.
	^ class
]
