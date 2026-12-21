"
I test `MRHistogramBinning` against the results of numpy: edges from a number of bins, a range, explicit edges and bin strategies, counts with half-open and closed bins, weights and densities.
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

	self assert: ((MRHistogramBinning bins: #auto) edgesFor: (1 to: 16)) size - 1 equals: 5
]

{ #category : 'tests - errors' }
MRHistogramBinningTest >> testDecreasingEdgesRaiseError [

	self should: [ (MRHistogramBinning bins: #( 3 2 1 )) edgesFor: #( 1 2 3 ) ] raise: Error
]

{ #category : 'tests - counts' }
MRHistogramBinningTest >> testDensityIntegratesToOne [

	self assert: (MRHistogramBinning density: #( 1 3 ) in: #( 0 2 4 )) equals: #( 0.125 0.375 )
]

{ #category : 'tests - edges' }
MRHistogramBinningTest >> testFreedmanDiaconisStrategy [

	self assert: ((MRHistogramBinning bins: #fd) edgesFor: (1 to: 16)) size - 1 equals: 3
]

{ #category : 'tests - edges' }
MRHistogramBinningTest >> testIntegerBinsAroundASingleValue [

	self assert: ((MRHistogramBinning bins: 2) edgesFor: #( 3 3 )) equals: #( 2.5 3 3.5 )
]

{ #category : 'tests - edges' }
MRHistogramBinningTest >> testIntegerBinsSpanTheData [

	self assert: ((MRHistogramBinning bins: 4) edgesFor: #( 1 2 3 4 5 )) equals: #( 1 2 3 4 5 )
]

{ #category : 'tests - edges' }
MRHistogramBinningTest >> testIntegerBinsSpanTheRange [

	self
		assert: ((MRHistogramBinning bins: 5)
			 range: #( 0 10 );
			 edgesFor: #( 3 4 ))
		equals: #( 0 2 4 6 8 10 )
]

{ #category : 'tests - counts' }
MRHistogramBinningTest >> testLastBinIsClosed [

	self assert: (MRHistogramBinning countsOf: #( 1 2 3 4 5 ) weights: nil in: #( 1 2 3 4 5 )) equals: #( 1 1 1 2 )
]

{ #category : 'tests - counts' }
MRHistogramBinningTest >> testOtherBinsAreHalfOpen [

	self assert: (MRHistogramBinning countsOf: #( 0 0.5 1 2.9 3 ) weights: nil in: #( 0 1 3 )) equals: #( 2 3 )
]

{ #category : 'tests - edges' }
MRHistogramBinningTest >> testRiceStrategy [

	self assert: ((MRHistogramBinning bins: #rice) edgesFor: (1 to: 16)) size - 1 equals: 6
]

{ #category : 'tests - edges' }
MRHistogramBinningTest >> testScottStrategy [

	self assert: ((MRHistogramBinning bins: #scott) edgesFor: (1 to: 16)) size - 1 equals: 3
]

{ #category : 'tests - edges' }
MRHistogramBinningTest >> testSequenceBinsAreTheEdges [

	self assert: ((MRHistogramBinning bins: #( 100 150 180 )) edgesFor: #( 1 2 )) equals: #( 100 150 180 )
]

{ #category : 'tests - edges' }
MRHistogramBinningTest >> testSqrtStrategy [

	self assert: ((MRHistogramBinning bins: #sqrt) edgesFor: (1 to: 16)) size - 1 equals: 4
]

{ #category : 'tests - edges' }
MRHistogramBinningTest >> testStrategyEdgesAreEquallySpaced [

	| edges |
	edges := (MRHistogramBinning bins: #sturges) edgesFor: (1 to: 16).
	self assert: edges first equals: 1.
	self assert: edges last equals: 16.
	self assert: edges second equals: 4
]

{ #category : 'tests - errors' }
MRHistogramBinningTest >> testStrategyWithWeightsRaisesError [

	self should: [ (MRHistogramBinning bins: #auto) edgesFor: #( 1 2 3 ) weights: #( 1 1 1 ) ] raise: Error
]

{ #category : 'tests - edges' }
MRHistogramBinningTest >> testSturgesStrategy [

	self assert: ((MRHistogramBinning bins: #sturges) edgesFor: (1 to: 16)) size - 1 equals: 5
]

{ #category : 'tests - errors' }
MRHistogramBinningTest >> testUnknownStrategyRaisesError [

	self should: [ (MRHistogramBinning bins: #unknown) edgesFor: #( 1 2 3 ) ] raise: Error
]

{ #category : 'tests - counts' }
MRHistogramBinningTest >> testValuesOutsideTheEdgesAreIgnored [

	self assert: (MRHistogramBinning countsOf: #( -1 1 11 ) weights: nil in: #( 0 5 10 )) equals: #( 1 0 )
]

{ #category : 'tests - counts' }
MRHistogramBinningTest >> testWeightsReplaceTheCount [

	self assert: (MRHistogramBinning countsOf: #( 1 2 ) weights: #( 0.5 2 ) in: #( 0 3 )) equals: #( 2.5 )
]
