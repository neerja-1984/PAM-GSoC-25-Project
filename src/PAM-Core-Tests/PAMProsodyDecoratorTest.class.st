Class {
	#name : 'PAMProsodyDecoratorTest',
	#superclass : 'TestCase',
	#category : 'PAM-Core-Tests-Formant',
	#package : 'PAM-Core-Tests',
	#tag : 'Formant'
}

{ #category : 'tests' }
PAMProsodyDecoratorTest >> keyframes [

	^ { (PAMFrame
		   duration: 0.1
		   target: (PAMFormantTarget
				    f1: 500
				    f2: 1500
				    f3: 2500
				    amp: 0.8)
		   voiced: 1
		   noise: 0) }
]

{ #category : 'tests' }
PAMProsodyDecoratorTest >> testFormantsAreNotTouched [

	| result |
	result := PAMProsodyDecorator new decorate: self keyframes stress: 6.
	self assert: result first target f1 equals: 500.
	self assert: result first target f2 equals: 1500
]

{ #category : 'tests' }
PAMProsodyDecoratorTest >> testNeutralStressLeavesKeyframesUnchanged [

	| result |
	result := PAMProsodyDecorator new decorate: self keyframes stress: 5.
	self assert: result first duration closeTo: 0.1.
	self assert: result first target amp closeTo: 0.8
]

{ #category : 'tests' }
PAMProsodyDecoratorTest >> testScheduleForTextHasFrames [

	self assert: (PAMProsodyDecorator new scheduleForText: 'hello world') frames notEmpty
]

{ #category : 'tests' }
PAMProsodyDecoratorTest >> testStrongStressIsLouderAndLonger [

	| result |
	result := PAMProsodyDecorator new decorate: self keyframes stress: 6.
	self assert: result first duration > 0.1.
	self assert: result first target amp > 0.8
]

{ #category : 'tests' }
PAMProsodyDecoratorTest >> testWeakStressIsSofterAndShorter [

	| result |
	result := PAMProsodyDecorator new decorate: self keyframes stress: 4.
	self assert: result first duration < 0.1.
	self assert: result first target amp < 0.8
]
