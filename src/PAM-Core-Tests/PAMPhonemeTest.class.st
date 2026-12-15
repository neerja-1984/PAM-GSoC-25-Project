"
Tests for the `PAMPhoneme` hierarchy and its Template Method `frames`.
"
Class {
	#name : 'PAMPhonemeTest',
	#superclass : 'TestCase',
	#category : 'PAM-Core-Tests-Formant',
	#package : 'PAM-Core-Tests',
	#tag : 'Formant'
}

{ #category : 'tests' }
PAMPhonemeTest >> table [

	^ PAMPhonemeTable default
]

{ #category : 'tests' }
PAMPhonemeTest >> testAffricateReleaseIsNoisy [

	self assert: (self table at: 'ʈʃ') frames last noise > 0.5
]

{ #category : 'tests' }
PAMPhonemeTest >> testDiphthongGlidesBetweenTwoTargets [

	| frames |
	frames := (self table at: 'aɪ') frames.
	self assert: frames size equals: 2.
	self deny: frames first target equals: frames last target.
	self assert: (frames inject: 0 into: [ :s :f | s + f duration ]) closeTo: 0.2
]

{ #category : 'tests' }
PAMPhonemeTest >> testFricativeIsNoise [

	self assert: (self table at: 's') frames second noise equals: 0.8.
	self assert: (self table at: 's') frames second voiced equals: 0
]

{ #category : 'tests' }
PAMPhonemeTest >> testSilencePhonemeIsSilent [

	| frames |
	frames := (PAMSilencePhoneme unknown: '?') frames.
	self assert: frames size equals: 1.
	self assert: frames first target amp equals: 0
]

{ #category : 'tests' }
PAMPhonemeTest >> testStopHasClosureBurstRelease [

	| frames |
	frames := (self table at: 't') frames.
	self assert: frames size equals: 4.
	self assert: frames first target amp equals: 0.
	self assert: frames second noise > 0.5.
	self assert: frames last target amp < frames third target amp
]

{ #category : 'tests' }
PAMPhonemeTest >> testTotalDuration [

	self assert: (self table at: 'i_colon') totalDuration equals: 0.16
]

{ #category : 'tests' }
PAMPhonemeTest >> testVoicedFricativeMixesBuzzAndNoise [

	self assert: (self table at: 'z') frames first voiced > 0.
	self assert: (self table at: 'z') frames first noise > 0
]

{ #category : 'tests' }
PAMPhonemeTest >> testVoicedStopKeepsVoiceBar [

	self assert: (self table at: 'd') frames first target amp > 0.
	self assert: (self table at: 'd') frames first voiced equals: 1
]

{ #category : 'tests' }
PAMPhonemeTest >> testVowelIsOneVoicedFrame [

	| frames |
	frames := (self table at: 'i_colon') frames.
	self assert: frames size equals: 1.
	self assert: frames first voiced equals: 1.
	self assert: frames first noise equals: 0
]
