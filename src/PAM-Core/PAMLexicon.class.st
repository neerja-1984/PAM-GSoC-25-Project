"
Pronunciation exceptions: whole words whose IPA tokens override the SAM reciter, whose letter-to-sound rules get common words wrong (dog, run). Add a word with at:put:.
"
Class {
	#name : 'PAMLexicon',
	#superclass : 'Object',
	#instVars : [
		'entries'
	],
	#classVars : [
		'Default'
	],
	#category : 'PAM-Core-Formant',
	#package : 'PAM-Core',
	#tag : 'Formant'
}

{ #category : 'as yet unclassified' }
PAMLexicon class >> default [

	^ Default ifNil: [
			  Default := self new
				             loadEnglish;
				             yourself ]
]

{ #category : 'as yet unclassified' }
PAMLexicon class >> reset [

	Default := nil
]

{ #category : 'accessing' }
PAMLexicon >> at: aWord [
	"The IPA tokens of aWord, or nil when the reciter should decide."

	^ entries at: aWord asLowercase ifAbsent: [ nil ]
]

{ #category : 'accessing' }
PAMLexicon >> at: aWord put: ipaTokens [

	^ entries at: aWord asLowercase put: ipaTokens
]

{ #category : 'accessing' }
PAMLexicon >> initialize [

	super initialize.
	entries := Dictionary new
]

{ #category : 'accessing' }
PAMLexicon >> ipaTokensFor: aString [
	"Tokens of a text: lexicon words first, the reciter for every other word."

	| tokens |
	tokens := OrderedCollection new.
	(aString substrings: ' ') do: [ :word | tokens addAll: ((self at: word) ifNil: [ Reciter textToIPAPhonemes: word ]) ].
	^ tokens asArray
]

{ #category : 'loading' }
PAMLexicon >> loadEnglish [
	"Short-u words are /ʌ/ (the reciter says /uː/ for them); dog and its kin are /ɒ/."

	self
		at: 'dog' put: #( 'd' 'ɒ' 'g' );
		at: 'dogs' put: #( 'd' 'ɒ' 'g' 'z' );
		at: 'log' put: #( 'l' 'ɒ' 'g' );
		at: 'fog' put: #( 'f' 'ɒ' 'g' );
		at: 'frog' put: #( 'f' 'r' 'ɒ' 'g' );
		at: 'god' put: #( 'g' 'ɒ' 'd' );
		at: 'dot' put: #( 'd' 'ɒ' 't' );
		at: 'dock' put: #( 'd' 'ɒ' 'k' );
		at: 'doll' put: #( 'd' 'ɒ' 'l' );
		at: 'run' put: #( 'r' 'ʌ' 'n' );
		at: 'sun' put: #( 's' 'ʌ' 'n' );
		at: 'fun' put: #( 'f' 'ʌ' 'n' );
		at: 'bun' put: #( 'b' 'ʌ' 'n' );
		at: 'gun' put: #( 'g' 'ʌ' 'n' );
		at: 'cut' put: #( 'k' 'ʌ' 't' );
		at: 'but' put: #( 'b' 'ʌ' 't' );
		at: 'nut' put: #( 'n' 'ʌ' 't' );
		at: 'hut' put: #( 'h' 'ʌ' 't' );
		at: 'bus' put: #( 'b' 'ʌ' 's' );
		at: 'cup' put: #( 'k' 'ʌ' 'p' );
		at: 'mud' put: #( 'm' 'ʌ' 'd' );
		at: 'bug' put: #( 'b' 'ʌ' 'g' );
		at: 'rug' put: #( 'r' 'ʌ' 'g' );
		at: 'hug' put: #( 'h' 'ʌ' 'g' );
		at: 'duck' put: #( 'd' 'ʌ' 'k' );
		at: 'luck' put: #( 'l' 'ʌ' 'k' );
		at: 'up' put: #( 'ʌ' 'p' );
		at: 'us' put: #( 'ʌ' 's' );
		at: 'much' put: #( 'm' 'ʌ' 'ʈʃ' );
		at: 'just' put: #( 'dʒ' 'ʌ' 's' 't' );
		at: 'jump' put: #( 'dʒ' 'ʌ' 'm' 'p' );
		at: 'one' put: #( 'w' 'ʌ' 'n' );
		at: 'done' put: #( 'd' 'ʌ' 'n' );
		at: 'son' put: #( 's' 'ʌ' 'n' );
		at: 'love' put: #( 'l' 'ʌ' 'v' );
		at: 'some' put: #( 's' 'ʌ' 'm' );
		at: 'come' put: #( 'k' 'ʌ' 'm' )
]
