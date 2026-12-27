"
I am a rule giving the kernel width of a `MRKernelDensity` (see `MRBandwidth`).
"
Class {
	#name : 'MRSilvermanBandwidth',
	#superclass : 'MRBandwidth',
	#category : 'Miroplo-Density',
	#package : 'Miroplo',
	#tag : 'Density'
}

{ #category : 'computing' }
MRSilvermanBandwidth >> factorForCount: anInteger [
	"Answer Silverman's rule, (3n/4)^(-1/5)."

	^ anInteger * 3 / 4 ** -0.2
]
