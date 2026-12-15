"
Tests for `PAMFormantDsp`. They need a working Phausto / audio setup, like PAMDspTest.
"
Class {
	#name : 'PAMFormantDspTest',
	#superclass : 'TestCase',
	#category : 'PAM-Core-Tests-Formant',
	#package : 'PAM-Core-Tests',
	#tag : 'Formant'
}

{ #category : 'tests' }
PAMFormantDspTest >> testDefaultPitch [

	self assert: PAMFormantDsp new pitch equals: 120
]

{ #category : 'tests' }
PAMFormantDspTest >> testPAMDspSayTextUsesTheFormantVoice [

	| engine |
	engine := PAMDsp new.
	engine sayText: 'a'.
	[ self deny: (engine instVarNamed: 'formantDsp') isNil ] ensure: [ engine cleanUp ]
]

{ #category : 'tests' }
PAMFormantDspTest >> testSayTextCreatesADspAndCleanUpReleasesIt [

	| voice |
	voice := PAMFormantDsp new.
	voice sayText: 'a'.
	self deny: voice dsp isNil.
	voice cleanUp.
	self assert: voice dsp isNil
]
