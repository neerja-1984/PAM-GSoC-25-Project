"
Tests for `PAMFormantTarget`.
"
Class {
	#name : 'PAMFormantTargetTest',
	#superclass : 'TestCase',
	#category : 'PAM-Core-Tests-Formant',
	#package : 'PAM-Core-Tests',
	#tag : 'Formant'
}

{ #category : 'tests' }
PAMFormantTargetTest >> testBlendEndpoints [

	| a b |
	a := PAMFormantTarget
		     f1: 100
		     f2: 200
		     f3: 300
		     amp: 0.2.
	b := PAMFormantTarget
		     f1: 300
		     f2: 600
		     f3: 900
		     amp: 0.8.
	self assert: (a blendTo: b at: 0) equals: a.
	self assert: (a blendTo: b at: 1) equals: b
]

{ #category : 'tests' }
PAMFormantTargetTest >> testBlendMidpoint [

	| mid |
	mid := (PAMFormantTarget
		        f1: 100
		        f2: 200
		        f3: 300
		        amp: 0)
		       blendTo: (PAMFormantTarget
				        f1: 300
				        f2: 600
				        f3: 900
				        amp: 1)
		       at: 1 / 2.
	self assert: mid f1 equals: 200.
	self assert: mid f2 equals: 400.
	self assert: mid f3 equals: 600.
	self assert: mid amp equals: 1 / 2
]

{ #category : 'tests' }
PAMFormantTargetTest >> testSilenceHasNoAmplitude [

	self assert: PAMFormantTarget silence amp equals: 0
]

{ #category : 'tests' }
PAMFormantTargetTest >> testWithAmpKeepsFormants [

	| t |
	t := (PAMFormantTarget
		      f1: 1
		      f2: 2
		      f3: 3
		      amp: 1) withAmp: 0.5.
	self assert: t f2 equals: 2.
	self assert: t amp equals: 0.5
]
