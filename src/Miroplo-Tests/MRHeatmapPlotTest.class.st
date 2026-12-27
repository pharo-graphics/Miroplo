"
I test `MRHeatmapPlot` and its cells: their places, colors and labels, the ticks of the rows and columns, and the interaction.
"
Class {
	#name : 'MRHeatmapPlotTest',
	#superclass : 'TestCase',
	#category : 'Miroplo-Tests',
	#package : 'Miroplo-Tests'
}

{ #category : 'tests' }
MRHeatmapPlotTest >> cellOf: aHeatmap row: aRow column: aColumn [

	^ aHeatmap patches detect: [ :each | each row = aRow and: [ each column = aColumn ] ]
]

{ #category : 'tests' }
MRHeatmapPlotTest >> is: aColor within: anInteger of: anotherColor [
	"Answer whether the levels of both colors, between 0 and 255, differ by anInteger at most."

	^ (#( #red #green #blue ) collect: [ :each | ((aColor perform: each) - (anotherColor perform: each)) abs * 255 ]) max
	  < (anInteger + 0.5)
]

{ #category : 'tests' }
MRHeatmapPlotTest >> labelsOn: anAxis of: aHeatmap [

	^ (aHeatmap chart ticks select: [ :each | each axis = anAxis ]) collect: [ :each | each label text asString ] as: Array
]

{ #category : 'tests' }
MRHeatmapPlotTest >> newChart [

	^ MRChart new
		  extent: 400 @ 300;
		  yourself
]

{ #category : 'tests' }
MRHeatmapPlotTest >> newHeatmap [
	"Answer a heatmap of two rows and three columns."

	^ self newChart addPlotter: (MRHeatmapPlot matrix: #( #( 1 2 3 ) #( 4 5 6 ) ))
]

{ #category : 'tests' }
MRHeatmapPlotTest >> testAlphaMakesTheCellsTransparent [

	| heatmap |
	heatmap := self newHeatmap.
	heatmap alpha: 0.5.
	self assert: (heatmap patches first background paint color alpha closeTo: 0.5 precision: 0.01)
]

{ #category : 'tests' }
MRHeatmapPlotTest >> testAmountFormatterGivesTheLabels [

	| heatmap |
	heatmap := self newHeatmap.
	heatmap
		showAmounts;
		amountFormatter: [ :amount | '#' , amount printString ].
	self assert: (self cellOf: heatmap row: 1 column: 1) label text asString equals: '#1'
]

{ #category : 'tests' }
MRHeatmapPlotTest >> testAmountsHaveTheDecimalsTheyNeedUpToTwo [

	| heatmap |
	heatmap := self newChart addPlotter: (MRHeatmapPlot matrix: #( #( 0.5 2 ) )).
	heatmap showAmounts.
	self assert: (heatmap patches collect: [ :each | each label text asString ] as: Array) equals: #( '0.5' '2.0' ).
	heatmap := self newChart addPlotter: (MRHeatmapPlot matrix: #( #( 0.12345 2 ) )).
	heatmap showAmounts.
	self assert: (heatmap patches collect: [ :each | each label text asString ] as: Array) equals: #( '0.12' '2.00' )
]

{ #category : 'tests' }
MRHeatmapPlotTest >> testCellIsCenteredOnItsColumnAndRow [

	self assert: (self cellOf: self newHeatmap row: 1 column: 2) dataBounds equals: (3 / 2 @ (1 / 2) corner: 5 / 2 @ (3 / 2))
]

{ #category : 'tests' }
MRHeatmapPlotTest >> testCellIsPaintedAtItsColumnAndRow [

	| heatmap chart form colors at |
	colors := MRQualitativePalette set1.
	heatmap := self newHeatmap.
	heatmap colorMap: [ :fraction |
		colors colorAt: (fraction = 1
			 ifTrue: [ 1 ]
			 ifFalse: [ 2 ]) ].
	chart := heatmap chart.
	form := chart asForm.
	at := [ :point | form colorAt: (chart plotBounds origin + (chart dataTransform pointFor: point)) rounded ].
	self assert: (self is: (at value: 3 @ 2) within: 3 of: (colors colorAt: 1)).
	self assert: (self is: (at value: 3 @ 1) within: 3 of: (colors colorAt: 2)).
	self assert: (self is: (at value: 1 @ 2) within: 3 of: (colors colorAt: 2))
]

{ #category : 'tests' }
MRHeatmapPlotTest >> testCenterPutsItInTheMiddleOfTheColorMap [

	| heatmap |
	heatmap := self newChart addPlotter: (MRHeatmapPlot matrix: #( #( -1 0 4 ) )).
	heatmap
		colorMap: [ :fraction | Color gray: fraction ];
		center: 0.
	self assert: (self cellOf: heatmap row: 1 column: 2) background paint color equals: (Color gray: 0.5)
]

{ #category : 'tests' }
MRHeatmapPlotTest >> testColorMapReplacesViridis [

	| heatmap |
	heatmap := self newHeatmap.
	heatmap colorMap: MRInterpolatedPalette inferno.
	self assert: (self cellOf: heatmap row: 2 column: 3) background paint color equals: (MRInterpolatedPalette inferno colorAt: 1)
]

{ #category : 'tests' }
MRHeatmapPlotTest >> testColorsGoFromTheSmallestToTheLargestNumber [

	| heatmap |
	heatmap := self newHeatmap.
	self assert: (self cellOf: heatmap row: 1 column: 1) background paint color equals: (MRInterpolatedPalette viridis colorAt: 0).
	self assert: (self cellOf: heatmap row: 2 column: 3) background paint color equals: (MRInterpolatedPalette viridis colorAt: 1)
]

{ #category : 'tests' }
MRHeatmapPlotTest >> testColumnAndRowNamesAreTheTicks [

	| heatmap |
	heatmap := self newHeatmap.
	heatmap
		columnNames: #( 'a' 'b' 'c' );
		rowNames: #( 'u' 'v' ).
	self assert: (self labelsOn: #x of: heatmap) equals: #( 'a' 'b' 'c' ).
	self assert: (self labelsOn: #y of: heatmap) equals: #( 'u' 'v' )
]

{ #category : 'tests' }
MRHeatmapPlotTest >> testColumnNameAt [

	| heatmap |
	heatmap := self newHeatmap.
	self assert: (heatmap columnNameAt: 3) equals: '3'.
	heatmap columnNames: #( 'a' 'b' 'c' ).
	self assert: (heatmap columnNameAt: 3) equals: 'c'
]

{ #category : 'tests' }
MRHeatmapPlotTest >> testEdgeColorAndLineWidth [

	| heatmap border |
	heatmap := self newHeatmap.
	heatmap
		edgeColor: Color red;
		lineWidth: 3.
	border := heatmap patches first border.
	self assert: border paint color equals: Color red.
	self assert: border width equals: 3 * MRPlotter pixelsPerPoint
]

{ #category : 'tests' }
MRHeatmapPlotTest >> testEdgesHaveTheColorOfTheCell [

	self assert: self newHeatmap patches first border paint color equals: (MRInterpolatedPalette viridis colorAt: 0)
]

{ #category : 'tests - errors' }
MRHeatmapPlotTest >> testEmptyMatrixRaisesError [

	self
		should: [ MRHeatmapPlot matrix: #(  ) ]
		raise: Error
		whoseDescriptionIncludes: 'at least one'
		description: 'there is no cell'
]

{ #category : 'tests - errors' }
MRHeatmapPlotTest >> testEmptyRowsRaiseError [

	self
		should: [ MRHeatmapPlot matrix: #( #(  ) #(  ) ) ]
		raise: Error
		whoseDescriptionIncludes: 'at least one'
		description: 'there is no cell'
]

{ #category : 'tests' }
MRHeatmapPlotTest >> testFirstRowIsAtTheTop [

	| chart |
	chart := self newHeatmap chart.
	self assert: chart yLimits equals: {
		(5 / 2).
		(1 / 2) }.
	self assert: (chart dataTransform pointFor: 1 @ 1) y < (chart dataTransform pointFor: 1 @ 2) y
]

{ #category : 'tests' }
MRHeatmapPlotTest >> testHideAmountsAfterShowAmountsWritesNoNumber [

	| heatmap |
	heatmap := self newHeatmap.
	heatmap
		showAmounts;
		hideAmounts.
	heatmap patches do: [ :each | self assert: each label isNil ]
]

{ #category : 'tests - instances' }
MRHeatmapPlotTest >> testInstanceAnnotatedHarvestWritesItsNumbers [

	self assert: MRHeatmapPlot instanceAnnotatedHarvest patches first label text asString equals: '0.8'
]

{ #category : 'tests - instances' }
MRHeatmapPlotTest >> testInstanceHarvestHasOneCellPerVegetableAndFarmer [

	self assert: MRHeatmapPlot instanceHarvest patches size equals: 49
]

{ #category : 'tests - instances' }
MRHeatmapPlotTest >> testInstanceMissingNumbersHasNoCellForThem [

	self assert: MRHeatmapPlot instanceMissingNumbers patches size equals: 6
]

{ #category : 'tests' }
MRHeatmapPlotTest >> testLabelContrastsWithItsCell [

	| heatmap colorOf |
	colorOf := [ :cell | (cell label text attributesAt: 1) detect: [ :each | each isKindOf: BlTextForegroundAttribute ] ].
	heatmap := self newHeatmap.
	heatmap
		colorMap: [ :fraction | Color gray: fraction ];
		showAmounts.
	self assert: (colorOf value: (self cellOf: heatmap row: 1 column: 1)) paint equals: Color white.
	self assert: (colorOf value: (self cellOf: heatmap row: 2 column: 3)) paint equals: Color black
]

{ #category : 'tests' }
MRHeatmapPlotTest >> testLabelHasTheHighestContrastWithItsCell [
	"Black stands out more than white on a light blue, whose luminance is under one half."

	| heatmap attribute |
	heatmap := self newHeatmap.
	heatmap
		colorMap: [ :fraction | (MRSequentialPalette blues: 9) colorAt: 5 ];
		showAmounts.
	attribute := (heatmap patches first label text attributesAt: 1) detect: [ :each | each isKindOf: BlTextForegroundAttribute ].
	self assert: attribute paint equals: Color black
]

{ #category : 'tests' }
MRHeatmapPlotTest >> testLabelIsCenteredInItsCell [

	| heatmap cell |
	heatmap := self newHeatmap.
	heatmap showAmounts.
	heatmap chart asForm.
	cell := heatmap patches first.
	self assert: (cell label bounds inParent center closeTo: cell measuredExtent / 2 precision: 1)
]

{ #category : 'tests' }
MRHeatmapPlotTest >> testLabelLargerThanItsCellIsHidden [

	| heatmap |
	heatmap := self newChart addPlotter: (MRHeatmapPlot matrix: { (1 to: 100) }).
	heatmap showAmounts.
	heatmap chart asForm.
	self deny: heatmap patches first label isVisible
]

{ #category : 'tests' }
MRHeatmapPlotTest >> testLabelSmallerThanItsCellIsShown [

	| heatmap |
	heatmap := self newHeatmap.
	heatmap showAmounts.
	heatmap chart asForm.
	self assert: heatmap patches first label isVisible
]

{ #category : 'tests' }
MRHeatmapPlotTest >> testLimitsAreTheSidesOfTheCells [

	self assert: self newHeatmap chart xLimits equals: {
		(1 / 2).
		(7 / 2) }
]

{ #category : 'tests' }
MRHeatmapPlotTest >> testLinearScaleAfterLogScaleMapsLinearly [

	| heatmap |
	heatmap := self newChart addPlotter: (MRHeatmapPlot matrix: #( #( 0 5 10 ) )).
	heatmap
		colorMap: [ :fraction | Color gray: fraction ];
		logScale;
		linearScale.
	self deny: heatmap isLogarithmic.
	self assert: (self cellOf: heatmap row: 1 column: 2) background paint color equals: (Color gray: 0.5)
]

{ #category : 'tests' }
MRHeatmapPlotTest >> testLogScaleColorsTheOrdersOfMagnitude [

	| heatmap |
	heatmap := self newChart addPlotter: (MRHeatmapPlot matrix: #( #( 1 10 100 ) )).
	heatmap
		colorMap: [ :fraction | Color gray: fraction ];
		logScale.
	self assert: (self cellOf: heatmap row: 1 column: 2) background paint color equals: (Color gray: 0.5)
]

{ #category : 'tests' }
MRHeatmapPlotTest >> testManyColumnsHaveTicksApart [

	| heatmap |
	heatmap := self newChart addPlotter: (MRHeatmapPlot matrix: { (1 to: 60) }).
	self assert: (self labelsOn: #x of: heatmap) equals: #( '10' '20' '30' '40' '50' '60' )
]

{ #category : 'tests' }
MRHeatmapPlotTest >> testMissingNumberHasNoCell [

	self assert: (self newChart addPlotter: (MRHeatmapPlot matrix: #( #( 1 nil ) #( 3 4 ) ))) patches size equals: 3
]

{ #category : 'tests - defaults' }
MRHeatmapPlotTest >> testNoEdgesDrawsEachCellInItsColor [

	| plot |
	plot := MRHeatmapPlot instanceHarvest.
	plot
		edgeColor: Color black;
		noEdges.
	self assert: plot edgeColor isNil
]

{ #category : 'tests' }
MRHeatmapPlotTest >> testNoLabelsInTheCellsByDefault [

	self assert: (self newHeatmap patches allSatisfy: [ :each | each label isNil ])
]

{ #category : 'tests' }
MRHeatmapPlotTest >> testNoSeamBetweenCellsOfTheSameColor [

	| chart color form area heatmap |
	color := MRQualitativePalette set1 colorAt: 2.
	chart := self newChart.
	heatmap := chart addPlotter: (MRHeatmapPlot matrix: ((1 to: 9) collect: [ :row | 1 to: 13 ])).
	heatmap colorMap: [ :fraction | color ].
	form := chart asForm.
	area := (chart plotBounds insetBy: 3) rounded.
	self assert: ((area left to: area right) allSatisfy: [ :eachX |
		 (area top to: area bottom) allSatisfy: [ :eachY | self is: (form colorAt: eachX @ eachY) within: 3 of: color ] ])
]

{ #category : 'tests - defaults' }
MRHeatmapPlotTest >> testNumberedColumnsForgetsTheNames [

	| plot |
	plot := MRHeatmapPlot instanceHarvest.
	plot
		columnNames: ((1 to: plot columnCount) collect: [ :each | each printString ]);
		numberedColumns.
	self assert: plot columnNames equals: MRHeatmapPlot instanceHarvest numberedColumns columnNames
]

{ #category : 'tests' }
MRHeatmapPlotTest >> testOneCellPerNumber [

	| heatmap |
	heatmap := self newHeatmap.
	self assert: heatmap patches size equals: 6.
	self assert: (self cellOf: heatmap row: 2 column: 3) amount equals: 6
]

{ #category : 'tests' }
MRHeatmapPlotTest >> testRowNameAt [

	| heatmap |
	heatmap := self newHeatmap.
	self assert: (heatmap rowNameAt: 2) equals: '2'.
	heatmap rowNames: #( 'u' 'v' ).
	self assert: (heatmap rowNameAt: 2) equals: 'v'
]

{ #category : 'tests - errors' }
MRHeatmapPlotTest >> testRowsOfDifferentSizesRaiseError [

	self
		should: [ MRHeatmapPlot matrix: #( #( 1 2 ) #( 3 ) ) ]
		raise: Error
		whoseDescriptionIncludes: 'same size'
		description: 'the rows have not the same size'
]

{ #category : 'tests' }
MRHeatmapPlotTest >> testShowAmountsLabelsTheCells [

	| heatmap |
	heatmap := self newHeatmap.
	heatmap showAmounts.
	self assert: (heatmap patches collect: [ :each | each label text asString ] as: Array) equals: #( '1' '2' '3' '4' '5' '6' )
]

{ #category : 'tests' }
MRHeatmapPlotTest >> testSquareCellsGiveTheChartTheRatioOfTheMatrix [

	| heatmap |
	heatmap := self newChart addPlotter: (MRHeatmapPlot matrix: #( #( 1 2 3 ) #( 4 5 6 ) )).
	self assert: heatmap aspectRatio isNil.
	heatmap squareCells.
	self assert: heatmap aspectRatio equals: 3 / 2.
	heatmap chart asForm.
	self assert: (heatmap chart plotBounds width / heatmap chart plotBounds height closeTo: 3 / 2 precision: 0.01)
]

{ #category : 'tests' }
MRHeatmapPlotTest >> testTakesNoColorOfThePalette [

	| chart |
	chart := self newHeatmap chart.
	self assert: (chart nextColors: 1) first equals: (MRPalette default colorAt: 1)
]

{ #category : 'tests' }
MRHeatmapPlotTest >> testTicksAreTheIndexesWithoutNames [

	| heatmap |
	heatmap := self newHeatmap.
	self assert: (self labelsOn: #x of: heatmap) equals: #( '1' '2' '3' ).
	self assert: (self labelsOn: #y of: heatmap) equals: #( '1' '2' )
]

{ #category : 'tests' }
MRHeatmapPlotTest >> testVMinAndVMaxReplaceTheEnds [

	| heatmap |
	heatmap := self newHeatmap.
	heatmap
		colorMap: [ :fraction | Color gray: fraction ];
		vMin: 0;
		vMax: 10.
	self assert: (self cellOf: heatmap row: 2 column: 2) background paint color equals: (Color gray: 0.5)
]

{ #category : 'tests' }
MRHeatmapPlotTest >> testWhenPatchDoReceivesTheClickedCell [

	| heatmap chart clicked |
	clicked := nil.
	heatmap := self newHeatmap.
	heatmap
		showAmounts;
		whenPatch: BlClickEvent do: [ :event :cell | clicked := cell ].
	chart := heatmap chart.
	chart inNewHeadlessSpaceDo: [ :space |
		space settle.
		chart eventSimulator clickAt: chart plotBounds origin + (chart dataTransform pointFor: 2 @ 1) ].
	self assert: clicked row equals: 1.
	self assert: clicked column equals: 2
]

{ #category : 'tests - errors' }
MRHeatmapPlotTest >> testWrongNumberOfColumnNamesRaisesError [

	| heatmap |
	heatmap := MRHeatmapPlot matrix: #( #( 1 2 ) ).
	self
		should: [ heatmap columnNames: #( 'a' ) ]
		raise: Error
		whoseDescriptionIncludes: 'One name per column'
		description: 'there are two columns'
]

{ #category : 'tests - errors' }
MRHeatmapPlotTest >> testWrongNumberOfRowNamesRaisesError [

	| heatmap |
	heatmap := MRHeatmapPlot matrix: #( #( 1 2 ) ).
	self
		should: [ heatmap rowNames: #( 'a' 'b' ) ]
		raise: Error
		whoseDescriptionIncludes: 'One name per row'
		description: 'there is one row'
]
