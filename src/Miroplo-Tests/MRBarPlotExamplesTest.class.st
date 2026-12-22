"
I test the charts of `MRBarPlotExamples`. I check the bars drawn and not the messages creating them, so that I stay valid when the API of `MRBarPlot` changes.
"
Class {
	#name : 'MRBarPlotExamplesTest',
	#superclass : 'TestCase',
	#category : 'Miroplo-Tests',
	#package : 'Miroplo-Tests'
}

{ #category : 'private' }
MRBarPlotExamplesTest >> barsOf: aFigure [
	"Answer the data bounds of the bars of each series of the chart of aFigure, in the order of the series."

	| bars |
	bars := (aFigure chartAtRow: 1 column: 1) plotters flatCollect: [ :each | each patches ].
	^ (bars collect: [ :each | each dataset ] as: Set) asSortedCollection
	collect: [ :dataset | bars select: [ :each | each dataset = dataset ] thenCollect: [ :each | each dataBounds ] ]
	as: Array
]

{ #category : 'private' }
MRBarPlotExamplesTest >> speciesTicksOf: aFigure on: anAxis [
	"Answer the location of the tick labeled with each penguin species on anAxis."

	^ self ticksLabeled: #( 'Adelie' 'Chinstrap' 'Gentoo' ) of: aFigure on: anAxis
]

{ #category : 'tests' }
MRBarPlotExamplesTest >> testExamplePenguinsByIslandAndSexCentersTheIslandsUnderTheirBars [

	| figure series |
	figure := MRBarPlotExamples examplePenguinsByIslandAndSex.
	series := self barsOf: figure.
	(self ticksLabeled: #( 'Torgersen' 'Biscoe' 'Dream' ) of: figure on: #x) doWithIndex: [ :location :index |
		self assert: (location closeTo: ((series first at: index) left + (series last at: index) right) / 2) ]
]

{ #category : 'tests' }
MRBarPlotExamplesTest >> testExamplePenguinsByIslandAndSexPutsTheBarsOfAnIslandSideBySide [

	| series |
	series := self barsOf: MRBarPlotExamples examplePenguinsByIslandAndSex.
	self assert: (series collect: [ :each | each size ] as: Array) equals: #( 3 3 ).
	series first with: series second do: [ :male :female | self assert: (male right closeTo: female left) ]
]

{ #category : 'tests' }
MRBarPlotExamplesTest >> testExamplePenguinsGroupedCentersTheSpeciesUnderTheirBars [

	| figure series |
	figure := MRBarPlotExamples examplePenguinsGrouped.
	series := self barsOf: figure.
	(self speciesTicksOf: figure on: #x) doWithIndex: [ :location :index |
		self assert: (location closeTo: ((series first at: index) left + (series last at: index) right) / 2) ]
]

{ #category : 'tests' }
MRBarPlotExamplesTest >> testExamplePenguinsGroupedPutsTheBarsOfASpeciesSideBySide [

	| series |
	series := self barsOf: MRBarPlotExamples examplePenguinsGrouped.
	self assert: (series collect: [ :each | each size ] as: Array) equals: #( 3 3 3 ).
	series overlappingPairsDo: [ :left :right |
		left with: right do: [ :leftBar :rightBar | self assert: (leftBar right closeTo: rightBar left) ] ]
]

{ #category : 'tests' }
MRBarPlotExamplesTest >> testExamplePenguinsHorizontalIsTheGroupedOneWithTheAxesSwapped [

	| grouped horizontal |
	grouped := MRBarPlotExamples examplePenguinsGrouped.
	horizontal := MRBarPlotExamples examplePenguinsHorizontal.
	(self barsOf: grouped) with: (self barsOf: horizontal) do: [ :verticalBars :horizontalBars |
		self
			assert: (horizontalBars collect: [ :each | each origin transposed corner: each corner transposed ] as: Array)
			equals: verticalBars asArray ].
	self assert: (self speciesTicksOf: horizontal on: #y) equals: (self speciesTicksOf: grouped on: #x)
]

{ #category : 'tests' }
MRBarPlotExamplesTest >> testExamplePenguinsStackedPutsEachBarOnTheOneBelow [

	| series |
	series := self barsOf: MRBarPlotExamples examplePenguinsStacked.
	self assert: (series first collect: [ :each | each bottom ] as: Array) equals: #( 70 31 58 ).
	self assert: (series second collect: [ :each | each top ] as: Array) equals: #( 70 31 58 ).
	self assert: (series second collect: [ :each | each bottom ] as: Array) equals: #( 152 68 124 )
]

{ #category : 'private' }
MRBarPlotExamplesTest >> ticksLabeled: aCollectionOfNames of: aFigure on: anAxis [
	"Answer the location of the tick labeled with each name of aCollectionOfNames on anAxis."

	| ticks |
	ticks := (aFigure chartAtRow: 1 column: 1) ticks select: [ :each | each axis = anAxis ].
	^ aCollectionOfNames collect: [ :name | (ticks detect: [ :each | each label text asString = name ]) location ]
]
