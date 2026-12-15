Class {
	#name : 'PAMContextualFramesTest',
	#superclass : 'TestCase',
	#category : 'PAM-Core-Tests-Formant',
	#package : 'PAM-Core-Tests',
	#tag : 'Formant'
}

{ #category : 'tests' }
PAMContextualFramesTest >> framesOf: anIpa in: pairs at: index [
	"The frames of the phoneme at index of pairs, between its real neighbours."

	^ (self table at: anIpa) framesIn: ((PAMPhonemeContext sequenceFor: pairs) at: index)
]

{ #category : 'tests' }
PAMContextualFramesTest >> table [

	^ PAMPhonemeTable default
]

{ #category : 'tests' }
PAMContextualFramesTest >> testAffricateDoesNotAspirate [

	self assert: ((self
			  framesOf: 'ʈʃ'
			  in: {
					  { 'ʈʃ'. 5 }.
					  { 'æ'. 5 } }
			  at: 1) noneSatisfy: [ :each | each aspiration > 0 ])
]

{ #category : 'tests' }
PAMContextualFramesTest >> testAspirationIsShapedByTheFollowingVowel [

	| beforeI beforeU |
	beforeI := (self
		            framesOf: 'p'
		            in: {
				            { 'p'. 5 }.
				            { 'i_colon'. 5 } }
		            at: 1) last.
	beforeU := (self
		            framesOf: 'p'
		            in: {
				            { 'p'. 5 }.
				            { 'u_colon'. 5 } }
		            at: 1) last.
	self assert: beforeI target f2 > beforeU target f2.
	"on its way from the labial locus (800 Hz) into each vowel"
	self assert: (beforeI target f2 between: 800 and: 2290).
	self assert: (beforeU target f2 between: 800 and: 870)
]

{ #category : 'tests' }
PAMContextualFramesTest >> testClosureVoiceBarHeadsForTheLocusBeforeAVowel [

	| before alone |
	before := (self
		           framesOf: 'b'
		           in: {
				           { 'b'. 5 }.
				           { 'a_colon'. 5 } }
		           at: 1) first.
	alone := (self table at: 'b') frames first.
	self assert: before target f2 < alone target f2.
	self assert: before target f2 > 800
]

{ #category : 'tests' }
PAMContextualFramesTest >> testDiphthongGlidesToItsEndTargetBeforeAConsonant [

	| frames diphthong |
	diphthong := self table at: 'əʊ'.
	frames := self
		          framesOf: 'əʊ'
		          in: {
				          { 'əʊ'. 5 }.
				          { 'm'. 5 } }
		          at: 1.
	self assert: frames last target f2 < diphthong endTarget f2.
	self assert: (frames collect: #duration as: Set) size > 1
]

{ #category : 'tests' }
PAMContextualFramesTest >> testFramesWithoutContextEqualFramesInAnEmptyContext [

	#( 't' 'b' 'æ' 's' 'm' 'l' ) do: [ :ipa |
		self assert: (self table at: ipa) frames equals: ((self table at: ipa) framesIn: PAMPhonemeContext alone) ]
]

{ #category : 'tests' }
PAMContextualFramesTest >> testGlidesDoNotChangeThePhonemeLength [

	| plain glided |
	plain := self totalOf: (self table at: 'a_colon') frames.
	glided := self totalOf: (self
			           framesOf: 'a_colon'
			           in: {
					           { 'b'. 5 }.
					           { 'a_colon'. 5 }.
					           { 'm'. 5 } }
			           at: 2).
	self assert: (glided - plain) abs < 0.0001
]

{ #category : 'tests' }
PAMContextualFramesTest >> testNoAspirationWithoutAFollowingVowel [

	| word |
	word := self
		        framesOf: 'p'
		        in: {
				        { 'æ'. 5 }.
				        { 'p'. 5 } }
		        at: 2.
	self assert: (word noneSatisfy: [ :each | each aspiration > 0 ]).
	word := self
		        framesOf: 'k'
		        in: {
				        { 'k'. 5 }.
				        { 's'. 5 } }
		        at: 1.
	self assert: (word noneSatisfy: [ :each | each aspiration > 0 ])
]

{ #category : 'tests' }
PAMContextualFramesTest >> testSilenceAndFricativesWithoutLocusAreUnchanged [

	| fricative |
	fricative := self table at: 'h'.
	self
		assert: (self
				 framesOf: 'h'
				 in: {
						 { 'æ'. 5 }.
						 { 'h'. 5 }.
						 { 'æ'. 5 } }
				 at: 2)
		equals: fricative frames
]

{ #category : 'tests' }
PAMContextualFramesTest >> testVoicedStopDoesNotAspirate [

	self assert: ((self
			  framesOf: 'b'
			  in: {
					  { 'b'. 5 }.
					  { 'æ'. 5 } }
			  at: 1) noneSatisfy: [ :each | each aspiration > 0 ])
]

{ #category : 'tests' }
PAMContextualFramesTest >> testVoicelessStopBeforeAVowelAspirates [

	| frames aspirated |
	frames := self
		          framesOf: 't'
		          in: {
				          { 't'. 5 }.
				          { 'æ'. 5 } }
		          at: 1.
	aspirated := frames select: [ :each | each aspiration > 0 ].
	self assert: aspirated size equals: 4.
	self assert: aspirated first aspiration > aspirated last aspiration.
	self assert: aspirated first voiced < aspirated last voiced
]

{ #category : 'tests' }
PAMContextualFramesTest >> testVowelAfterAVoicedStopGlidesIn [

	| frames steady |
	frames := self
		          framesOf: 'a_colon'
		          in: {
				          { 'b'. 5 }.
				          { 'a_colon'. 5 } }
		          at: 2.
	steady := frames detectMax: #duration.
	self assert: frames size > 1.
	self assert: frames first target f2 < steady target f2
]

{ #category : 'tests' }
PAMContextualFramesTest >> testVowelAfterAVoicelessStopHasNoSeparateOnset [
	"the stop's aspiration already moved the formants"

	self
		assert: (self
				 framesOf: 'a_colon'
				 in: {
						 { 'p'. 5 }.
						 { 'a_colon'. 5 } }
				 at: 2) size
		equals: 1
]

{ #category : 'tests' }
PAMContextualFramesTest >> testVowelBeforeAConsonantGlidesTowardsItsLocus [

	| frames steady |
	frames := self
		          framesOf: 'a_colon'
		          in: {
				          { 'a_colon'. 5 }.
				          { 'm'. 5 } }
		          at: 1.
	steady := frames detectMax: #duration.
	self assert: frames last target f2 < steady target f2.
	self assert: frames last target amp < steady target amp
]

{ #category : 'tests' }
PAMContextualFramesTest >> testWeakStopAspiratesLess [

	| strong weak |
	strong := (self
		           framesOf: 't'
		           in: {
				           { 't'. 5 }.
				           { 'æ'. 5 } }
		           at: 1) detect: [ :each | each aspiration > 0 ].
	weak := (self
		         framesOf: 't'
		         in: {
				         { 't'. 4 }.
				         { 'æ'. 5 } }
		         at: 1) detect: [ :each | each aspiration > 0 ].
	self assert: weak aspiration < strong aspiration
]

{ #category : 'tests' }
PAMContextualFramesTest >> totalOf: frames [

	^ frames inject: 0 into: [ :sum :each | sum + each duration ]
]
