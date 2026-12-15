"
## Overview
`PAMStop` is a silent (or voice-bar) closure, a short noise burst, then the release.

Context aware (`framesIn:`):
- the voice bar of the closure already heads for the consonant's locus
- a **voiceless** stop right before a vowel replaces the release with **aspiration** (`aspirationDuration`, default 40 ms): glottal noise (`PAMFrame aspiration`) injected before the formant filters, so the *following vowel's* resonances shape it while the formants glide from the locus into the vowel and voicing builds up. A weak-stress stop aspirates less.
- a stop with no following vowel (word final, before a consonant) keeps the plain decaying release
- a voiced stop does not aspirate; the vowel after it glides in from the locus instead (`TPAMVocalic`)
- `PAMAffricate` never aspirates.
"
Class {
	#name : 'PAMStop',
	#superclass : 'PAMPhoneme',
	#instVars : [
		'closure',
		'burst',
		'aspirationDuration'
	],
	#category : 'PAM-Core-Formant',
	#package : 'PAM-Core',
	#tag : 'Formant'
}

{ #category : 'frames' }
PAMStop >> aspirationDuration [
	"Seconds of aspiration (voice onset delay) after the burst of a voiceless stop before a vowel."

	^ aspirationDuration
]

{ #category : 'frames' }
PAMStop >> aspirationDuration: seconds [

	aspirationDuration := seconds
]

{ #category : 'frames' }
PAMStop >> aspirationFramesIn: aContext [
	"Glottal noise injected before the formant filters (frame aspiration), so the next vowel's resonances shape it. Its formants glide from the locus into the vowel while voicing builds up. Empty unless this is a voiceless stop right before a vocalic phoneme."

	| vowel virtual n level |
	(voiced = 0 and: [ aContext next isVocalic ]) ifFalse: [ ^ #(  ) ].
	vowel := aContext next leadTarget.
	virtual := locus virtualTargetFor: vowel.
	n := (aspirationDuration / PAMLocus glideStep) rounded max: 1.
	level := aContext isWeak
		         ifTrue: [ 0.6 ]
		         ifFalse: [ 0.9 ].
	^ (0 to: n - 1) collect: [ :i |
			  | t |
			  t := i / n.
			  (PAMFrame
				   duration: PAMLocus glideStep
				   target: ((virtual blendTo: vowel at: t) withAmp: vowel amp * (0.5 + (0.4 * t)))
				   voiced: 0.9 * t
				   noise: 0) withAspiration: level * (1 - (0.4 * t)) ]
]

{ #category : 'frames' }
PAMStop >> bodyFrames [

	^ { self burstFrame } , self releaseFrames
]

{ #category : 'frames' }
PAMStop >> bodyFramesIn: aContext [
	"Burst, then (voiceless stop before a vowel) aspiration through the vowel's formants, otherwise the decaying release."

	| aspirated |
	aspirated := self aspirationFramesIn: aContext.
	^ aspirated isEmpty
		  ifTrue: [ self bodyFrames ]
		  ifFalse: [ { self burstFrame } , aspirated ]
]

{ #category : 'accessing' }
PAMStop >> burst [

	^ burst
]

{ #category : 'frames' }
PAMStop >> burstFrame [
	"Softened: lower noise and amplitude so the stop does not pop."

	^ (PAMFrame
		   duration: burst
		   target: target
		   voiced: voiced * 0.5
		   noise: 0.6) withAmpFactor: 0.7
]

{ #category : 'accessing' }
PAMStop >> closure [

	^ closure
]

{ #category : 'accessing' }
PAMStop >> closure: closureSeconds burst: burstSeconds [

	closure := closureSeconds.
	burst := burstSeconds.
	aspirationDuration := 0.04
]

{ #category : 'frames' }
PAMStop >> closureFrames [

	^ self closureFramesIn: PAMPhonemeContext alone
]

{ #category : 'frames' }
PAMStop >> closureFramesIn: aContext [
	"Silent closure; voiced stops keep a faint low-F1 voice bar. Before a vowel the bar's F2/F3 already head for the locus."

	| base |
	base := (aContext next isVocalic and: [ locus hasTransition ])
		        ifTrue: [ locus virtualTargetFor: aContext next leadTarget ]
		        ifFalse: [ target ].
	^ { (PAMFrame
		   duration: closure
		   target: (PAMFormantTarget
				    f1: 150
				    f2: base f2
				    f3: base f3
				    amp: 0.12 * voiced)
		   voiced: voiced
		   noise: 0) }
]

{ #category : 'as yet unclassified' }
PAMStop >> releaseFrames [
	"A decaying release (two steps) instead of a flat one, so word-final stops die away gently."

	| base half |
	base := voiced > 0
		        ifTrue: [ 0.05 ]
		        ifFalse: [ 0.25 ].
	half := duration / 2.
	^ {
		  ((PAMFrame
			    duration: half
			    target: target
			    voiced: voiced
			    noise: base) withAmpFactor: 0.7).
		  ((PAMFrame
			    duration: half
			    target: target
			    voiced: voiced
			    noise: base / 2) withAmpFactor: 0.35) }
]

{ #category : 'frames' }
PAMStop >> transitionIntoFrames: aVowelTarget [
	"A voiceless stop moved the formants during its aspiration already."

	^ voiced = 0
		  ifTrue: [ #(  ) ]
		  ifFalse: [ super transitionIntoFrames: aVowelTarget ]
]

{ #category : 'testing' }
PAMStop >> vowelLengtheningFactor [

	^ voiced = 0
		  ifTrue: [ 0.7 ]
		  ifFalse: [ 1.2 ]
]
