"
Tests for `PAMFrame`.
"
Class {
	#name : 'PAMFrameTest',
	#superclass : 'TestCase',
	#category : 'PAM-Core-Tests-Formant',
	#package : 'PAM-Core-Tests',
	#tag : 'Formant'
}

{ #category : 'tests' }
PAMFrameTest >> testApplyToSetsAllParameters [

	| frame recorder |
	recorder := OrderedCollection new.
	frame := PAMFrame
		         duration: 0.1
		         target: (PAMFormantTarget
				          f1: 1
				          f2: 2
				          f3: 3
				          amp: 0.4)
		         voiced: 0.5
		         noise: 0.25.
	frame applyTo: (PAMRecordingDsp new
			 log: recorder;
			 yourself).
	self assert: recorder asArray equals: {
			(1 -> 'F1').
			(2 -> 'F2').
			(3 -> 'F3').
			(0.4 -> 'Amp').
			(0.5 -> 'Voiced').
			(0.25 -> 'NoiseAmt') }
]

{ #category : 'tests' }
PAMFrameTest >> testBlendKeepsReceiverDuration [

	| a b mid |
	a := PAMFrame
		     duration: 0.1
		     target: (PAMFormantTarget
				      f1: 0
				      f2: 0
				      f3: 0
				      amp: 0)
		     voiced: 0
		     noise: 0.
	b := PAMFrame
		     duration: 0.5
		     target: (PAMFormantTarget
				      f1: 100
				      f2: 100
				      f3: 100
				      amp: 1)
		     voiced: 1
		     noise: 1.
	mid := a blendTo: b at: 1 / 2.
	self assert: mid duration equals: 0.1.
	self assert: mid target f1 equals: 50.
	self assert: mid voiced equals: 1 / 2.
	self assert: mid noise equals: 1 / 2
]

{ #category : 'tests' }
PAMFrameTest >> testSilenceFor [

	| f |
	f := PAMFrame silenceFor: 0.05.
	self assert: f duration equals: 0.05.
	self assert: f target amp equals: 0.
	self assert: f voiced equals: 0
]

{ #category : 'tests' }
PAMFrameTest >> testWithAmpFactor [

	| f |
	f := (PAMFrame
		      duration: 0.1
		      target: (PAMFormantTarget
				       f1: 1
				       f2: 2
				       f3: 3
				       amp: 0.8)
		      voiced: 1
		      noise: 0) withAmpFactor: 0.5.
	self assert: f target amp equals: 0.4
]
