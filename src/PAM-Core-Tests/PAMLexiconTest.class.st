Class {
	#name : 'PAMLexiconTest',
	#superclass : 'TestCase',
	#category : 'PAM-Core-Tests',
	#package : 'PAM-Core-Tests'
}

{ #category : 'tests' }
PAMLexiconTest >> testDogAndRunAreNotLeftToTheReciter [

	self assert: (PAMLexicon default at: 'dog') equals: #( 'd' 'ɒ' 'g' ).
	self assert: (PAMLexicon default at: 'RUN') equals: #( 'r' 'ʌ' 'n' ).
	self assert: (PAMLexicon default at: 'xylophone') isNil
]
