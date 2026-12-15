"
## Overview
`PAMPhoneme` is the abstract *Strategy* for one IPA token. Subclasses decide how the token turns into keyframes (`PAMFrame`).

`framesIn: aPhonemeContext` is the *Template Method*: `onsetFramesIn:` + `closureFramesIn:` + `bodyFramesIn:` (trimmed to make room for the glides) + `offsetFramesIn:`. The context carries the neighbouring phonemes, so a stop can aspirate through the next vowel's formants and a vowel can glide to and from a consonant's `locus` (see `PAMLocus`). `frames` is the context-free version.

Vocalic phonemes (vowel, diphthong, glide) add the onset/offset glides through `TPAMVocalic`; consonants answer `transitionIntoFrames:` / `transitionOutOfFrames:` from their locus (Null Object when they have none).

Instances are shared and immutable (see `PAMPhonemeTable`).

## Usage
```language=Pharo
(PAMPhonemeTable default at: 'i_colon') frames.
| context |
context := (PAMPhonemeContext sequenceFor: { { 't'. 5 }. { 'æ'. 5 } }) first.
(PAMPhonemeTable default at: 't') framesIn: context.   ""closure, burst, aspiration through the vowel""
```
"
Class {
	#name : 'PAMPhoneme',
	#superclass : 'Object',
	#instVars : [
		'ipa',
		'duration',
		'target',
		'voiced',
		'noise',
		'locus'
	],
	#category : 'PAM-Core-Formant',
	#package : 'PAM-Core',
	#tag : 'Formant'
}

{ #category : 'instance creation' }
PAMPhoneme class >> ipa: aString duration: seconds target: aTarget voiced: aVoiced noise: aNoise [

	^ self new
		  setIpa: aString
		  duration: seconds
		  target: aTarget
		  voiced: aVoiced
		  noise: aNoise
]

{ #category : 'frames' }
PAMPhoneme >> bodyFrames [
	"Hook: the sounding part. A steady frame by default."

	^ { self steadyFrame }
]

{ #category : 'frames' }
PAMPhoneme >> bodyFramesIn: aContext [

	^ self bodyFrames
]

{ #category : 'frames' }
PAMPhoneme >> bodyFramesIn: aContext trimmedBy: seconds [
	"The body frames, shortened by seconds in total (but never below 40% of their length) to make room for glides."

	| body total factor |
	body := self bodyFramesIn: aContext.
	seconds = 0 ifTrue: [ ^ body ].
	total := self totalDurationOf: body.
	total = 0 ifTrue: [ ^ body ].
	factor := total - seconds / total max: 0.4.
	^ body collect: [ :each | each withDuration: each duration * factor ]
]

{ #category : 'frames' }
PAMPhoneme >> closureFrames [
	"Hook: frames before the body (silence for stops). None by default."

	^ #(  )
]

{ #category : 'frames' }
PAMPhoneme >> closureFramesIn: aContext [

	^ self closureFrames
]

{ #category : 'accessing' }
PAMPhoneme >> duration [

	^ duration
]

{ #category : 'frames' }
PAMPhoneme >> frames [
	"Context-free keyframes: the phoneme with no neighbours."

	^ self framesIn: PAMPhonemeContext alone
]

{ #category : 'frames' }
PAMPhoneme >> framesIn: aContext [
	"Template Method: the keyframes that realise this phoneme between the neighbours of aContext. Subclasses override only the hooks: closureFramesIn:, bodyFramesIn:, onsetFramesIn:, offsetFramesIn:. The onset and offset glides take their time from the body, so the phoneme keeps its length."

	| onset offset |
	onset := self onsetFramesIn: aContext.
	offset := self offsetFramesIn: aContext.
	^ onset , (self closureFramesIn: aContext)
	  , (self bodyFramesIn: aContext trimmedBy: (self totalDurationOf: onset) + (self totalDurationOf: offset)) , offset
]

{ #category : 'accessing' }
PAMPhoneme >> ipa [

	^ ipa
]

{ #category : 'testing' }
PAMPhoneme >> isConsonantal [
	"Is this a consonant for the purposes of clusters? False for vocalic phonemes (TPAMVocalic) and silence."

	^ true
]

{ #category : 'accessing' }
PAMPhoneme >> isSyllabic [
	"Is this phoneme the nucleus of a syllable?"

	^ false
]

{ #category : 'accessing' }
PAMPhoneme >> isVocalic [
	"Does this phoneme carry voiced formants that glide to and from consonant loci? Answered true by TPAMVocalic."

	^ false
]

{ #category : 'accessing' }
PAMPhoneme >> leadTarget [
	"The formant target at the start of this phoneme."

	^ target
]

{ #category : 'accessing' }
PAMPhoneme >> locus [
	"Place of articulation as seen by the neighbouring vowels (see PAMLocus). The Null Object when there is none."

	^ locus
]

{ #category : 'accessing' }
PAMPhoneme >> locus: aLocus [

	locus := aLocus
]

{ #category : 'accessing' }
PAMPhoneme >> noise [

	^ noise
]

{ #category : 'frames' }
PAMPhoneme >> offsetFramesIn: aContext [
	"Glide out towards the next consonant. Only vocalic phonemes have one (TPAMVocalic)."

	^ #(  )
]

{ #category : 'frames' }
PAMPhoneme >> onsetFramesIn: aContext [
	"Glide in from the previous consonant. Only vocalic phonemes have one (TPAMVocalic)."

	^ #(  )
]

{ #category : 'printing' }
PAMPhoneme >> printOn: aStream [

	aStream nextPutAll: self class name , '(' , ipa printString , ')'
]

{ #category : 'initialization' }
PAMPhoneme >> setIpa: aString duration: seconds target: aTarget voiced: aVoiced noise: aNoise [

	ipa := aString.
	duration := seconds.
	target := aTarget.
	voiced := aVoiced.
	noise := aNoise.
	locus := PAMLocus none
]

{ #category : 'frames' }
PAMPhoneme >> steadyFrame [

	^ PAMFrame
		  duration: duration
		  target: target
		  voiced: voiced
		  noise: noise
]

{ #category : 'accessing' }
PAMPhoneme >> target [

	^ target
]

{ #category : 'printing' }
PAMPhoneme >> totalDuration [

	^ self frames inject: 0 into: [ :sum :each | sum + each duration ]
]

{ #category : 'frames' }
PAMPhoneme >> totalDurationOf: frames [

	^ frames inject: 0 into: [ :sum :each | sum + each duration ]
]

{ #category : 'accessing' }
PAMPhoneme >> trailTarget [
	"The formant target at the end of this phoneme."

	^ target
]

{ #category : 'accessing' }
PAMPhoneme >> transitionIntoFrames: aVowelTarget [
	"Frames moving the formants from this consonant's locus into aVowelTarget, produced by the vowel that follows it."

	^ locus onsetFramesInto: aVowelTarget voiced: 1
]

{ #category : 'accessing' }
PAMPhoneme >> transitionOutOfFrames: aVowelTarget [
	"Frames moving the formants from aVowelTarget towards this consonant's locus, produced by the vowel that precedes it."

	^ locus offsetFramesFrom: aVowelTarget voiced: 1
]

{ #category : 'accessing' }
PAMPhoneme >> voiced [

	^ voiced
]

{ #category : 'testing' }
PAMPhoneme >> vowelLengtheningFactor [
	"How much this phoneme lengthens (above 1) or shortens (below 1) the vowel before it, see PAMPostvocalicContextRule."

	^ 1
]
