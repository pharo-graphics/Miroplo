"
I say how wide the kernel of a `MRKernelDensity` is: my subclasses answer the factor multiplying the sample standard deviation of the values, from their count. `MRScottBandwidth` is Scott's rule n^(-1/5), `MRSilvermanBandwidth` is Silverman's rule (3n/4)^(-1/5), and `MRFactorBandwidth` is a given factor.

## Usage

`MRDensityPlot` chooses one of us with `bandwidthByScott`, `bandwidthBySilverman` or `bandwidthFactor:`, and gives it to `MRKernelDensity class>>of:bandwidth:`, which sends `factorForCount:`.

## Design Rationale

- One object per rule, instead of a Symbol or a number tested in the estimate. `MRBandwidth class>>from:` still turns #scott, #silverman or a number into one of us, for the plotters not migrated yet (`MRViolinPlot`).
"
Class {
	#name : 'MRBandwidth',
	#superclass : 'Object',
	#category : 'Miroplo-Density',
	#package : 'Miroplo',
	#tag : 'Density'
}

{ #category : 'instance creation' }
MRBandwidth class >> from: aBandwidthSymbolOrNumber [
	"Answer the bandwidth aBandwidthSymbolOrNumber stands for: itself when it is one, the rule #scott or #silverman, or a factor."

	(aBandwidthSymbolOrNumber isKindOf: MRBandwidth) ifTrue: [ ^ aBandwidthSymbolOrNumber ].
	aBandwidthSymbolOrNumber isNumber ifTrue: [ ^ MRFactorBandwidth new factor: aBandwidthSymbolOrNumber ].
	aBandwidthSymbolOrNumber = #scott ifTrue: [ ^ MRScottBandwidth new ].
	aBandwidthSymbolOrNumber = #silverman ifTrue: [ ^ MRSilvermanBandwidth new ].
	^ self error: 'Unknown bandwidth: ' , aBandwidthSymbolOrNumber printString
]

{ #category : 'computing' }
MRBandwidth >> factorForCount: anInteger [
	"Answer the factor of the sample standard deviation giving the kernel width for anInteger values."

	^ self subclassResponsibility
]
