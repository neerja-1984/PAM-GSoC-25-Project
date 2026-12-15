Class {
	#name : 'PAMLocusTest',
	#superclass : 'TestCase',
	#category : 'PAM-Core-Tests-Formant',
	#package : 'PAM-Core-Tests',
	#tag : 'Formant'
}

{ #category : 'tests' }
PAMLocusTest >> labial [

	^ PAMLocus f2: 800 f3: 2100 transition: 0.04
]

{ #category : 'tests' }
PAMLocusTest >> testGlideFramesAreVoicedAndNotNoisy [

	(self labial onsetFramesInto: self vowel voiced: 1) do: [ :each |
			self assert: each voiced equals: 1.
			self assert: each noise equals: 0 ]
]

{ #category : 'tests' }
PAMLocusTest >> testNullLocusHasNoGlide [

	| none |
	none := PAMLocus none.
	self deny: none hasTransition.
	self assert: (none onsetFramesInto: self vowel voiced: 1) isEmpty.
	self assert: (none offsetFramesFrom: self vowel voiced: 1) isEmpty.
	self assert: (none virtualTargetFor: self vowel) equals: self vowel
]

{ #category : 'tests' }
PAMLocusTest >> testOffsetGlidesTowardsTheLocus [

	| frames |
	frames := self labial offsetFramesFrom: self vowel voiced: 1.
	self assert: frames size equals: 4.
	self assert: frames first target f2 < 1090.
	self assert: (frames last target f2 - (1090 - (290 * self labial reach))) abs < 1.
	self assert: frames first target amp > frames last target amp
]

{ #category : 'tests' }
PAMLocusTest >> testOnsetAmplitudeRises [

	| frames |
	frames := self labial onsetFramesInto: self vowel voiced: 1.
	self assert: frames first target amp < frames last target amp.
	self assert: frames last target amp <= self vowel amp
]

{ #category : 'tests' }
PAMLocusTest >> testOnsetGlidesFromTheLocusIntoTheVowel [

	| frames |
	frames := self labial onsetFramesInto: self vowel voiced: 1.
	self assert: frames size equals: 4.
	self assert: (frames collect: #duration as: Set) asArray equals: #( 0.01 ).
	self assert: frames first target f2 < frames last target f2.
	self assert: frames last target f2 < 1090.
	self assert: (frames first target f2 - (1090 - (290 * self labial reach))) abs < 1
]

{ #category : 'tests' }
PAMLocusTest >> testTableGivesEachPlaceItsLocus [

	| table |
	table := PAMPhonemeTable default.
	self assert: (table at: 'b') locus f2 equals: (table at: 'm') locus f2.
	self assert: (table at: 'b') locus f2 < (table at: 'd') locus f2.
	self assert: ((table at: 'g') locus isKindOf: PAMVelarLocus).
	self deny: (table at: 'æ') locus hasTransition.
	self deny: (table at: 'l') locus hasTransition
]

{ #category : 'tests' }
PAMLocusTest >> testVelarLocusDependsOnTheVowel [

	| velar front back |
	velar := PAMVelarLocus transition: 0.05.
	front := PAMFormantTarget
		         f1: 270
		         f2: 2290
		         f3: 3010
		         amp: 0.8.
	back := PAMFormantTarget
		        f1: 300
		        f2: 870
		        f3: 2240
		        amp: 0.8.
	self assert: (velar f2For: front) > (velar f2For: back).
	self assert: (velar f3For: front) > (velar f3For: back).
	self assert: velar glideCount equals: 5
]

{ #category : 'tests' }
PAMLocusTest >> vowel [

	^ PAMFormantTarget
		  f1: 730
		  f2: 1090
		  f3: 2440
		  amp: 0.8
]
