"
## Overview
`PAMAffricate` (ʈʃ dʒ) is a stop whose release is a full fricative.
"
Class {
	#name : 'PAMAffricate',
	#superclass : 'PAMStop',
	#category : 'PAM-Core-Formant',
	#package : 'PAM-Core',
	#tag : 'Formant'
}

{ #category : 'frames' }
PAMAffricate >> aspirationFramesIn: aContext [
	"An affricate releases into frication, not aspiration."

	^ #(  )
]

{ #category : 'as yet unclassified' }
PAMAffricate >> releaseFrames [
	"The release of an affricate is a fricative, with a gentle decay."

	| half |
	half := duration / 2.
	^ {
		  ((PAMFrame
			    duration: half
			    target: target
			    voiced: voiced
			    noise: 0.7) withAmpFactor: 0.8).
		  ((PAMFrame
			    duration: half
			    target: target
			    voiced: voiced
			    noise: 0.55) withAmpFactor: 0.4) }
]
