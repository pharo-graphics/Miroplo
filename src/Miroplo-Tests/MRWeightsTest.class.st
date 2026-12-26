"
I test `MRNoWeights` and `MRGivenWeights`, the weights of a `MRHistogramPlot`: the weight of each value, the weights of one dataset among several, and all of them in one. How the histogram counts with them is tested in `MRHistogramTest` and `MRHistogramBinningTest`.
"
Class {
	#name : 'MRWeightsTest',
	#superclass : 'TestCase',
	#category : 'Miroplo-Tests',
	#package : 'Miroplo-Tests'
}

{ #category : 'tests' }
MRWeightsTest >> testConcatenatedWeightsAreThoseOfAllTheDatasets [

	| weights |
	weights := (MRGivenWeights perDataset: #( #( 1 2 ) #( 3 ) )) concatenated.
	self assert: ((1 to: 3) collect: [ :each | weights weightAt: each ]) equals: #( 1 2 3 )
]

{ #category : 'tests - errors' }
MRWeightsTest >> testDatasetWithMoreValuesThanWeightsRaisesError [

	self
		should: [ (MRGivenWeights perDataset: #( #( 1 2 ) #( 3 ) )) checkMatch: #( #( 10 20 ) #( 30 40 ) ) ]
		raise: Error
		withExceptionDo: [ :error | self assert: error messageText equals: 'Dataset 2 has 2 values and 1 weights' ]
]

{ #category : 'tests' }
MRWeightsTest >> testGivenWeightsAreWeighted [

	self assert: (MRGivenWeights perDataset: #( #( 2 0.5 ) )) isWeighted
]

{ #category : 'tests' }
MRWeightsTest >> testNoWeightsAreNotWeighted [

	self deny: MRNoWeights new isWeighted
]

{ #category : 'tests' }
MRWeightsTest >> testNoWeightsConcatenatedAreNoWeights [

	self deny: MRNoWeights new concatenated isWeighted
]

{ #category : 'tests' }
MRWeightsTest >> testNoWeightsMatchAnyDatasets [

	| weights |
	weights := MRNoWeights new.
	self assert: (weights checkMatch: #( #( 10 20 ) #( 30 ) )) identicalTo: weights
]

{ #category : 'tests' }
MRWeightsTest >> testNoWeightsOfADatasetAreNoWeights [

	self deny: (MRNoWeights new ofDataset: 3) isWeighted
]

{ #category : 'tests' }
MRWeightsTest >> testNoWeightsWeighOne [

	self assert: (MRNoWeights new weightAt: 7) equals: 1
]

{ #category : 'tests' }
MRWeightsTest >> testWeightAtCountsAcrossTheDatasets [

	self assert: ((MRGivenWeights perDataset: #( #( 1 2 ) #( 3 ) )) weightAt: 3) equals: 3
]

{ #category : 'tests' }
MRWeightsTest >> testWeightsMatchingTheDatasetsAreAccepted [

	| weights |
	weights := MRGivenWeights perDataset: #( #( 1 2 ) #( 3 ) ).
	self assert: (weights checkMatch: #( #( 10 20 ) #( 30 ) )) identicalTo: weights
]

{ #category : 'tests - errors' }
MRWeightsTest >> testWeightsOfAnotherNumberOfDatasetsRaiseError [

	self
		should: [ (MRGivenWeights perDataset: #( #( 1 2 ) )) checkMatch: #( #( 10 20 ) #( 30 ) ) ]
		raise: Error
		withExceptionDo: [ :error | self assert: error messageText equals: 'The values have 2 datasets, the weights 1' ]
]

{ #category : 'tests' }
MRWeightsTest >> testWeightsOfOneDataset [

	self assert: ((MRGivenWeights perDataset: #( #( 2 0.5 ) )) weightAt: 2) equals: 0.5
]

{ #category : 'tests' }
MRWeightsTest >> testWeightsOfOneDatasetAmongSeveral [

	self assert: (((MRGivenWeights perDataset: #( #( 1 2 ) #( 3 ) )) ofDataset: 2) weightAt: 1) equals: 3
]
