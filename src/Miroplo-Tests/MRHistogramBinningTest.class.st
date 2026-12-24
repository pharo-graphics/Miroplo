"
I test `MRHistogramBinning` and its subclasses `MREqualBinning`, `MREdgeBinning` and `MRStrategyBinning` against the results of numpy: edges from a number of bins, a range, explicit edges and bin strategies, counts with half-open and closed bins, weights and densities. The errors of each subclass are raised when it is created.
"
Class {
	#name : 'MRHistogramBinningTest',
	#superclass : 'TestCase',
	#category : 'Miroplo-Tests',
	#package : 'Miroplo-Tests'
}

{ #category : 'tests - edges' }
MRHistogramBinningTest >> testAutoStrategyTakesTheSmallerWidth [
	"Freedman-Diaconis gives a width of 5.95, Sturges 3: auto takes Sturges."

	self assert: ((MRStrategyBinning strategy: #auto) edgesFor: (1 to: 16)) size - 1 equals: 5
]

{ #category : 'tests - errors' }
MRHistogramBinningTest >> testDecreasingEdgesRaiseError [

	self
		should: [ MREdgeBinning edges: #( 3 2 1 ) ]
		raise: Error
		withExceptionDo: [ :error | self assert: error messageText equals: 'Bin edges must increase monotonically' ]
]

{ #category : 'tests - counts' }
MRHistogramBinningTest >> testDensityIntegratesToOne [

	self assert: (MRHistogramBinning density: #( 1 3 ) in: #( 0 2 4 )) equals: #( 0.125 0.375 )
]

{ #category : 'tests - edges' }
MRHistogramBinningTest >> testEdgesIgnoreTheRange [

	self
		assert: ((MREdgeBinning edges: #( 100 150 180 )) edgesFor: #( 1 2 ) weights: (MRGivenWeights perDataset: { #( 1 1 ) }) range: #( 0 10 ))
		equals: #( 100 150 180 )
]

{ #category : 'tests - edges' }
MRHistogramBinningTest >> testEqualBinsAcceptWeights [

	self assert: ((MREqualBinning count: 2) edgesFor: #( 0 4 ) weights: (MRGivenWeights perDataset: { #( 1 3 ) }) range: nil) equals: #( 0 2 4 )
]

{ #category : 'tests - errors' }
MRHistogramBinningTest >> testFractionalBinCountRaisesError [

	self
		should: [ MREqualBinning count: 2.5 ]
		raise: Error
		withExceptionDo: [ :error | self assert: error messageText equals: 'A number of bins is a positive integer' ]
]

{ #category : 'tests - edges' }
MRHistogramBinningTest >> testFreedmanDiaconisStrategy [

	self assert: ((MRStrategyBinning strategy: #fd) edgesFor: (1 to: 16)) size - 1 equals: 3
]

{ #category : 'tests - edges' }
MRHistogramBinningTest >> testIntegerBinsAroundASingleValue [

	self assert: ((MREqualBinning count: 2) edgesFor: #( 3 3 )) equals: #( 2.5 3 3.5 )
]

{ #category : 'tests - edges' }
MRHistogramBinningTest >> testIntegerBinsSpanTheData [

	self assert: ((MREqualBinning count: 4) edgesFor: #( 1 2 3 4 5 )) equals: #( 1 2 3 4 5 )
]

{ #category : 'tests - edges' }
MRHistogramBinningTest >> testIntegerBinsSpanTheRange [

	self assert: ((MREqualBinning count: 5) edgesFor: #( 3 4 ) weights: MRNoWeights new range: #( 0 10 )) equals: #( 0 2 4 6 8 10 )
]

{ #category : 'tests - counts' }
MRHistogramBinningTest >> testLastBinIsClosed [

	self assert: (MRHistogramBinning countsOf: #( 1 2 3 4 5 ) weights: MRNoWeights new in: #( 1 2 3 4 5 )) equals: #( 1 1 1 2 )
]

{ #category : 'tests - errors' }
MRHistogramBinningTest >> testOneEdgeRaisesError [

	self
		should: [ MREdgeBinning edges: #( 1 ) ]
		raise: Error
		withExceptionDo: [ :error | self assert: error messageText equals: 'At least two bin edges are needed' ]
]

{ #category : 'tests - counts' }
MRHistogramBinningTest >> testOtherBinsAreHalfOpen [

	self assert: (MRHistogramBinning countsOf: #( 0 0.5 1 2.9 3 ) weights: MRNoWeights new in: #( 0 1 3 )) equals: #( 2 3 )
]

{ #category : 'tests - edges' }
MRHistogramBinningTest >> testRiceStrategy [

	self assert: ((MRStrategyBinning strategy: #rice) edgesFor: (1 to: 16)) size - 1 equals: 6
]

{ #category : 'tests - edges' }
MRHistogramBinningTest >> testScottStrategy [

	self assert: ((MRStrategyBinning strategy: #scott) edgesFor: (1 to: 16)) size - 1 equals: 3
]

{ #category : 'tests - edges' }
MRHistogramBinningTest >> testSequenceBinsAreTheEdges [

	self assert: ((MREdgeBinning edges: #( 100 150 180 )) edgesFor: #( 1 2 )) equals: #( 100 150 180 )
]

{ #category : 'tests - edges' }
MRHistogramBinningTest >> testSqrtStrategy [

	self assert: ((MRStrategyBinning strategy: #sqrt) edgesFor: (1 to: 16)) size - 1 equals: 4
]

{ #category : 'tests - edges' }
MRHistogramBinningTest >> testStrategiesAreTheNamesOfNumpy [

	self assertCollection: MRStrategyBinning strategies hasSameElements: #( #auto #fd #doane #scott #rice #sturges #sqrt )
]

{ #category : 'tests - edges' }
MRHistogramBinningTest >> testStrategyEdgesAreEquallySpaced [

	| edges |
	edges := (MRStrategyBinning strategy: #sturges) edgesFor: (1 to: 16).
	self assert: edges first equals: 1.
	self assert: edges last equals: 16.
	self assert: edges second equals: 4
]

{ #category : 'tests - errors' }
MRHistogramBinningTest >> testStrategyWithWeightsRaisesError [

	self
		should: [ (MRStrategyBinning strategy: #auto) edgesFor: #( 1 2 3 ) weights: (MRGivenWeights perDataset: { #( 1 1 1 ) }) range: nil ]
		raise: Error
		withExceptionDo: [ :error |
		self assert: error messageText equals: 'Automated estimation of the number of bins is not supported for weighted data' ]
]

{ #category : 'tests - edges' }
MRHistogramBinningTest >> testSturgesStrategy [

	self assert: ((MRStrategyBinning strategy: #sturges) edgesFor: (1 to: 16)) size - 1 equals: 5
]

{ #category : 'tests - errors' }
MRHistogramBinningTest >> testUnknownStrategyRaisesError [

	self
		should: [ MRStrategyBinning strategy: #unknown ]
		raise: Error
		withExceptionDo: [ :error | self assert: error messageText equals: 'Unknown bin strategy: #unknown' ]
]

{ #category : 'tests - counts' }
MRHistogramBinningTest >> testValuesOutsideTheEdgesAreIgnored [

	self assert: (MRHistogramBinning countsOf: #( -1 1 11 ) weights: MRNoWeights new in: #( 0 5 10 )) equals: #( 1 0 )
]

{ #category : 'tests - counts' }
MRHistogramBinningTest >> testWeightsReplaceTheCount [

	self assert: (MRHistogramBinning countsOf: #( 1 2 ) weights: (MRGivenWeights perDataset: { #( 0.5 2 ) }) in: #( 0 3 )) equals: #( 2.5 )
]

{ #category : 'tests - errors' }
MRHistogramBinningTest >> testZeroBinsRaisesError [

	self
		should: [ MREqualBinning count: 0 ]
		raise: Error
		withExceptionDo: [ :error | self assert: error messageText equals: 'A number of bins is a positive integer' ]
]
