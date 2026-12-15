"
## Overview
Trait of the phonemes that carry formants (vowels, diphthongs, glides). It adds the *context-dependent* part of the Template Method in `PAMPhoneme>>framesIn:`: an onset glide out of the previous consonant's locus and an offset glide towards the next consonant's locus.

The consonant side is polymorphic: the vocalic phoneme just asks the neighbour `transitionIntoFrames:` / `transitionOutOfFrames:`; neighbours without a locus answer nothing (Null Object), a voiceless stop answers nothing because its aspiration already moved the formants.

Users: `PAMVowel`, `PAMDiphthong`, `PAMGlide`.
"
Trait {
	#name : 'TPAMVocalic',
	#category : 'PAM-Core-Formant',
	#package : 'PAM-Core',
	#tag : 'Formant'
}

{ #category : 'testing' }
TPAMVocalic >> isConsonantal [

	^ false
]

{ #category : 'frames' }
TPAMVocalic >> isVocalic [

	^ true
]

{ #category : 'frames' }
TPAMVocalic >> offsetFramesIn: aContext [

	^ aContext next transitionOutOfFrames: self trailTarget
]

{ #category : 'frames' }
TPAMVocalic >> onsetFramesIn: aContext [

	^ aContext previous transitionIntoFrames: self leadTarget
]
