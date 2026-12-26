"
I am the weights of the values of a `MRHistogramPlot`: how much each value counts in its bin. I am abstract, with two cases: `MRNoWeights`, each value counting for 1, and `MRGivenWeights`, the weights the user gave.

## Examples

```
MRNoWeights instanceDefault.
MRGivenWeights instanceTwoDatasets
```

## Design Rationale

- ""No weights"" is an object rather than nil: it behaves as weights of 1, so the histogram and its binning ask the weight of a value (`weightAt:`) without checking first whether there are weights. A forgotten nil check once broke every histogram without weights.
- Only one rule differs between the two cases: the bin strategies refuse weights. They ask `isWeighted`, the only question about which case I am.

## Usage

1. `MRHistogramPlot>>initialize` creates a `MRNoWeights`; `MRHistogramPlot>>weights:` replaces it with a `MRGivenWeights`.
2. `MRHistogramPlot>>compute` first checks that I fit its datasets (`checkMatch:`), then gives `concatenated` (the weights of all the datasets) to `MRHistogramBinning>>edgesFor:weights:range:`, and `ofDataset:` (the weights of one dataset) to `MRHistogramBinning class>>countsOf:weights:in:`, which sends `weightAt:` for each value. `MRStairsPlot` counts with a `MRNoWeights`.

- My instances are not changed once created; a histogram replaces them.
"
Class {
	#name : 'MRWeights',
	#superclass : 'Object',
	#category : 'Miroplo-Histogram',
	#package : 'Miroplo',
	#tag : 'Histogram'
}

{ #category : 'checking' }
MRWeights >> checkMatch: someDatasets [
	"Answer myself when I can weigh the values of someDatasets, one collection of values per dataset; raise an error otherwise."

	^ self subclassResponsibility
]

{ #category : 'accessing' }
MRWeights >> concatenated [
	"Answer the weights of all the datasets of a histogram, in the order of their values put one after the other."

	^ self subclassResponsibility
]

{ #category : 'testing' }
MRWeights >> isWeighted [
	"Answer whether the values have weights of their own, rather than each counting for 1."

	^ self subclassResponsibility
]

{ #category : 'accessing' }
MRWeights >> ofDataset: anIndex [
	"Answer the weights of the dataset at anIndex of a histogram."

	^ self subclassResponsibility
]

{ #category : 'accessing' }
MRWeights >> weightAt: anIndex [
	"Answer how much the value at anIndex counts in its bin."

	^ self subclassResponsibility
]
