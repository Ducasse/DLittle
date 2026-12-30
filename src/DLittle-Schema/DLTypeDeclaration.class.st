"
I represent a (type: ...) declaration: a built-in base, optional closed choices and aliases (alias -> canonical value) scoped to me.

For example, the library schema declares:

```
(type: answer (base: boolean)
	(alias: yes (for: true)) (alias: no (for: false)))
```

so that `(read: no)` is valid and stands for `false`. A type with choices restricts its base to a closed set, as `(type: genre (base: string) (choice: SF) (choice: fantaisie) (choice: horror))`.

In a document, `read` takes a value of this type, written with an alias or not:

```
(title: Le printemps d'helliconia (read: no) (style: SF) (price: 1))
(title: Helliconia, l'ete (read: true) (style: SF) (price: 1))
```

but `(read: non)` is rejected.

## Examples

```
DLTypeDeclaration instanceAnswer
```
"
Class {
	#name : 'DLTypeDeclaration',
	#superclass : 'Object',
	#instVars : [
		'name',
		'base',
		'choices',
		'aliases'
	],
	#category : 'DLittle-Schema',
	#package : 'DLittle-Schema'
}

{ #category : 'instance creation' }
DLTypeDeclaration class >> fromNode: aNode [

	^ self new initializeFrom: aNode
]

{ #category : 'instances' }
DLTypeDeclaration class >> instanceAnswer [
	"The type answer of the library example: a boolean that can also be written yes or no."

	<sampleInstance>
	^ self fromNode: (DLittleLParser parse: '(type: answer (base: boolean)
		(alias: yes (for: true)) (alias: no (for: false)))')
]

{ #category : 'testing' }
DLTypeDeclaration >> accepts: aString [

	^ self acceptsCanonical: (self canonicalValueOf: aString)
]

{ #category : 'testing' }
DLTypeDeclaration >> acceptsCanonical: aString [
	"Answer whether aString is a valid value of the receiver, aliases not taken into account."

	choices ifNotEmpty: [ ^ choices includes: aString ].
	^ DLSchema isValue: aString validForBuiltin: base
]

{ #category : 'accessing' }
DLTypeDeclaration >> aliases [

	^ aliases
]

{ #category : 'accessing' }
DLTypeDeclaration >> base [

	^ base
]

{ #category : 'accessing' }
DLTypeDeclaration >> canonicalValueOf: aString [
	"Answer the value aString stands for: the target of its alias, or itself."

	^ (aliases detect: [ :each | each key = aString ] ifNone: [ nil ]) ifNil: [ aString ] ifNotNil: [ :alias | alias value ]
]

{ #category : 'accessing' }
DLTypeDeclaration >> choices [

	^ choices
]

{ #category : 'initialization' }
DLTypeDeclaration >> initialize [

	super initialize.
	choices := OrderedCollection new.
	aliases := OrderedCollection new
]

{ #category : 'initialization' }
DLTypeDeclaration >> initializeFrom: aNode [

	name := aNode value.
	aNode restDo: [ :child |
			child key = 'base' ifTrue: [ base := child value ].
			child key = 'choice' ifTrue: [ choices add: child value ].
			child key = 'alias' ifTrue: [
				aliases add: child value -> ((child pairAtKey: 'for' ifAbsent: [ nil ]) ifNotNil: [ :for | for value ]) ] ]
]

{ #category : 'accessing' }
DLTypeDeclaration >> name [

	^ name
]

{ #category : 'printing' }
DLTypeDeclaration >> printOn: aStream [

	super printOn: aStream.
	aStream << ' ' << name asString
]
