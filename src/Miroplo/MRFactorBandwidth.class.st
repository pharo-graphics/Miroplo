"
I give the kernel of a `MRKernelDensity` a fixed factor of the sample standard deviation, whatever the count of values (see `MRBandwidth`).
"
Class {
	#name : 'MRFactorBandwidth',
	#superclass : 'MRBandwidth',
	#instVars : [
		'factor'
	],
	#category : 'Miroplo-Density',
	#package : 'Miroplo',
	#tag : 'Density'
}

{ #category : 'accessing' }
MRFactorBandwidth >> factor [

	^ factor
]

{ #category : 'accessing' }
MRFactorBandwidth >> factor: aNumber [

	factor := aNumber
]

{ #category : 'computing' }
MRFactorBandwidth >> factorForCount: anInteger [
	"Answer my factor, whatever the count."

	^ factor
]

{ #category : 'computing' }
MRFactorBandwidth >> factorForCount: anInteger dimension: aDimension [
	"Answer my factor, whatever the count and the dimension."

	^ factor
]
