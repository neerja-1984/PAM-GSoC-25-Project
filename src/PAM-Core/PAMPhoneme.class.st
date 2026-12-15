"
## Overview
`PAMPhoneme` is the abstract *Strategy* for one IPA token. Subclasses decide how the token turns into keyframes (`PAMFrame`) by overriding the hooks of the *Template Method* `frames`: `closureFrames` then `bodyFrames`.

Instances are shared and immutable (see `PAMPhonemeTable`).

## Usage
```language=Pharo
(PAMPhonemeTable default at: 'i_colon') frames.
(PAMPhonemeTable default at: 'd') frames.   ""closure + burst""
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
		'noise'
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
PAMPhoneme >> closureFrames [
	"Hook: frames before the body (silence for stops). None by default."

	^ #(  )
]

{ #category : 'accessing' }
PAMPhoneme >> duration [

	^ duration
]

{ #category : 'frames' }
PAMPhoneme >> frames [
	"Template Method: the keyframes that realise this phoneme, in order."

	^ self closureFrames , self bodyFrames
]

{ #category : 'accessing' }
PAMPhoneme >> ipa [

	^ ipa
]

{ #category : 'accessing' }
PAMPhoneme >> noise [

	^ noise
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
	noise := aNoise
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

{ #category : 'accessing' }
PAMPhoneme >> voiced [

	^ voiced
]
