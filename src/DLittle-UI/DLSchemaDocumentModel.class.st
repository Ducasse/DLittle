"
I represent a DLittle schema being edited. A schema is a document described by the meta-schema, so I only add the rules that the meta-schema cannot express.

## Examples

```
DLSchemaDocumentModel instanceLibrarySchema
```

## Design Rationale

- The meta-schema gives entities an identity. Renaming an entity therefore renames its uses in `contains:`, `refers:`, `sharedBy:` and `root:`, without code specific to schemas.
- The names of types are not references in the meta-schema: renaming a type does not rename its uses, and the problem is reported.
"
Class {
	#name : 'DLSchemaDocumentModel',
	#superclass : 'DLDocumentModel',
	#category : 'DLittle-UI-Model',
	#package : 'DLittle-UI',
	#tag : 'Model'
}

{ #category : 'instances' }
DLSchemaDocumentModel class >> instanceLibrary [

	<sampleInstance>
	^ self instanceLibrarySchema
]

{ #category : 'instances' }
DLSchemaDocumentModel class >> instanceLibrarySchema [

	<sampleInstance>
	^ self schemaSource: self librarySchemaSource
]

{ #category : 'instance creation' }
DLSchemaDocumentModel class >> schemaSource: aString [
	"The schema may be invalid: DLSchema would refuse it, here its issues can be fixed."

	^ self schemaSource: DLSchema metaSource documentSource: aString
]

{ #category : 'accessing' }
DLSchemaDocumentModel >> issues [
	"A schema also follows rules that its self-description cannot express."

	^ DLSchema problemsInNode: root
]
