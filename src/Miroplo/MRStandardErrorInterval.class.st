"
I am an error interval of `scale` standard errors of the mean on each side of it (seaborn's `errorbar='se'`). See `MRErrorInterval`.
"
Class {
	#name : 'MRStandardErrorInterval',
	#superclass : 'MRErrorInterval',
	#category : 'Miroplo-DotInterval',
	#package : 'Miroplo',
	#tag : 'DotInterval'
}

{ #category : 'computing' }
MRStandardErrorInterval >> spreadOf: aSample [
	"Answer the standard error of the mean of aSample: the interval shows how precisely the mean is known."

	^ (self standardDeviationOf: aSample) / aSample size sqrt
]
