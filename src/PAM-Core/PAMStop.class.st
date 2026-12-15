"
## Overview
`PAMStop` is a silent (or voice-bar) closure, a short noise burst, then the release.
"
Class {
	#name : 'PAMStop',
	#superclass : 'PAMPhoneme',
	#instVars : [
		'closure',
		'burst'
	],
	#category : 'PAM-Core-Formant',
	#package : 'PAM-Core',
	#tag : 'Formant'
}

{ #category : 'frames' }
PAMStop >> bodyFrames [

	^ {
		  self burstFrame.
		  self releaseFrame }
]

{ #category : 'accessing' }
PAMStop >> burst [

	^ burst
]

{ #category : 'frames' }
PAMStop >> burstFrame [

	^ PAMFrame
		  duration: burst
		  target: target
		  voiced: voiced * 0.5
		  noise: 0.9
]

{ #category : 'accessing' }
PAMStop >> closure [

	^ closure
]

{ #category : 'accessing' }
PAMStop >> closure: closureSeconds burst: burstSeconds [

	closure := closureSeconds.
	burst := burstSeconds
]

{ #category : 'frames' }
PAMStop >> closureFrames [
	"Silent closure; voiced stops keep a faint low-F1 voice bar."

	^ { (PAMFrame
		   duration: closure
		   target: (PAMFormantTarget
				    f1: 150
				    f2: target f2
				    f3: target f3
				    amp: 0.12 * voiced)
		   voiced: voiced
		   noise: 0) }
]

{ #category : 'frames' }
PAMStop >> releaseFrame [

	^ PAMFrame
		  duration: duration
		  target: target
		  voiced: voiced
		  noise: (voiced > 0
				   ifTrue: [ 0.05 ]
				   ifFalse: [ 0.35 ])
]
