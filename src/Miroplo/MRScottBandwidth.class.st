"
I am a rule giving the kernel width of a `MRKernelDensity` (see `MRBandwidth`).
"
Class {
	#name : 'MRScottBandwidth',
	#superclass : 'MRBandwidth',
	#category : 'Miroplo-Density',
	#package : 'Miroplo',
	#tag : 'Density'
}

{ #category : 'computing' }
MRScottBandwidth >> factorForCount: anInteger [
	"Answer Scott's rule, n^(-1/5)."

	^ self factorForCount: anInteger dimension: 1
]

{ #category : 'computing' }
MRScottBandwidth >> factorForCount: anInteger dimension: aDimension [
	"Answer Scott's rule, n^(-1/(d+4))."

	^ anInteger ** (-1 / (aDimension + 4))
]
