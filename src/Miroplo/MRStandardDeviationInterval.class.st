"
I am an error interval of `scale` standard deviations of the observations on each side of their mean (seaborn's `errorbar='sd'`). See `MRErrorInterval`.
"
Class {
	#name : 'MRStandardDeviationInterval',
	#superclass : 'MRErrorInterval',
	#category : 'Miroplo-DotInterval',
	#package : 'Miroplo',
	#tag : 'DotInterval'
}

{ #category : 'computing' }
MRStandardDeviationInterval >> spreadOf: aSample [
	"Answer the standard deviation of aSample: the interval shows how the values spread."

	^ self standardDeviationOf: aSample
]
