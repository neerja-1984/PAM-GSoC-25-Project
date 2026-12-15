"
## Overview
`PAMFrameSchedule` turns phoneme keyframes (`PAMFrame`) into a fixed-rate list of frames, one per `step` seconds (10 ms by default). Each keyframe is held, then linearly interpolated towards the next one over its last `transition` seconds (30 ms by default), which is what produces the transitions between phonemes. Keyframes of exactly one step (the locus glides and aspiration frames) are passed through untouched.

`tokens:` and `PAMProsodyDecorator>>scheduleForText:` build the keyframes with the neighbouring phonemes as context; only the decorator also applies stress, duration rules and the pitch contour.

## Usage
```language=Pharo
(PAMFrameSchedule text: 'hello world') frames.
(PAMFrameSchedule tokens: #('h' 'e' 'l')) totalDuration.
```
"
Class {
	#name : 'PAMFrameSchedule',
	#superclass : 'Object',
	#instVars : [
		'keyframes',
		'step',
		'transition'
	],
	#category : 'PAM-Core-Formant',
	#package : 'PAM-Core',
	#tag : 'Formant'
}

{ #category : 'instance creation' }
PAMFrameSchedule class >> ipaTokensFor: aString [

	self prepareReciter.
	^ PAMLexicon default ipaTokensFor: aString
]

{ #category : 'instance creation' }
PAMFrameSchedule class >> keyframes: aCollection [

	^ self new setKeyframes: aCollection
]

{ #category : 'instance creation' }
PAMFrameSchedule class >> prepareReciter [
	"The Reciter tables are lazily built. Make sure they exist before using it."

	(AlphabetUtility classPool at: #RulesDictionaryByLetter) ifNil: [ AlphabetUtility initializeDictionary ].
	(PunctuationUtility classPool at: #RulesDictionaryByLetter) ifNil: [ PunctuationUtility initializeDictionary ].
	(PhonemeToIPAConvertor classPool at: #IPAConversionDictionary) ifNil: [ PhonemeToIPAConvertor initializeDictionary ]
]

{ #category : 'instance creation' }
PAMFrameSchedule class >> text: aString [

	^ self tokens: (self ipaTokensFor: aString)
]

{ #category : 'instance creation' }
PAMFrameSchedule class >> tokens: ipaTokens [
	"ipaTokens: a collection of IPA strings as answered by Reciter textToIPAPhonemes:. Neutral stress, but the neighbours still shape the transitions."

	| contexts |
	contexts := PAMPhonemeContext sequenceFor: (ipaTokens collect: [ :each |
				             {
					             each.
					             PAMPhonemeContext neutralStress } ]).
	^ self keyframes:
		  ((1 to: ipaTokens size) gather: [ :i | (PAMPhonemeTable default at: (ipaTokens at: i)) framesIn: (contexts at: i) ])
]

{ #category : 'scheduling' }
PAMFrameSchedule >> frames [
	"One frame per step. Each keyframe is held, then blended towards the next in its last transition seconds."

	| result |
	result := OrderedCollection new.
	keyframes withIndexDo: [ :key :i | result addAll: (self framesFor: key next: (keyframes at: i + 1 ifAbsent: [ nil ])) ].
	^ result asArray
]

{ #category : 'scheduling' }
PAMFrameSchedule >> framesFor: aKeyframe next: nextKeyframe [
	"The last keyframe fades to silence (formants held) over its final transition instead of being cut."

	| count tail target |
	count := (aKeyframe duration / step) rounded max: 1.
	tail := ((transition / step) rounded max: 1) min: count // 2.
	target := nextKeyframe ifNil: [
			          PAMFrame
				          duration: step
				          target: (aKeyframe target withAmp: 0)
				          voiced: 0
				          noise: 0 ].
	^ (1 to: count) collect: [ :j |
			  | k |
			  k := j - (count - tail).
			  k > 0
				  ifTrue: [ (aKeyframe blendTo: target at: k / (tail + 1)) withDuration: step ]
				  ifFalse: [ aKeyframe withDuration: step ] ]
]

{ #category : 'accessing' }
PAMFrameSchedule >> keyframes [

	^ keyframes
]

{ #category : 'initialization' }
PAMFrameSchedule >> setKeyframes: aCollection [

	keyframes := aCollection.
	step := 0.01.
	transition := 0.03
]

{ #category : 'accessing' }
PAMFrameSchedule >> step [

	^ step
]

{ #category : 'accessing' }
PAMFrameSchedule >> step: seconds [

	step := seconds
]

{ #category : 'scheduling' }
PAMFrameSchedule >> totalDuration [

	^ self frames size * step
]

{ #category : 'accessing' }
PAMFrameSchedule >> transition [

	^ transition
]

{ #category : 'accessing' }
PAMFrameSchedule >> transition: seconds [

	transition := seconds
]
