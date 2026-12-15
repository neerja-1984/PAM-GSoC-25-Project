"
Test double: records `setValue:parameter:` calls as value -> name associations.
"
Class {
	#name : 'PAMRecordingDsp',
	#superclass : 'Object',
	#instVars : [
		'log'
	],
	#category : 'PAM-Core-Tests-Formant',
	#package : 'PAM-Core-Tests',
	#tag : 'Formant'
}

{ #category : 'accessing' }
PAMRecordingDsp >> log: aCollection [

	log := aCollection
]

{ #category : 'accessing' }
PAMRecordingDsp >> setValue: aNumber parameter: aName [

	log add: aNumber -> aName
]
