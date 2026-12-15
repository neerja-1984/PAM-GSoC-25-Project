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
PAMFormantDspBuilderTest >> testSourceHasAFiveFormantCascadeAndOneFricationFilter [
	"F1-F3 follow the parameters, F4 and F5 are fixed; frication noise has its own steep high-pass and low-pass, independent of the cascade"

	| source |
	source := PAMFormantDspBuilder new faustSource.
	#( 'res(f1' 'res(f2' 'res(f3' 'res(3300' 'res(3750' ) do: [ :each |
		self assert: (source includesSubstring: each) description: each ].
	self assert: ('fi.highpass\(4, fricHP\)' asRegex matchesIn: source) size equals: 1
]

{ #category : 'tests' }
PAMFormantDspBuilderTest >> testSourceUsesAGlottalPulseNotASawtooth [

	| source |
	source := PAMFormantDspBuilder new faustSource.
	self assert: (source includesSubstring: 'pulse').
	self deny: (source includesSubstring: 'sawtooth')
]
