Class {
	#name : 'PAMPhonemeContextTest',
	#superclass : 'TestCase',
	#category : 'PAM-Core-Tests-Formant',
	#package : 'PAM-Core-Tests',
	#tag : 'Formant'
}

{ #category : 'tests' }
PAMPhonemeContextTest >> testAloneHasSilentNeighboursAndNeutralStress [

	| context |
	context := PAMPhonemeContext alone.
	self deny: context previous isVocalic.
	self deny: context next isVocalic.
	self assert: context stress equals: 5.
	self deny: context isStressed.
	self deny: context isWeak.
	self deny: context isFinalSyllable
]

{ #category : 'tests' }
PAMPhonemeContextTest >> testEmptySequence [

	self assert: (PAMPhonemeContext sequenceFor: #(  )) isEmpty
]

{ #category : 'tests' }
PAMPhonemeContextTest >> testFinalSyllableStartsAtTheLastVowel [

	| contexts |
	contexts := PAMPhonemeContext sequenceFor: {
			            { 'h'. 5 }.
			            { 'æ'. 5 }.
			            { 'p'. 5 }.
			            { 'i'. 5 }.
			            { 'z'. 5 } }.
	self assert: (contexts collect: #isFinalSyllable) asArray equals: #( false false false true true )
]

{ #category : 'tests' }
PAMPhonemeContextTest >> testNoVowelMeansNoFinalSyllable [

	self assert: ((PAMPhonemeContext sequenceFor: {
				  { 's'. 5 }.
				  { 't'. 5 } }) noneSatisfy: #isFinalSyllable)
]

{ #category : 'tests' }
PAMPhonemeContextTest >> testSequenceCarriesStress [

	| contexts |
	contexts := PAMPhonemeContext sequenceFor: {
			            { 'h'. 5 }.
			            { 'æ'. 6 }.
			            { 't'. 4 } }.
	self deny: contexts first isStressed.
	self assert: contexts second isStressed.
	self assert: contexts third isWeak
]

{ #category : 'tests' }
PAMPhonemeContextTest >> testSequenceLinksNeighbours [

	| contexts |
	contexts := PAMPhonemeContext sequenceFor: {
			            { 'h'. 5 }.
			            { 'æ'. 6 }.
			            { 't'. 4 } }.
	self assert: contexts size equals: 3.
	self assert: contexts second previous ipa equals: 'h'.
	self assert: contexts second next ipa equals: 't'.
	self assert: contexts first previous ipa equals: '#'.
	self assert: contexts last next ipa equals: '#'
]
