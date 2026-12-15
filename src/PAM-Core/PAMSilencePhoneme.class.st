"
## Overview
`PAMSilencePhoneme` is the *Null Object* returned for unknown tokens and pauses: it produces silence of its duration.
"
Class {
	#name : 'PAMSilencePhoneme',
	#superclass : 'PAMPhoneme',
	#category : 'PAM-Core-Formant',
	#package : 'PAM-Core',
	#tag : 'Formant'
}

{ #category : 'instance creation' }
PAMSilencePhoneme class >> unknown: aString [
	"Null Object for a token the table does not know."

	^ self
		  ipa: aString
		  duration: 0.05
		  target: PAMFormantTarget silence
		  voiced: 0
		  noise: 0
]

{ #category : 'frames' }
PAMSilencePhoneme >> bodyFrames [

	^ { (PAMFrame silenceFor: duration) }
]

{ #category : 'testing' }
PAMSilencePhoneme >> isConsonantal [

	^ false
]
