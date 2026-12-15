"
## Overview
*Decorator*: turns the Reciter output into prosodic keyframes. In order, for each phoneme:

1. its context frames (`PAMPhoneme>>framesIn:`)
2. the Parser stress rules: amplitude and duration relative to the neutral stress 5 (`decorate:stress:`)
3. the Klatt duration rules (`durationRules`, default `PAMClauseFinalLengthening`, `PAMPostvocalicContextRule`, `PAMClusterShortening`), applied with Klatt's equation `D = (inherent - minimum) * factor + minimum`, minimum = 45% of inherent
4. the pitch contour (`pitchContour`, a `PAMPitchContour`) written into each frame's `pitchRatio`, over the whole utterance

Both the rules and the contour are replaceable Strategies; `PAMPitchContour flat` and `durationRules: #()` turn them off.

## Usage
```language=Pharo
PAMProsodyDecorator new scheduleForText: 'hello world'.
PAMProsodyDecorator new keyframesForPairs: { { 'h'. 5 }. { 'æ'. 6 }. { 't'. 5 } }.
```
"
Class {
	#name : 'PAMProsodyDecorator',
	#superclass : 'Object',
	#instVars : [
		'durationRules',
		'pitchContour'
	],
	#category : 'PAM-Core-Formant',
	#package : 'PAM-Core',
	#tag : 'Formant'
}

{ #category : 'instance creation' }
PAMProsodyDecorator class >> defaultRules [
	"Klatt duration rules; each is independent."

	^ {
		  PAMClauseFinalLengthening new.
		  PAMPostvocalicContextRule new.
		  PAMClusterShortening new }
]

{ #category : 'decorating' }
PAMProsodyDecorator >> amplitudeFactorForStress: stress [

	^ (Parser amplitudeForStress: stress) / (Parser amplitudeForStress: self neutralStress)
]

{ #category : 'decorating' }
PAMProsodyDecorator >> applyDurationRulesTo: frames of: aPhoneme in: aContext [
	"Klatt's equation D = (inherent - minimum) * factor + minimum, with minimum = minimumFraction * inherent."

	| factor scale |
	factor := self durationFactorFor: aPhoneme in: aContext.
	factor = 1 ifTrue: [ ^ frames ].
	scale := self minimumFraction + (1 - self minimumFraction * factor).
	^ frames collect: [ :each | each withDuration: each duration * scale ]
]

{ #category : 'decorating' }
PAMProsodyDecorator >> applyPitchContourTo: groups contexts: contexts [
	"groups: one frame collection per phoneme. Answers every frame with its pitchRatio set from where it falls in the utterance."

	| total finalStart elapsed result |
	total := groups inject: 0 into: [ :sum :frames | frames inject: sum into: [ :s :each | s + each duration ] ].
	total = 0 ifTrue: [ ^ groups gather: [ :frames | frames ] ].
	finalStart := self finalSyllableStartIn: groups contexts: contexts default: total.
	elapsed := 0.
	result := OrderedCollection new.
	groups with: contexts do: [ :frames :context |
			frames do: [ :each |
					| middle progress |
					middle := elapsed + (each duration / 2).
					progress := (context isFinalSyllable and: [ total > finalStart ])
						            ifTrue: [ middle - finalStart / (total - finalStart) ]
						            ifFalse: [ 0 ].
					result add: (each withPitchRatio: (pitchContour ratioAt: middle / total context: context finalProgress: progress)).
					elapsed := elapsed + each duration ] ].
	^ result asArray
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
PAMProsodyDecorator >> durationFactorFor: aPhoneme in: aContext [
	"The product of all duration rule factors."

	^ durationRules inject: 1 into: [ :product :rule | product * (rule factorFor: aPhoneme in: aContext) ]
]

{ #category : 'decorating' }
PAMProsodyDecorator >> durationFactorForStress: stress [

	^ (Parser durationForStress: stress) / (Parser durationForStress: self neutralStress)
]

{ #category : 'decorating' }
PAMProsodyDecorator >> durationRules [

	^ durationRules
]

{ #category : 'decorating' }
PAMProsodyDecorator >> durationRules: aCollection [

	durationRules := aCollection
]

{ #category : 'decorating' }
PAMProsodyDecorator >> finalSyllableStartIn: groups contexts: contexts default: total [
	"Seconds from the start of the utterance to the first clause-final phoneme."

	| elapsed |
	elapsed := 0.
	groups with: contexts do: [ :frames :context |
			context isFinalSyllable ifTrue: [ ^ elapsed ].
			elapsed := frames inject: elapsed into: [ :sum :each | sum + each duration ] ].
	^ total
]

{ #category : 'decorating' }
PAMProsodyDecorator >> initialize [

	super initialize.
	durationRules := self class defaultRules.
	pitchContour := PAMPitchContour default
]

{ #category : 'decorating' }
PAMProsodyDecorator >> keyframesForPairs: pairs [
	"pairs: { ipa. stress } as answered by Parser pairIPAPhoneme:withStress:. For each phoneme: its frames between its neighbours, then the stress rules, the duration rules and finally the pitch contour over the whole utterance."

	| contexts groups |
	contexts := PAMPhonemeContext sequenceFor: pairs.
	groups := (1 to: pairs size) collect: [ :i |
			          | phoneme context |
			          phoneme := PAMPhonemeTable default at: (pairs at: i) first.
			          context := contexts at: i.
			          self
				          applyDurationRulesTo: (self decorate: (phoneme framesIn: context) stress: context stress)
				          of: phoneme
				          in: context ].
	^ self applyPitchContourTo: groups contexts: contexts
]

{ #category : 'decorating' }
PAMProsodyDecorator >> minimumFraction [
	"Klatt: the least a phoneme can be compressed to, as a fraction of its inherent duration."

	^ 0.45
]

{ #category : 'decorating' }
PAMProsodyDecorator >> neutralStress [
	"Stress at which a keyframe is left untouched."

	^ 5
]

{ #category : 'decorating' }
PAMProsodyDecorator >> pitchContour [

	^ pitchContour
]

{ #category : 'decorating' }
PAMProsodyDecorator >> pitchContour: aContour [

	pitchContour := aContour
]

{ #category : 'decorating' }
PAMProsodyDecorator >> scheduleForText: aString [
	"A PAMFrameSchedule for aString: keyframes follow the Reciter stress marks, Klatt duration rules and the pitch contour."

	| pairs |
	pairs := Parser pairIPAPhoneme: (PAMFrameSchedule ipaTokensFor: aString) withStress: (Reciter textToPhonemes: aString).
	^ PAMFrameSchedule keyframes: (self keyframesForPairs: pairs)
]
