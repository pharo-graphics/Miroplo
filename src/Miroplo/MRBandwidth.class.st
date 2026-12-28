"
I say how wide the kernel of a `MRKernelDensity` is: my subclasses answer the factor multiplying the sample standard deviation of the values, from their count. `MRScottBandwidth` is Scott's rule n^(-1/5), `MRSilvermanBandwidth` is Silverman's rule (3n/4)^(-1/5), and `MRFactorBandwidth` is a given factor.

## Usage

`MRDensityPlot` chooses one of us with `bandwidthByScott`, `bandwidthBySilverman` or `bandwidthFactor:`, and gives it to `MRKernelDensity class>>of:bandwidth:`, which sends `factorForCount:`.

## Design Rationale

- One object per rule, instead of a Symbol or a number tested in the estimate.
"
Class {
	#name : 'MRBandwidth',
	#superclass : 'Object',
	#category : 'Miroplo-Density',
	#package : 'Miroplo',
	#tag : 'Density'
}

{ #category : 'computing' }
MRBandwidth >> factorForCount: anInteger [
	"Answer the factor of the sample standard deviation giving the kernel width for anInteger values."

	^ self subclassResponsibility
]

{ #category : 'computing' }
MRBandwidth >> factorForCount: anInteger dimension: aDimension [
	"Answer the factor of the covariance giving the kernel width for anInteger points of aDimension coordinates: factorForCount: is the one of one coordinate."

	^ self subclassResponsibility
]
