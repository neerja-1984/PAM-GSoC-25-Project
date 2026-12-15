"
Tests for `PAMPhonemeTable`.
"
Class {
	#name : 'PAMPhonemeTableTest',
	#superclass : 'TestCase',
	#category : 'PAM-Core-Tests-Formant',
	#package : 'PAM-Core-Tests',
	#tag : 'Formant'
}

{ #category : 'tests' }
PAMPhonemeTableTest >> testDefaultIsSingleton [

	self assert: PAMPhonemeTable default identicalTo: PAMPhonemeTable default
]

{ #category : 'tests' }
PAMPhonemeTableTest >> testEveryConverterOutputHasAnEntry [

	| missing |
	PhonemeToIPAConvertor initializeDictionary.
	missing := (PhonemeToIPAConvertor classPool at: #IPAConversionDictionary) values asSet reject: [ :each |
		           each isEmpty or: [ PAMPhonemeTable default includesIpa: each ] ].
	self assert: missing isEmpty description: 'Missing: ' , missing printString
]

{ #category : 'tests' }
PAMPhonemeTableTest >> testEveryIpaOrderTokenHasAnEntry [

	| missing |
	missing := PAMDspUtility ipaOrder reject: [ :each | PAMPhonemeTable default includesIpa: each ].
	self assert: missing isEmpty description: 'Missing: ' , missing printString
]

{ #category : 'tests' }
PAMPhonemeTableTest >> testLookupAnswersTheSharedInstance [

	self assert: (PAMPhonemeTable default at: 'i_colon') identicalTo: (PAMPhonemeTable default at: 'i_colon')
]

{ #category : 'tests' }
PAMPhonemeTableTest >> testSubclassPerKind [

	| t |
	t := PAMPhonemeTable default.
	self assert: (t at: 'i_colon') class equals: PAMVowel.
	self assert: (t at: 'aɪ') class equals: PAMDiphthong.
	self assert: (t at: 'l') class equals: PAMGlide.
	self assert: (t at: 'm') class equals: PAMNasal.
	self assert: (t at: 's') class equals: PAMFricative.
	self assert: (t at: 'k') class equals: PAMStop.
	self assert: (t at: 'dʒ') class equals: PAMAffricate
]

{ #category : 'tests' }
PAMPhonemeTableTest >> testUnknownTokenAnswersSilence [

	self assert: (PAMPhonemeTable default at: 'not-a-token') class equals: PAMSilencePhoneme
]
