Class {
	#name : 'PAMSpeechEngineTest',
	#superclass : 'TestCase',
	#category : 'PAM-Core-Tests-Engine',
	#package : 'PAM-Core-Tests',
	#tag : 'Engine'
}

{ #category : 'tests' }
PAMSpeechEngineTest >> testAbstractEngineIsAbstract [

	self should: [ PAMSpeechEngine new sayText: 'hi' ] raise: Error
]

{ #category : 'tests' }
PAMSpeechEngineTest >> testChildPitchIsHigherThanAdult [

	self assert: PAMFormantDsp childPitch > PAMFormantDsp adultPitch
]

{ #category : 'tests' }
PAMSpeechEngineTest >> testEnginesAreInterchangeable [

	{
		PAMSampleEngine.
		PAMFormantEngine } do: [ :each |
			| engine |
			engine := each new.
			self assert: (engine isKindOf: PAMSpeechEngine).
			self assert: (engine respondsTo: #sayText:asChild:).
			self assert: (engine respondsTo: #cleanUp) ]
]

{ #category : 'tests' }
PAMSpeechEngineTest >> testFormantEngineSpeaksAndCleansUp [

	| engine |
	engine := PAMFormantEngine new.
	engine sayText: 'hi' asChild: false.
	self assert: engine formantDsp dsp notNil.
	engine cleanUp.
	self assert: engine formantDsp dsp isNil
]
