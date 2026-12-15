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
PAMAffricate >> releaseFrame [
	"The release of an affricate is a full fricative."

	^ PAMFrame
		  duration: duration
		  target: target
		  voiced: voiced
		  noise: 0.8
]
