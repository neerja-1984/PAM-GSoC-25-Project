"
## Overview
Abstract Strategy for one Klatt-style segmental duration rule (Klatt 1976, MITalk). `factorFor: aPhoneme in: aContext` answers a multiplier on the phoneme's *compressible* duration: 1 = unchanged, above 1 lengthens, below 1 shortens.

`PAMProsodyDecorator` multiplies the factors of all its rules and applies Klatt's equation `D = (inherent - minimum) * factor + minimum`, with the minimum a fixed fraction of the inherent duration, so no rule can collapse a phoneme.

Rules are independent and order does not matter. To add one, subclass and override `factorFor:in:`.

Subclasses: `PAMClauseFinalLengthening`, `PAMPostvocalicContextRule`, `PAMClusterShortening`.

**The numeric values are approximations of the published rules, kept in one method per rule so they can be tuned by ear.**
"
Class {
	#name : 'PAMDurationRule',
	#superclass : 'Object',
	#category : 'PAM-Core-Formant',
	#package : 'PAM-Core',
	#tag : 'Formant'
}

{ #category : 'rules' }
PAMDurationRule >> factorFor: aPhoneme in: aContext [
	"Multiplier on the compressible duration of aPhoneme between the neighbours of aContext; 1 = unchanged."

	^ self subclassResponsibility
]
