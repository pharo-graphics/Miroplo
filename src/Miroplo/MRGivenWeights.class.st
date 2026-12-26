"
I hold the weights given to `MRHistogramPlot>>weights:`, one collection of numbers per dataset, as the histogram cuts them (`MRHistogramPlot>>datasetsOf:`, the same rule as for its values). `weightAt:` counts across my datasets put one after the other, so the weights of one dataset (`ofDataset:`) and of all of them (`concatenated`) are instances of mine with one dataset.

See `MRWeights` for who creates and uses me.

## Examples

```
MRGivenWeights instanceTwoDatasets
```

## Design Rationale

- I do not guess whether I am one dataset or several: the histogram, which knows the shape of its values, cuts the weights the same way. A single place decides the shape, and `checkMatch:` can then tell when the weights do not fit the values (another number of datasets, or of values in a dataset) instead of counting with the wrong weights.
"
Class {
	#name : 'MRGivenWeights',
	#superclass : 'MRWeights',
	#instVars : [
		'perDataset',
		'all'
	],
	#category : 'Miroplo-Histogram',
	#package : 'Miroplo',
	#tag : 'Histogram'
}

{ #category : 'instances' }
MRGivenWeights class >> instanceTwoDatasets [
	"Answer the weights of two datasets, of two values and one value."

	<sampleInstance>
	^ self perDataset: #( #( 2 0.5 ) #( 4 ) )
]

{ #category : 'instance creation' }
MRGivenWeights class >> perDataset: aCollectionOfCollections [
	"Answer the weights of the values of several datasets, one collection of numbers per dataset, in the order of the datasets."

	^ self new
		  setPerDataset: aCollectionOfCollections;
		  yourself
]

{ #category : 'checking' }
MRGivenWeights >> checkMatch: someDatasets [
	"Answer myself when I have one weight per value of each of someDatasets, raise an error otherwise."

	someDatasets size = perDataset size ifFalse: [
		^ self error: ('The values have {1} datasets, the weights {2}' format: {
			   someDatasets size.
			   perDataset size }) ].
	perDataset withIndexDo: [ :weights :index |
		(someDatasets at: index) size = weights size ifFalse: [
			^ self error: ('Dataset {1} has {2} values and {3} weights' format: {
				   index.
				   (someDatasets at: index) size.
				   weights size }) ] ]
]

{ #category : 'accessing' }
MRGivenWeights >> concatenated [

	^ self class perDataset: { all }
]

{ #category : 'testing' }
MRGivenWeights >> isWeighted [

	^ true
]

{ #category : 'accessing' }
MRGivenWeights >> ofDataset: anIndex [

	^ self class perDataset: { (perDataset at: anIndex) }
]

{ #category : 'initialization' }
MRGivenWeights >> setPerDataset: aCollectionOfCollections [

	perDataset := aCollectionOfCollections asArray collect: [ :each | each asArray ].
	all := perDataset flatCollect: [ :each | each ]
]

{ #category : 'accessing' }
MRGivenWeights >> weightAt: anIndex [
	"Answer the weight of the value at anIndex, counted across my datasets put one after the other."

	^ all at: anIndex
]
