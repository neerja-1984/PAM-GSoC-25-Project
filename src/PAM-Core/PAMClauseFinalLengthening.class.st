"
## Overview
Klatt rule: the last syllable of a clause (its vowel and everything after it) is lengthened (factor 1.4). Together with the final pitch fall this marks the end of an utterance and helps parsing.
"
Class {
	#name : 'PAMClauseFinalLengthening',
	#superclass : 'PAMDurationRule',
	#category : 'PAM-Core-Formant',
	#package : 'PAM-Core',
	#tag : 'Formant'
}

{ #category : 'rules' }
PAMClauseFinalLengthening >> factorFor: aPhoneme in: aContext [

	^ aContext isFinalSyllable
		  ifTrue: [ self lengthening ]
		  ifFalse: [ 1 ]
]

{ #category : 'rules' }
PAMClauseFinalLengthening >> lengthening [

	^ 1.4
]
