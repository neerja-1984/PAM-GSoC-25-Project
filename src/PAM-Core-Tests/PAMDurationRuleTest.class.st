Class {
	#name : 'PAMDurationRuleTest',
	#superclass : 'TestCase',
	#category : 'PAM-Core-Tests-Formant',
	#package : 'PAM-Core-Tests',
	#tag : 'Formant'
}

{ #category : 'tests' }
PAMDurationRuleTest >> contextFor: pairs at: index [

	^ (PAMPhonemeContext sequenceFor: pairs) at: index
]

{ #category : 'tests' }
PAMDurationRuleTest >> table [

	^ PAMPhonemeTable default
]

{ #category : 'tests' }
PAMDurationRuleTest >> testAbstractRuleIsAbstract [

	self should: [ PAMDurationRule new factorFor: (self table at: 't') in: PAMPhonemeContext alone ] raise: Error
]

{ #category : 'tests' }
PAMDurationRuleTest >> testClauseFinalLengtheningOnlyInTheFinalSyllable [

	| pairs rule |
	pairs := {
		         { 'h'. 5 }.
		         { 'æ'. 5 }.
		         { 't'. 5 } }.
	rule := PAMClauseFinalLengthening new.
	self assert: (rule factorFor: (self table at: 'h') in: (self contextFor: pairs at: 1)) equals: 1.
	self assert: (rule factorFor: (self table at: 'æ') in: (self contextFor: pairs at: 2)) equals: 1.4.
	self assert: (rule factorFor: (self table at: 't') in: (self contextFor: pairs at: 3)) equals: 1.4
]

{ #category : 'tests' }
PAMDurationRuleTest >> testClusterConsonantsAreShortenedButNotSingleOnes [

	| rule pairs |
	rule := PAMClusterShortening new.
	pairs := {
		         { 'æ'. 5 }.
		         { 's'. 5 }.
		         { 't'. 5 }.
		         { 'æ'. 5 } }.
	self assert: (rule factorFor: (self table at: 's') in: (self contextFor: pairs at: 2)) equals: 0.8.
	self assert: (rule factorFor: (self table at: 't') in: (self contextFor: pairs at: 3)) equals: 0.8.
	self
		assert: (rule factorFor: (self table at: 's') in: (self
					  contextFor: {
							  { 'æ'. 5 }.
							  { 's'. 5 }.
							  { 'æ'. 5 } }
					  at: 2))
		equals: 1.
	self assert: (rule factorFor: (self table at: 'æ') in: (self contextFor: pairs at: 1)) equals: 1
]

{ #category : 'tests' }
PAMDurationRuleTest >> testPostvocalicRuleLeavesConsonantsAlone [

	self
		assert: (PAMPostvocalicContextRule new factorFor: (self table at: 't') in: (self
					  contextFor: {
							  { 't'. 5 }.
							  { 'p'. 5 } }
					  at: 1))
		equals: 1
]

{ #category : 'tests' }
PAMDurationRuleTest >> testVowelIsShorterBeforeVoicelessAndLongerBeforeVoiced [

	| rule factors |
	rule := PAMPostvocalicContextRule new.
	factors := #( 'p' 'b' 'm' 's' 'z' ) collect: [ :next |
			           | pairs |
			           pairs := {
				                    { 'æ'. 5 }.
				                    {
					                    next.
					                    5 } }.
			           rule factorFor: (self table at: 'æ') in: (self contextFor: pairs at: 1) ].
	self assert: factors equals: #( 0.7 1.2 0.85 1 1.2 )
]
