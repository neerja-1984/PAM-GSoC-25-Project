"
## Overview
`PAMFormantDsp` is the *Facade* of the formant voice. It runs text through the Reciter (text to IPA), the `PAMPhonemeTable` and a `PAMFrameSchedule`, then plays the frames into a DSP built by `PAMFormantDspBuilder`. No sample files are needed.

Playback runs in a forked process so the image stays responsive. Frames are paced against the clock (not with chained delays), so timing does not drift.

## Usage
```language=Pharo
PAMFormantDsp new sayText: 'hello world'.
(PAMFormantDsp new pitch: 220) sayText: 'hello world'.
```

Each frame sets `Pitch` to the speaker pitch times the frame's `pitchRatio` (declination, accent and final fall come from the decorator).
"
Class {
	#name : 'PAMFormantDsp',
	#superclass : 'Object',
	#instVars : [
		'dsp',
		'pitch',
		'process'
	],
	#category : 'PAM-Core-Formant',
	#package : 'PAM-Core',
	#tag : 'Formant'
}

{ #category : 'presets' }
PAMFormantDsp class >> adultPitch [

	^ 120
]

{ #category : 'presets' }
PAMFormantDsp class >> childPitch [

	^ 250
]

{ #category : 'execution' }
PAMFormantDsp >> cleanUp [

	| old |
	old := dsp.
	dsp := nil.
	old ifNotNil: [
			old stop.
			old destroy ]
]

{ #category : 'execution' }
PAMFormantDsp >> cleanUpIfCurrent: aDsp [

	dsp == aDsp ifTrue: [ self cleanUp ]
]

{ #category : 'accessing' }
PAMFormantDsp >> dsp [

	^ dsp
]

{ #category : 'initialization' }
PAMFormantDsp >> initialize [

	super initialize.
	pitch := 120
]

{ #category : 'accessing' }
PAMFormantDsp >> pitch [

	^ pitch
]

{ #category : 'accessing' }
PAMFormantDsp >> pitch: hertz [

	pitch := hertz
]

{ #category : 'execution' }
PAMFormantDsp >> play: frames on: current every: stepSeconds [
	"current is the DSP this playback owns; stop quietly as soon as it is no longer the live one. Each frame also sets the pitch (base pitch x the frame's contour ratio)."

	| startMs stepMs basePitch |
	startMs := Time millisecondClockValue.
	stepMs := stepSeconds * 1000.
	basePitch := pitch.
	frames doWithIndex: [ :frame :i |
			current == dsp ifFalse: [ ^ self ].
			frame applyTo: current pitch: basePitch.
			(Delay forMilliseconds: (startMs + (i * stepMs) - Time millisecondClockValue max: 0)) wait ].
	current == dsp ifFalse: [ ^ self ].
	current setValue: 0 parameter: 'Amp'.
	(Delay forMilliseconds: 150) wait.
	self cleanUpIfCurrent: current.
	PAMDspUtility log: '--------------- EOD formant playback -----------------'
]

{ #category : 'execution' }
PAMFormantDsp >> playSchedule: schedule label: aString [

	| playing |
	self cleanUp.
	playing := PAMFormantDspBuilder new build.
	dsp := playing.
	playing setValue: pitch parameter: 'Pitch'.
	PAMDspUtility log: '--------------- Formant playback for "' , aString , '" -----------------'.
	process := [ self play: schedule frames on: playing every: schedule step ] fork
]

{ #category : 'execution' }
PAMFormantDsp >> sayText: aString [
	"Speak aString with the formant voice. Answers at once; playback is forked."

	self sayText: aString asChild: false
]

{ #category : 'execution' }
PAMFormantDsp >> sayText: aString asChild: isChild [
	"As sayText:, with the stress prosody of the Reciter and the adult or child pitch."

	self pitch: (isChild
			 ifTrue: [ self class childPitch ]
			 ifFalse: [ self class adultPitch ]).
	self playSchedule: (PAMProsodyDecorator new scheduleForText: aString) label: aString
]
