"
I test `MRFacetGrid` and the common limits of its charts (`MRCommonLimits`), on six data rows split by two labels.
"
Class {
	#name : 'MRFacetGridTest',
	#superclass : 'TestCase',
	#category : 'Miroplo-Tests',
	#package : 'Miroplo-Tests'
}

{ #category : 'tests' }
MRFacetGridTest >> grid [

	^ MRFacetGrid
		  columns: #( a a a b b b )
		  plot: [ :indexes | MRScatterPlot xValues: (self xs atAll: indexes) yValues: (self xs atAll: indexes) ]
]

{ #category : 'tests' }
MRFacetGridTest >> testColumnNameTitlesTheFacets [

	| grid |
	grid := self grid
		        columnName: 'group';
		        yourself.
	self assert: (grid chartAt: 2) title equals: 'group = b'
]

{ #category : 'tests' }
MRFacetGridTest >> testIndependentAxes [

	| grid |
	grid := self grid
		        independentAxes;
		        yourself.
	self assert: (grid chartAt: 1) xLimits last < 10
]

{ #category : 'tests' }
MRFacetGridTest >> testOneChartPerLabel [

	| grid |
	grid := self grid.
	self assert: grid charts size equals: 2.
	self assert: (grid indexesOfFacetAt: 2) equals: #( 4 5 6 ).
	self assert: (grid chartAt: 1) title equals: 'a'
]

{ #category : 'tests' }
MRFacetGridTest >> testRowsAndColumns [

	| grid |
	grid := MRFacetGrid
		        rows: #( x y x y x y )
		        columns: #( a a a b b b )
		        plot: [ :indexes | MRScatterPlot xValues: (self xs atAll: indexes) yValues: (self xs atAll: indexes) ].
	self assert: grid charts size equals: 4.
	self assert: (grid indexesOfFacetAt: 3) equals: #( 2 ).
	self assert: (grid titleOfFacetAt: 3) equals: 'y | a'
]

{ #category : 'tests' }
MRFacetGridTest >> testSharedAxesCoverAllTheData [

	| grid |
	grid := self grid.
	self assert: (grid chartAt: 1) xLimits equals: (grid chartAt: 2) xLimits.
	self assert: (grid chartAt: 1) xLimits last >= 30
]

{ #category : 'tests' }
MRFacetGridTest >> testTheStudioEditsTheOwnSettingsOnly [

	self deny: MRFacetGrid editsMainPlot
]

{ #category : 'tests' }
MRFacetGridTest >> testWrapLaysTheFacetsOutOnLines [

	| grid |
	grid := MRFacetGrid
		        columns: #( a b c )
		        plot: [ :indexes | MRScatterPlot xValues: (self xs atAll: indexes) yValues: (self xs atAll: indexes) ].
	grid wrap: 2.
	self assert: grid columnCount equals: 2.
	self assert: grid rowCount equals: 2.
	self assert: (grid showsXTicksAt: 2).
	self deny: (grid showsXTicksAt: 1)
]

{ #category : 'tests' }
MRFacetGridTest >> xs [

	^ #( 1 2 3 10 20 30 )
]
