"
I am the confidence interval of the mean at a level in percent (`level:`, 95 by default): a standard error interval whose scale is the critical value of the normal law at that level (seaborn's `errorbar=('ci', 95)`, computed there by bootstrap). See `MRErrorInterval`.
"
Class {
	#name : 'MRConfidenceInterval',
	#superclass : 'MRStandardErrorInterval',
	#instVars : [
		'level'
	],
	#category : 'Miroplo-DotInterval',
	#package : 'Miroplo',
	#tag : 'DotInterval'
}

{ #category : 'instance creation' }
MRConfidenceInterval class >> level: aPercentage [
	"Answer a confidence interval of the mean at aPercentage."

	^ self new
		  level: aPercentage;
		  yourself
]

{ #category : 'initialization' }
MRConfidenceInterval >> initialize [

	super initialize.
	self level: 95
]

{ #category : 'accessing' }
MRConfidenceInterval >> level [

	^ level
]

{ #category : 'accessing' }
MRConfidenceInterval >> level: aPercentage [
	"Set the confidence level, in percent (95 by default): the interval spans the critical value of the normal law times the standard error."

	level := aPercentage.
	scale := MRRegressionPlot normalQuantile: 1 - (1 - (aPercentage / 100) / 2)
]
