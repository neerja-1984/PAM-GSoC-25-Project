"
## Overview
Null Object of `PAMPitchContour`: leaves the pitch constant (ratio 1). Use it to compare against, or when an external contour is applied.
"
Class {
	#name : 'PAMFlatPitchContour',
	#superclass : 'PAMPitchContour',
	#category : 'PAM-Core-Formant',
	#package : 'PAM-Core',
	#tag : 'Formant'
}

{ #category : 'contour' }
PAMFlatPitchContour >> ratioAt: fraction context: aContext finalProgress: progress [

	^ 1
]
