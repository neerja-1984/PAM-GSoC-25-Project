"
## Overview
`PAMDiphthong` glides from its `target` to its `endTarget` while voiced.
"
Class {
	#name : 'PAMDiphthong',
	#superclass : 'PAMPhoneme',
	#traits : 'TPAMVocalic',
	#classTraits : 'TPAMVocalic classTrait',
	#instVars : [
		'endTarget'
	],
	#category : 'PAM-Core-Formant',
	#package : 'PAM-Core',
	#tag : 'Formant'
}

{ #category : 'frames' }
PAMDiphthong >> bodyFrames [

	^ {
		  (PAMFrame
			   duration: duration / 2
			   target: target
			   voiced: voiced
			   noise: noise).
		  (PAMFrame
			   duration: duration / 2
			   target: endTarget
			   voiced: voiced
			   noise: noise) }
]

{ #category : 'accessing' }
PAMDiphthong >> endTarget [

	^ endTarget
]

{ #category : 'accessing' }
PAMDiphthong >> endTarget: aTarget [

	endTarget := aTarget
]

{ #category : 'testing' }
PAMDiphthong >> isSyllabic [

	^ true
]

{ #category : 'testing' }
PAMDiphthong >> trailTarget [

	^ endTarget
]
