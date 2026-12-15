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
PAMProsodyDecoratorTest >> pairsHat [

	^ {
		  { 'h'. 5 }.
		  { 'æ'. 5 }.
		  { 't'. 5 } }
]

{ #category : 'tests' }
PAMProsodyDecoratorTest >> testClauseFinalSyllableIsLongerThanWithoutRules [

	| with without |
	with := PAMProsodyDecorator new keyframesForPairs: {
			        { 'h'. 5 }.
			        { 'æ'. 5 }.
			        { 's'. 5 } }.
	without := self withoutRules keyframesForPairs: {
			           { 'h'. 5 }.
			           { 'æ'. 5 }.
			           { 's'. 5 } }.
	self assert: (self totalOf: with) > (self totalOf: without)
]

{ #category : 'tests' }
PAMProsodyDecoratorTest >> testDurationFactorIsTheProductOfTheRules [

	| decorator context |
	decorator := PAMProsodyDecorator new.
	context := (PAMPhonemeContext sequenceFor: {
			            { 'æ'. 5 }.
			            { 'p'. 5 } }) first.
	"final syllable 1.4 x before a voiceless stop 0.7"
	self assert: (decorator durationFactorFor: (PAMPhonemeTable default at: 'æ') in: context) closeTo: 0.98
]

{ #category : 'tests' }
PAMProsodyDecoratorTest >> testEmptyUtteranceHasNoKeyframes [

	self assert: (PAMProsodyDecorator new keyframesForPairs: #(  )) isEmpty
]

{ #category : 'tests' }
PAMProsodyDecoratorTest >> testFinalSyllableFallsFurtherThanDeclinationAlone [

	| contour frames lastFrame |
	contour := PAMPitchContour declination: 0.1 accent: 0 finalFall: 0.3.
	frames := (PAMProsodyDecorator new
		           pitchContour: contour;
		           yourself) keyframesForPairs: self pairsHat.
	lastFrame := frames last.
	self assert: lastFrame pitchRatio < (1 - 0.1)
]

{ #category : 'tests' }
PAMProsodyDecoratorTest >> testFlatContourKeepsEveryRatioAtOne [

	| frames |
	frames := (PAMProsodyDecorator new
		           pitchContour: PAMPitchContour flat;
		           yourself) keyframesForPairs: self pairsHat.
	self assert: (frames allSatisfy: [ :each | each pitchRatio = 1 ])
]

{ #category : 'tests' }
PAMProsodyDecoratorTest >> testFormantsAreNotTouched [

	| result |
	result := PAMProsodyDecorator new decorate: self keyframes stress: 6.
	self assert: result first target f1 equals: 500.
	self assert: result first target f2 equals: 1500
]

{ #category : 'tests' }
PAMProsodyDecoratorTest >> testKlattEquationNeverCollapsesAPhoneme [
	"A rule asking for factor 0 leaves the minimum: 45% of the inherent duration."

	| ruleClass decorator frames |
	ruleClass := PAMDurationRule newAnonymousSubclass.
	ruleClass compile: 'factorFor: aPhoneme in: aContext
	^ 0'.
	decorator := PAMProsodyDecorator new
		             durationRules: { ruleClass new };
		             yourself.
	frames := decorator
		          applyDurationRulesTo: { (PAMFrame silenceFor: 0.1) }
		          of: (PAMPhonemeTable default at: 't')
		          in: PAMPhonemeContext alone.
	self assert: frames first duration closeTo: 0.045.
	self assert: decorator minimumFraction equals: 0.45
]

{ #category : 'tests' }
PAMProsodyDecoratorTest >> testLengtheningAboveOneIsAppliedToTheCompressiblePartOnly [
	"D = (inherent - minimum) * 1.4 + minimum = 0.1 * (0.45 + 0.55 * 1.4)"

	| decorator frames |
	decorator := PAMProsodyDecorator new
		             durationRules: { PAMClauseFinalLengthening new };
		             yourself.
	frames := decorator
		          applyDurationRulesTo: { (PAMFrame silenceFor: 0.1) }
		          of: (PAMPhonemeTable default at: 'æ')
		          in: (PAMPhonemeContext sequenceFor: { { 'æ'. 5 } }) first.
	self assert: frames first duration closeTo: 0.1 * (0.45 + (0.55 * 1.4))
]

{ #category : 'tests' }
PAMProsodyDecoratorTest >> testNeutralStressLeavesKeyframesUnchanged [

	| result |
	result := PAMProsodyDecorator new decorate: self keyframes stress: 5.
	self assert: result first duration closeTo: 0.1.
	self assert: result first target amp closeTo: 0.8
]

{ #category : 'tests' }
PAMProsodyDecoratorTest >> testPitchFallsAcrossTheUtterance [

	| frames |
	frames := PAMProsodyDecorator new keyframesForPairs: self pairsHat.
	self assert: frames first pitchRatio > frames last pitchRatio.
	self assert: (frames collect: #pitchRatio) min > 0.5
]

{ #category : 'tests' }
PAMProsodyDecoratorTest >> testScheduleForTextCarriesPitchAndAspiration [

	| schedule |
	schedule := PAMProsodyDecorator new scheduleForText: 'top'.
	self assert: (schedule keyframes anySatisfy: [ :each | each aspiration > 0 ]).
	self assert: (schedule keyframes anySatisfy: [ :each | each pitchRatio < 1 ])
]

{ #category : 'tests' }
PAMProsodyDecoratorTest >> testScheduleForTextHasFrames [

	self assert: (PAMProsodyDecorator new scheduleForText: 'hello world') frames notEmpty
]

{ #category : 'tests' }
PAMProsodyDecoratorTest >> testStressedVowelHasAHigherPitchThanItsNeighbours [

	| contour frames vowel |
	contour := PAMPitchContour declination: 0 accent: 0.2 finalFall: 0.
	frames := (PAMProsodyDecorator new
		           pitchContour: contour;
		           yourself) keyframesForPairs: {
			          { 'h'. 5 }.
			          { 'æ'. 6 }.
			          { 't'. 5 } }.
	vowel := frames detectMax: #duration.
	self assert: vowel pitchRatio closeTo: 1.2
]

{ #category : 'tests' }
PAMProsodyDecoratorTest >> testStrongStressIsLouderAndLonger [

	| result |
	result := PAMProsodyDecorator new decorate: self keyframes stress: 6.
	self assert: result first duration > 0.1.
	self assert: result first target amp > 0.8
]

{ #category : 'tests' }
PAMProsodyDecoratorTest >> testUtteranceWithoutAVowelStillGetsFrames [

	self deny: (PAMProsodyDecorator new keyframesForPairs: {
				 { 's'. 5 }.
				 { 't'. 5 } }) isEmpty
]

{ #category : 'tests' }
PAMProsodyDecoratorTest >> testVowelBeforeAVoicelessStopIsShorterThanBeforeAVoicedOne [

	| decorator voiceless voiced |
	decorator := PAMProsodyDecorator new
		             durationRules: { PAMPostvocalicContextRule new };
		             yourself.
	voiceless := (decorator keyframesForPairs: {
			              { 'æ'. 5 }.
			              { 'p'. 5 } }) detectMax: #duration.
	voiced := (decorator keyframesForPairs: {
			           { 'æ'. 5 }.
			           { 'b'. 5 } }) detectMax: #duration.
	self assert: voiceless duration < voiced duration
]

{ #category : 'tests' }
PAMProsodyDecoratorTest >> testWeakStressIsSofterAndShorter [

	| result |
	result := PAMProsodyDecorator new decorate: self keyframes stress: 4.
	self assert: result first duration < 0.1.
	self assert: result first target amp < 0.8
]

{ #category : 'tests' }
PAMProsodyDecoratorTest >> totalOf: frames [

	^ frames inject: 0 into: [ :sum :each | sum + each duration ]
]

{ #category : 'tests' }
PAMProsodyDecoratorTest >> withoutRules [

	^ PAMProsodyDecorator new
		  durationRules: #(  );
		  yourself
]
