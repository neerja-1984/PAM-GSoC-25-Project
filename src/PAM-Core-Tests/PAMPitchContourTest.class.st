Class {
	#name : 'PAMPitchContourTest',
	#superclass : 'TestCase',
	#category : 'PAM-Core-Tests-Formant',
	#package : 'PAM-Core-Tests',
	#tag : 'Formant'
}

{ #category : 'tests' }
PAMPitchContourTest >> testDeclinationLowersThePitchAcrossTheUtterance [

	| contour context |
	contour := PAMPitchContour default.
	context := PAMPhonemeContext alone.
	self assert: (contour ratioAt: 0 context: context finalProgress: 0) equals: 1.
	self assert: (contour ratioAt: 1 context: context finalProgress: 0) < (contour ratioAt: 0.5 context: context finalProgress: 0)
]

{ #category : 'tests' }
PAMPitchContourTest >> testFinalFallLowersThePitchWithinTheFinalSyllable [

	| contour context |
	contour := PAMPitchContour default.
	context := PAMPhonemeContext alone.
	self assert: (contour ratioAt: 0.9 context: context finalProgress: 1) < (contour ratioAt: 0.9 context: context finalProgress: 0)
]

{ #category : 'tests' }
PAMPitchContourTest >> testFlatContourNeverChangesThePitch [

	| context |
	context := (PAMPhonemeContext sequenceFor: { { 'æ'. 6 } }) first.
	#( 0 0.5 1 ) do: [ :each | self assert: (PAMPitchContour flat ratioAt: each context: context finalProgress: each) equals: 1 ]
]

{ #category : 'tests' }
PAMPitchContourTest >> testStressedSyllableIsRaised [

	| contour stressed neutral |
	contour := PAMPitchContour default.
	stressed := (PAMPhonemeContext sequenceFor: { { 'æ'. 6 } }) first.
	neutral := PAMPhonemeContext alone.
	self assert: (contour ratioAt: 0.3 context: stressed finalProgress: 0) > (contour ratioAt: 0.3 context: neutral finalProgress: 0)
]
