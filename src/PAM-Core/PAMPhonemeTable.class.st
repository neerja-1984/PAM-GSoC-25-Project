"
## Overview
`PAMPhonemeTable` is the *Flyweight registry* and lazy *Singleton* of one shared `PAMPhoneme` per IPA token. Keys are exactly the strings of `PAMDspUtility ipaOrder`.

## Usage
```language=Pharo
PAMPhonemeTable default at: 'əʊ'.
PAMPhonemeTable default at: 'unknown'.   ""a PAMSilencePhoneme""
```
"
Class {
	#name : 'PAMPhonemeTable',
	#superclass : 'Object',
	#instVars : [
		'phonemes'
	],
	#classVars : [
		'Default'
	],
	#category : 'PAM-Core-Formant',
	#package : 'PAM-Core',
	#tag : 'Formant'
}

{ #category : 'accessing' }
PAMPhonemeTable class >> default [
	"Lazy singleton."

	^ Default ifNil: [ Default := self new loadEnglish ]
]

{ #category : 'accessing' }
PAMPhonemeTable class >> reset [

	Default := nil
]

{ #category : 'accessing' }
PAMPhonemeTable >> add: aPhoneme [

	phonemes at: aPhoneme ipa put: aPhoneme.
	^ aPhoneme
]

{ #category : 'loading' }
PAMPhonemeTable >> affricate: ipa formants: formants voiced: aVoiced [

	^ self add: ((PAMAffricate
			    ipa: ipa
			    duration: 0.09
			    target: (self target: formants amp: 0.5)
			    voiced: aVoiced
			    noise: 0)
			   closure: 0.05 burst: 0.01;
			   yourself)
]

{ #category : 'accessing' }
PAMPhonemeTable >> at: anIpaToken [
	"Flyweight lookup. Unknown tokens answer a PAMSilencePhoneme (Null Object)."

	^ phonemes at: anIpaToken ifAbsent: [ PAMSilencePhoneme unknown: anIpaToken ]
]

{ #category : 'loading' }
PAMPhonemeTable >> diphthong: ipa from: startIpa to: endIpa [

	^ self add: ((PAMDiphthong
			    ipa: ipa
			    duration: 0.20
			    target: (phonemes at: startIpa) target
			    voiced: 1
			    noise: 0)
			   endTarget: (phonemes at: endIpa) target;
			   yourself)
]

{ #category : 'loading' }
PAMPhonemeTable >> fricative: ipa formants: formants amp: anAmp voiced: aVoiced duration: seconds [

	^ self add: (PAMFricative
			   ipa: ipa
			   duration: seconds
			   target: (self target: formants amp: anAmp)
			   voiced: aVoiced
			   noise: (aVoiced > 0
					    ifTrue: [ 0.6 ]
					    ifFalse: [ 0.8 ]))
]

{ #category : 'loading' }
PAMPhonemeTable >> glide: ipa formants: formants duration: seconds [

	^ self add: (PAMGlide
			   ipa: ipa
			   duration: seconds
			   target: (self target: formants amp: 0.6)
			   voiced: 1
			   noise: 0)
]

{ #category : 'accessing' }
PAMPhonemeTable >> includesIpa: anIpaToken [

	^ phonemes includesKey: anIpaToken
]

{ #category : 'initialization' }
PAMPhonemeTable >> initialize [

	super initialize.
	phonemes := Dictionary new
]

{ #category : 'accessing' }
PAMPhonemeTable >> ipaTokens [

	^ phonemes keys asSortedCollection asArray
]

{ #category : 'loading' }
PAMPhonemeTable >> loadAffricates [

	self
		affricate: 'ʈʃ' formants: #( 2300 3300 4500 ) voiced: 0;
		affricate: 'dʒ' formants: #( 2300 3300 4500 ) voiced: 1
]

{ #category : 'loading' }
PAMPhonemeTable >> loadDiphthongs [

	self
		diphthong: 'aɪ' from: 'a_colon' to: 'i';
		diphthong: 'aʊ' from: 'a_colon' to: 'ʊ';
		diphthong: 'eɪ' from: 'e' to: 'i';
		diphthong: 'eə' from: 'e' to: 'ə';
		diphthong: 'ɔɪ' from: 'ɔ_colon' to: 'i';
		diphthong: 'əʊ' from: 'ə' to: 'ʊ';
		diphthong: 'ɪə' from: 'i' to: 'ə';
		diphthong: 'ʊə' from: 'ʊ' to: 'ə'
]

{ #category : 'loading' }
PAMPhonemeTable >> loadEnglish [

	self
		loadVowels;
		loadDiphthongs;
		loadGlides;
		loadNasals;
		loadFricatives;
		loadStops;
		loadAffricates;
		loadSpecials;
		loadLoci
]

{ #category : 'loading' }
PAMPhonemeTable >> loadFricatives [

	self
		fricative: 's'
		formants: #( 4500 5500 7000 )
		amp: 0.5
		voiced: 0
		duration: 0.11;
		fricative: 'z'
		formants: #( 4500 5500 7000 )
		amp: 0.5
		voiced: 0.6
		duration: 0.09;
		fricative: 'ʃ'
		formants: #( 2300 3300 4500 )
		amp: 0.5
		voiced: 0
		duration: 0.11;
		fricative: 'ʒ'
		formants: #( 2300 3300 4500 )
		amp: 0.5
		voiced: 0.6
		duration: 0.09;
		fricative: 'f'
		formants: #( 1200 3000 5500 )
		amp: 0.3
		voiced: 0
		duration: 0.10;
		fricative: 'v'
		formants: #( 1200 3000 5500 )
		amp: 0.35
		voiced: 0.6
		duration: 0.08;
		fricative: 'θ'
		formants: #( 1400 3500 6000 )
		amp: 0.25
		voiced: 0
		duration: 0.10;
		fricative: 'ð'
		formants: #( 1400 3500 6000 )
		amp: 0.3
		voiced: 0.6
		duration: 0.07;
		fricative: 'h'
		formants: #( 500 1500 2500 )
		amp: 0.4
		voiced: 0
		duration: 0.07
]

{ #category : 'loading' }
PAMPhonemeTable >> loadGlides [

	self
		glide: 'l' formants: #( 360 1300 2700 ) duration: 0.07;
		glide: 'r' formants: #( 310 1060 1380 ) duration: 0.08;
		glide: 'w' formants: #( 300 700 2200 ) duration: 0.07;
		glide: 'j' formants: #( 270 2290 3010 ) duration: 0.06
]

{ #category : 'loading' }
PAMPhonemeTable >> loadLoci [
	"Place of articulation per consonant (Flyweight: one PAMLocus per place, shared). F2/F3 are the formant frequencies the glides start from / head to; the velar locus depends on the vowel."

	| labial alveolar postalveolar velar |
	labial := PAMLocus f2: 800 f3: 2100 transition: 0.04.
	alveolar := PAMLocus f2: 1700 f3: 2600 transition: 0.04.
	postalveolar := PAMLocus f2: 1900 f3: 2500 transition: 0.04.
	velar := PAMVelarLocus transition: 0.05.
	{
		(labial -> #( 'p' 'b' 'm' 'f' 'v' )).
		(alveolar -> #( 't' 'd' 'n' 's' 'z' 'θ' 'ð' )).
		(postalveolar -> #( 'ʃ' 'ʒ' )).
		(velar -> #( 'k' 'g' 'ŋ' )) } do: [ :place | place value do: [ :ipa | (phonemes at: ipa) locus: place key ] ]
]

{ #category : 'loading' }
PAMPhonemeTable >> loadNasals [

	self
		nasal: 'm' formants: #( 250 1100 2200 ) duration: 0.08;
		nasal: 'n' formants: #( 250 1700 2600 ) duration: 0.08;
		nasal: 'ŋ' formants: #( 250 2000 2700 ) duration: 0.09
]

{ #category : 'loading' }
PAMPhonemeTable >> loadSpecials [
	"Tokens the IPA converter can emit that are not in PAMDspUtility ipaOrder."

	self
		vowel: 'ɪ' formants: #( 390 1990 2550 ) duration: 0.09;
		add: (PAMSilencePhoneme
				 ipa: 'ʔ'
				 duration: 0.04
				 target: PAMFormantTarget silence
				 voiced: 0
				 noise: 0)
]

{ #category : 'loading' }
PAMPhonemeTable >> loadStops [

	self
		stop: 'p' formants: #( 400 1100 2300 ) voiced: 0;
		stop: 'b' formants: #( 400 1100 2300 ) voiced: 1;
		stop: 't' formants: #( 1800 3300 5000 ) voiced: 0;
		stop: 'd' formants: #( 1800 3300 5000 ) voiced: 1;
		stop: 'k' formants: #( 1800 2300 3000 ) voiced: 0;
		stop: 'g' formants: #( 1800 2300 3000 ) voiced: 1
]

{ #category : 'loading' }
PAMPhonemeTable >> loadVowels [
	"F1 F2 F3 (Hz) after Peterson-Barney / Klatt style tables."

	self
		vowel: 'i_colon' formants: #( 270 2290 3010 ) duration: 0.16;
		vowel: 'i' formants: #( 390 1990 2550 ) duration: 0.09;
		vowel: 'e' formants: #( 530 1840 2480 ) duration: 0.10;
		vowel: 'æ' formants: #( 660 1720 2410 ) duration: 0.12;
		vowel: 'a_colon' formants: #( 730 1090 2440 ) duration: 0.16;
		vowel: 'ɒ' formants: #( 570 840 2410 ) duration: 0.10;
		vowel: 'ɔ_colon' formants: #( 500 700 2400 ) duration: 0.16;
		vowel: 'ʊ' formants: #( 440 1020 2240 ) duration: 0.09;
		vowel: 'u_colon' formants: #( 300 870 2240 ) duration: 0.16;
		vowel: 'ʌ' formants: #( 640 1190 2390 ) duration: 0.10;
		vowel: 'ɜ_colon' formants: #( 490 1350 1690 ) duration: 0.16;
		vowel: 'ə' formants: #( 500 1500 2500 ) duration: 0.07
]

{ #category : 'loading' }
PAMPhonemeTable >> nasal: ipa formants: formants duration: seconds [

	^ self add: (PAMNasal
			   ipa: ipa
			   duration: seconds
			   target: (self target: formants amp: 0.45)
			   voiced: 1
			   noise: 0)
]

{ #category : 'loading' }
PAMPhonemeTable >> stop: ipa formants: formants voiced: aVoiced [

	^ self add: ((PAMStop
			    ipa: ipa
			    duration: (aVoiced > 0
					     ifTrue: [ 0.03 ]
					     ifFalse: [ 0.04 ])
			    target: (self target: formants amp: 0.6)
			    voiced: aVoiced
			    noise: 0)
			   closure: 0.06 burst: 0.015;
			   yourself)
]

{ #category : 'loading' }
PAMPhonemeTable >> target: formants amp: anAmp [

	^ PAMFormantTarget
		  f1: formants first
		  f2: (formants at: 2)
		  f3: (formants at: 3)
		  amp: anAmp
]

{ #category : 'loading' }
PAMPhonemeTable >> vowel: ipa formants: formants duration: seconds [

	^ self add: (PAMVowel
			   ipa: ipa
			   duration: seconds
			   target: (self target: formants amp: 0.85)
			   voiced: 1
			   noise: 0)
]
