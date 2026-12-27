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

	^ anInteger ** -0.2
]
