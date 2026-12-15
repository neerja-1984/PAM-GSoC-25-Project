"
## Overview
`PAMVowel` is a steady voiced buzz shaped by one formant target. It uses `TPAMVocalic`, so it glides in from the previous consonant's locus and out towards the next one.
"
Class {
	#name : 'PAMVowel',
	#superclass : 'PAMPhoneme',
	#traits : 'TPAMVocalic',
	#classTraits : 'TPAMVocalic classTrait',
	#category : 'PAM-Core-Formant',
	#package : 'PAM-Core',
	#tag : 'Formant'
}

{ #category : 'testing' }
PAMVowel >> isSyllabic [

	^ true
]
