"
Decorator: wraps a phoneme's keyframes and applies the Parser stress rules (amplitude and duration), relative to the neutral stress 5.
"
Class {
	#name : 'PAMProsodyDecorator',
	#superclass : 'Object',
	#category : 'PAM-Core-Formant',
	#package : 'PAM-Core',
	#tag : 'Formant'
}

{ #category : 'decorating' }
PAMProsodyDecorator >> amplitudeFactorForStress: stress [

	^ (Parser amplitudeForStress: stress) / (Parser amplitudeForStress: self neutralStress)
]

{ #category : 'decorating' }
PAMProsodyDecorator >> decorate: keyframes stress: stress [
	"Answer the keyframes with the stress rules applied: louder and longer when strong, softer and shorter when weak."

	| ampFactor durationFactor |
	ampFactor := self amplitudeFactorForStress: stress.
	durationFactor := self durationFactorForStress: stress.
	^ keyframes collect: [ :each | (each withDuration: each duration * durationFactor) withAmpFactor: ampFactor ]
]

{ #category : 'decorating' }
PAMProsodyDecorator >> durationFactorForStress: stress [

	^ (Parser durationForStress: stress) / (Parser durationForStress: self neutralStress)
]

{ #category : 'decorating' }
PAMProsodyDecorator >> neutralStress [
	"Stress at which a keyframe is left untouched."

	^ 5
]

{ #category : 'decorating' }
PAMProsodyDecorator >> scheduleForText: aString [
	"A PAMFrameSchedule for aString whose keyframes follow the Reciter stress marks."

	| ipaTokens pairs |
	ipaTokens := PAMFrameSchedule ipaTokensFor: aString.
	pairs := Parser pairIPAPhoneme: ipaTokens withStress: (Reciter textToPhonemes: aString).
	^ PAMFrameSchedule keyframes:
		  (pairs gather: [ :pair | self decorate: (PAMPhonemeTable default at: pair first) frames stress: pair second ])
]
