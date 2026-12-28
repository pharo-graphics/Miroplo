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

	^ self factorForCount: anInteger dimension: 1
]

{ #category : 'computing' }
MRSilvermanBandwidth >> factorForCount: anInteger dimension: aDimension [
	"Answer Silverman's rule, (n(d+2)/4)^(-1/(d+4)); in two dimensions it is Scott's rule."

	^ (anInteger * (aDimension + 2) / 4) ** (-1 / (aDimension + 4))
]
