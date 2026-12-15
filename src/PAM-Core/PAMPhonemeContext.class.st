"
## Overview
`PAMPhonemeContext` is the Value Object a `PAMPhoneme` receives in `framesIn:` and a `PAMDurationRule` receives in `factorFor:in:`: the neighbouring phonemes (never nil: a `PAMSilencePhoneme` stands in at the edges), the Reciter stress value (4 weak, 5 neutral, 6 strong) and whether the phoneme belongs to the clause-final syllable (the last vowel and everything after it).

`PAMPhonemeContext sequenceFor: pairs` turns the `{ipa. stress}` pairs from `Parser pairIPAPhoneme:withStress:` into one context per phoneme, in order.

## Usage
```language=Pharo
PAMPhonemeContext alone.                 ""no neighbours, neutral stress""
(PAMPhonemeContext sequenceFor: { { 'h'. 5 }. { 'ə'. 6 } }) first next ipa.   ""'ə'""
```
"
Class {
	#name : 'PAMPhonemeContext',
	#superclass : 'Object',
	#instVars : [
		'previous',
		'next',
		'stress',
		'finalSyllable'
	],
	#category : 'PAM-Core-Formant',
	#package : 'PAM-Core',
	#tag : 'Formant'
}

{ #category : 'instance creation' }
PAMPhonemeContext class >> alone [
	"No neighbours, neutral stress, not clause final."

	^ self
		  previous: self edge
		  next: self edge
		  stress: self neutralStress
		  finalSyllable: false
]

{ #category : 'instance creation' }
PAMPhonemeContext class >> edge [
	"The phoneme standing beyond either end of an utterance (Null Object)."

	^ PAMSilencePhoneme unknown: '#'
]

{ #category : 'instance creation' }
PAMPhonemeContext class >> neutralStress [

	^ 5
]

{ #category : 'instance creation' }
PAMPhonemeContext class >> previous: aPrevious next: aNext stress: aStress finalSyllable: aBoolean [

	^ self new
		  setPrevious: aPrevious
		  next: aNext
		  stress: aStress
		  finalSyllable: aBoolean
]

{ #category : 'instance creation' }
PAMPhonemeContext class >> sequenceFor: pairs [
	"pairs: { ipa. stress } as answered by Parser pairIPAPhoneme:withStress:. One context per pair, in order. The clause-final syllable starts at the last syllabic phoneme (none: no phoneme is clause final)."

	| phonemes |
	phonemes := pairs collect: [ :pair | PAMPhonemeTable default at: pair first ].
	phonemes size to: 1 by: -1 do: [ :i |
	(phonemes at: i) isSyllabic ifTrue: [ ^ self sequenceFor: pairs phonemes: phonemes from: i ] ].
	^ self sequenceFor: pairs phonemes: phonemes from: phonemes size + 1
]

{ #category : 'instance creation' }
PAMPhonemeContext class >> sequenceFor: pairs phonemes: phonemes from: finalStart [

	^ (1 to: pairs size) collect: [ :i |
			  self
				  previous: (i > 1
						   ifTrue: [ phonemes at: i - 1 ]
						   ifFalse: [ self edge ])
				  next: (i < pairs size
						   ifTrue: [ phonemes at: i + 1 ]
						   ifFalse: [ self edge ])
				  stress: (pairs at: i) second
				  finalSyllable: i >= finalStart ]
]

{ #category : 'accessing' }
PAMPhonemeContext >> isFinalSyllable [

	^ finalSyllable
]

{ #category : 'accessing' }
PAMPhonemeContext >> isStressed [

	^ stress > self class neutralStress
]

{ #category : 'accessing' }
PAMPhonemeContext >> isWeak [

	^ stress < self class neutralStress
]

{ #category : 'accessing' }
PAMPhonemeContext >> next [

	^ next
]

{ #category : 'accessing' }
PAMPhonemeContext >> previous [

	^ previous
]

{ #category : 'accessing' }
PAMPhonemeContext >> setPrevious: aPrevious next: aNext stress: aStress finalSyllable: aBoolean [

	previous := aPrevious.
	next := aNext.
	stress := aStress.
	finalSyllable := aBoolean
]

{ #category : 'accessing' }
PAMPhonemeContext >> stress [

	^ stress
]
