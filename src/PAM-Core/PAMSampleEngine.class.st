"
Adapter around PAMDsp (recorded phoneme samples).
"
Class {
	#name : 'PAMSampleEngine',
	#superclass : 'PAMSpeechEngine',
	#instVars : [
		'pamDsp'
	],
	#category : 'PAM-Core-Engine',
	#package : 'PAM-Core',
	#tag : 'Engine'
}

{ #category : 'speaking' }
PAMSampleEngine >> cleanUp [

	pamDsp cleanUp
]

{ #category : 'speaking' }
PAMSampleEngine >> initialize [

	super initialize.
	pamDsp := PAMDsp new
]

{ #category : 'speaking' }
PAMSampleEngine >> pamDsp [

	^ pamDsp
]

{ #category : 'speaking' }
PAMSampleEngine >> sayText: aString asChild: isChild [

	pamDsp sayTextWithProsody: aString asChild: isChild
]
