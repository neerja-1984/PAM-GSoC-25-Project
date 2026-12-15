"
Tests for `PAMFormantDspBuilder`.
"
Class {
	#name : 'PAMFormantDspBuilderTest',
	#superclass : 'TestCase',
	#category : 'PAM-Core-Tests-Formant',
	#package : 'PAM-Core-Tests',
	#tag : 'Formant'
}

{ #category : 'tests' }
PAMFormantDspBuilderTest >> testBuiltDspExposesTheParameters [
	"Needs a working Phausto / audio setup, like PAMDspTest."

	| dsp |
	dsp := PAMFormantDspBuilder new build.
	[ self assert: dsp parameters keys asSet equals: PAMFormantDspBuilder new parameterNames asSet ] ensure: [
			dsp stop.
			dsp destroy ]
]

{ #category : 'tests' }
PAMFormantDspBuilderTest >> testSourceDeclaresEveryParameter [

	| builder |
	builder := PAMFormantDspBuilder new.
	builder parameterNames do: [ :each |
		self assert: (builder faustSource includesSubstring: 'hslider("' , each , '"') description: each ]
]

{ #category : 'tests' }
PAMFormantDspBuilderTest >> testSourceHasThreeFormantResonatorsAndOneFricationFilter [
	"three formant resonators on the voice path, one wide band-pass for frication noise"

	self assert: ('resonbp' asRegex matchesIn: PAMFormantDspBuilder new faustSource) size equals: 4
]
