"
Tests for `PAMFrameSchedule`.
"
Class {
	#name : 'PAMFrameScheduleTest',
	#superclass : 'TestCase',
	#category : 'PAM-Core-Tests-Formant',
	#package : 'PAM-Core-Tests',
	#tag : 'Formant'
}

{ #category : 'tests' }
PAMFrameScheduleTest >> frameAt: f1 duration: seconds [

	^ PAMFrame
		  duration: seconds
		  target: (PAMFormantTarget
				   f1: f1
				   f2: 0
				   f3: 0
				   amp: 1)
		  voiced: 1
		  noise: 0
]

{ #category : 'tests' }
PAMFrameScheduleTest >> testEveryFrameLastsOneStep [

	| schedule |
	schedule := PAMFrameSchedule keyframes: {
			            (self frameAt: 0 duration: 0.1).
			            (self frameAt: 100 duration: 0.1) }.
	self assert: (schedule frames allSatisfy: [ :each | each duration = schedule step ])
]

{ #category : 'tests' }
PAMFrameScheduleTest >> testFrameCountIsDurationOverStep [

	| schedule |
	schedule := PAMFrameSchedule keyframes: {
			            (self frameAt: 0 duration: 0.1).
			            (self frameAt: 100 duration: 0.2) }.
	self assert: schedule frames size equals: 30.
	self assert: schedule totalDuration closeTo: 0.3
]

{ #category : 'tests' }
PAMFrameScheduleTest >> testHoldThenInterpolateTowardsNext [

	| frames f1s |
	frames := (PAMFrameSchedule keyframes: {
			           (self frameAt: 0 duration: 0.1).
			           (self frameAt: 100 duration: 0.1) }) frames.
	f1s := frames collect: [ :each | each target f1 ].
	self assert: (f1s first: 7) asArray equals: #( 0 0 0 0 0 0 0 ).
	self assert: (f1s copyFrom: 8 to: 10) asArray equals: #( 25 50 75 ).
	self assert: (f1s copyFrom: 11 to: 20) asSet asArray equals: #( 100 ).
	"the last keyframe fades out in amplitude instead of being cut"
	self assert: frames last target amp < frames first target amp
]

{ #category : 'tests' }
PAMFrameScheduleTest >> testInterpolationIsMonotonic [

	| f1s |
	f1s := (PAMFrameSchedule keyframes: {
			        (self frameAt: 0 duration: 0.1).
			        (self frameAt: 100 duration: 0.1) }) frames collect: [ :each | each target f1 ].
	self assert: f1s asArray = f1s asSortedCollection asArray
]

{ #category : 'tests' }
PAMFrameScheduleTest >> testShortKeyframeIsNotOverBlended [

	| frames |
	frames := (PAMFrameSchedule keyframes: {
			           (self frameAt: 0 duration: 0.01).
			           (self frameAt: 100 duration: 0.1) }) frames.
	self assert: frames first target f1 equals: 0
]

{ #category : 'tests' }
PAMFrameScheduleTest >> testTextBuildsFramesFromTheReciter [

	| schedule |
	schedule := PAMFrameSchedule text: 'hello world'.
	self assert: (schedule totalDuration between: 0.8 and: 1.2).
	self assert: (schedule frames anySatisfy: [ :each | each noise > 0 ])
]

{ #category : 'tests' }
PAMFrameScheduleTest >> testTokensUseThePhonemeTable [

	| schedule |
	schedule := PAMFrameSchedule tokens: #( 'i_colon' ).
	self assert: schedule frames size equals: 16
]

{ #category : 'tests' }
PAMFrameScheduleTest >> testUnknownTokenBecomesSilence [

	| schedule |
	schedule := PAMFrameSchedule tokens: #( '???' ).
	self assert: (schedule frames allSatisfy: [ :each | each target amp = 0 ])
]
