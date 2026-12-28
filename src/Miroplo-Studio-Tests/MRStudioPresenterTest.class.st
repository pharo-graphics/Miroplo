"
I test `MRStudioPresenter` without opening it, through its presenters (lists, editor inputs, buttons). The copy test saves and restores the clipboard.
"
Class {
	#name : 'MRStudioPresenterTest',
	#superclass : 'TestCase',
	#instVars : [
		'studio'
	],
	#category : 'Miroplo-Studio-Tests',
	#package : 'Miroplo-Studio-Tests'
}

{ #category : 'helpers' }
MRStudioPresenterTest >> applyData: aString [

	studio myDataButton click.
	studio dataCode text: aString.
	studio applyButton click
]

{ #category : 'helpers' }
MRStudioPresenterTest >> editorOf: aSymbol at: aTarget [

	^ studio editors detect: [ :each | each parameter name = aSymbol and: [ each target = aTarget ] ]
]

{ #category : 'helpers' }
MRStudioPresenterTest >> fruitTableSource [

	^ '#( #( ''Fruit'' ''Supply'' ''Demand'' ) #( ''apple'' 40 30 ) #( ''cherry'' 30 35 ) )'
]

{ #category : 'running' }
MRStudioPresenterTest >> setUp [

	super setUp.
	studio := MRStudioPresenter new
]

{ #category : 'tests' }
MRStudioPresenterTest >> testAlphaInputClimbsByItsStep [

	studio plotterList selectItem: MRBarPlot.
	self assert: (self editorOf: #alpha: at: #plot) input climbRate equals: 0.1
]

{ #category : 'tests - my data' }
MRStudioPresenterTest >> testApplyingATableThatIsRefusedShowsTheErrorAndKeepsTheChart [

	self applyData: self fruitTableSource.
	studio dataCode text: '#( #( ''Fruit'' ''Supply'' ) )'.
	studio applyButton click.
	self assert: studio dataErrorLabel label equals: 'A table needs a header row and at least one data row'.
	self assert: studio chart plotters first categories equals: #( 'apple' 'cherry' )
]

{ #category : 'tests - my data' }
MRStudioPresenterTest >> testApplyingCodeThatDoesNotCompileShowsTheError [

	| categories |
	categories := studio chart plotters first categories.
	self applyData: '#( #( 1 '.
	self denyEmpty: studio dataErrorLabel label.
	self assert: studio chart plotters first categories equals: categories
]

{ #category : 'tests - my data' }
MRStudioPresenterTest >> testApplyingGoodDataClearsTheError [

	self applyData: '42'.
	studio dataCode text: self fruitTableSource.
	studio applyButton click.
	self assert: studio dataErrorLabel label equals: ''
]

{ #category : 'tests - my data' }
MRStudioPresenterTest >> testApplyingMyDataBuildsTheFormOfItsSeries [

	self applyData: '#( #( ''Fruit'' ''Supply'' ) #( ''apple'' 40 ) )'.
	self
		assertCollection: (studio editors select: [ :each | each target isInteger ] thenCollect: [ :each | each target ]) asSet
		hasSameElements: #( 1 )
]

{ #category : 'tests - my data' }
MRStudioPresenterTest >> testApplyingMyDataDrawsItAndWritesItInTheCode [

	self applyData: self fruitTableSource.
	self assert: studio chart plotters first categories equals: #( 'apple' 'cherry' ).
	self assert: (studio codePresenter text asString includesSubstring: 'MRBarPlot table:')
]

{ #category : 'tests - my data' }
MRStudioPresenterTest >> testApplyingMyDataKeepsTheChanges [

	studio configuration at: #plot set: (MRBarPlot parameters detect: [ :each | each name = #arrangement ]) to: #stacked.
	self applyData: self fruitTableSource.
	self assert: studio chart plotters first isStacked
]

{ #category : 'tests - my data' }
MRStudioPresenterTest >> testBackToExampleDataShowsTheExampleAndKeepsTheChanges [

	| categories |
	categories := studio chart plotters first categories.
	self applyData: self fruitTableSource.
	studio configuration at: #plot set: (MRBarPlot parameters detect: [ :each | each name = #arrangement ]) to: #stacked.
	studio exampleDataButton click.
	self assert: (studio dataLayout children includes: studio exampleList).
	self assert: studio chart plotters first categories equals: categories.
	self assert: studio chart plotters first isStacked
]

{ #category : 'tests - menus' }
MRStudioPresenterTest >> testBrowseItemIsEnabledOnlyWithASelectedExample [

	| browse |
	browse := studio exampleList actions allCommands first.
	studio exampleList unselectAll.
	self deny: browse canBeExecuted.
	studio plotterChosen: MRDumbbellPlot.
	self assert: browse canBeExecuted
]

{ #category : 'tests' }
MRStudioPresenterTest >> testChangingABooleanOfTheChart [

	studio plotterList selectItem: MRBarPlot.
	(self editorOf: #grid: at: #chart) input state: true.
	self assert: (studio codePresenter text asString includesSubstring: 'chart grid: true.')
]

{ #category : 'tests' }
MRStudioPresenterTest >> testChangingANumber [

	studio plotterList selectItem: MRBarPlot.
	(self editorOf: #width: at: #plot) input number: 0.5.
	self assert: (studio codePresenter text asString includesSubstring: 'plot width: 0.5.')
]

{ #category : 'tests' }
MRStudioPresenterTest >> testChangingASeriesColor [

	studio plotterList selectItem: MRBarPlot.
	studio exampleList selectItem: MRBarPlot class >> #basePenguinMasses.
	(self editorOf: #color: at: 2) input selectItem: Color orange.
	self assert: (studio codePresenter text asString includesSubstring: '(plot series at: 2) color: Color orange.')
]

{ #category : 'tests' }
MRStudioPresenterTest >> testChangingAnEditorChangesTheChartAndTheCode [

	studio plotterList selectItem: MRBarPlot.
	studio exampleList selectItem: MRBarPlot class >> #basePenguinMasses.
	(self editorOf: #arrangement at: #plot) input selectItem: #stacked.
	self assert: (studio codePresenter text asString includesSubstring: 'plot beStacked.').
	self assert: studio chart plotters first isStacked
]

{ #category : 'tests - plotters' }
MRStudioPresenterTest >> testChartPaneHasALabel [

	self assert: studio chartLabel label equals: 'Chart'
]

{ #category : 'tests' }
MRStudioPresenterTest >> testChoosingAPlotterListsItsBaseExamplesAndShowsTheFirst [

	studio plotterList selectItem: MRBarPlot.
	self assert: studio exampleList items asArray equals: MRBarPlot baseExamples asArray.
	self assert: studio configuration baseExample equals: MRBarPlot baseExamples first.
	self assert: studio summaryText text asString equals: MRBarPlot summary
]

{ #category : 'tests - my data' }
MRStudioPresenterTest >> testChoosingMyDataFillsItWithTheDataOfTheExample [

	studio myDataButton click.
	self
		assert: (self class compiler evaluate: studio dataCode text)
		equals: (MRBarPlot perform: studio exampleList selectedItem selector) table
]

{ #category : 'tests - my data' }
MRStudioPresenterTest >> testChoosingMyDataKeepsTheChart [

	| categories |
	categories := studio chart plotters first categories.
	studio myDataButton click.
	self assert: studio chart plotters first categories equals: categories
]

{ #category : 'tests - my data' }
MRStudioPresenterTest >> testChoosingMyDataShowsTheDataPane [

	studio myDataButton click.
	self assert: (studio dataLayout children includes: studio dataPane).
	self deny: (studio dataLayout children includes: studio exampleList)
]

{ #category : 'tests' }
MRStudioPresenterTest >> testCodeIsTheCodeOfTheConfiguration [

	studio plotterList selectItem: MRBarPlot.
	studio exampleList selectItem: MRBarPlot class >> #basePenguinMasses.
	self assert: studio codePresenter text asString equals: studio configuration code
]

{ #category : 'tests' }
MRStudioPresenterTest >> testCopyCodePutsTheCodeInTheClipboard [

	| saved |
	saved := Clipboard clipboardText.
	[
		studio plotterList selectItem: MRBarPlot.
		studio copyButton click.
		self assert: Clipboard clipboardText asString equals: studio configuration code ] ensure: [ Clipboard clipboardText: saved ]
]

{ #category : 'tests - plotters' }
MRStudioPresenterTest >> testEmptyFilterShowsAllThePlotters [

	studio plotterList applyFilter: 'strip'.
	studio plotterList applyFilter: ''.
	self assert: studio plotterList listPresenter items asArray equals: studio describedPlotters asArray
]

{ #category : 'tests' }
MRStudioPresenterTest >> testEveryBaseExampleOpensWithItsCode [
	"Choosing a base example builds the form of the class of its plot, which may be a subclass of the listed plotter (an error bar plot among the line examples)."

	| presenter |
	self timeLimit: 60 seconds.
	presenter := MRStudioPresenter new.
	presenter describedPlotters do: [ :plotter |
		plotter baseExamples do: [ :each |
			presenter exampleChosen: each.
			self assert: presenter configuration newChart isNotNil.
			self deny: presenter configuration code isEmpty ] ]
]

{ #category : 'tests - my data' }
MRStudioPresenterTest >> testExampleDataIsChosenAtFirst [

	self assert: studio exampleDataButton state.
	self assert: (studio dataLayout children includes: studio exampleList).
	self deny: (studio dataLayout children includes: studio dataPane)
]

{ #category : 'tests - menus' }
MRStudioPresenterTest >> testExampleListHasABrowseItem [

	self assert: (studio exampleList actions allCommands collect: [ :each | each name ] as: Array) equals: #( 'Browse' )
]

{ #category : 'tests - plotters' }
MRStudioPresenterTest >> testFilterKeepsTheChosenPlotterWhenStillShown [

	studio plotterList selectItem: MRBoxPlot.
	studio plotterList applyFilter: 'box'.
	self assert: studio plotterList selectedItem equals: MRBoxPlot
]

{ #category : 'tests - plotters' }
MRStudioPresenterTest >> testFilterShowsThePlottersWhoseNameIncludesTheText [

	studio plotterList applyFilter: 'strip'.
	self assert: studio plotterList listPresenter items asArray equals: { MRStripPlot }
]

{ #category : 'tests' }
MRStudioPresenterTest >> testFormHasAnEditorPerParameterOfTheChartThePlotAndEachSeries [

	studio plotterList selectItem: MRBarPlot.
	studio exampleList selectItem: MRBarPlot class >> #basePenguinMasses.
	self assert: studio editors size equals: MRChart parameters size + MRBarPlot parameters size + (2 * MRBarSeries parameters size).
	self assert: (self editorOf: #color: at: 2) parameter describedClass equals: MRBarSeries
]

{ #category : 'tests - histogram' }
MRStudioPresenterTest >> testHistogramDescribesItsArrangementAndShape [

	self assertCollection: (MRHistogramPlot parameters collect: [ :each | each name ]) includesAll: #( #arrangement #shape )
]

{ #category : 'tests - histogram' }
MRStudioPresenterTest >> testHistogramIsAPlotterOfTheStudio [

	self assert: (MRStudioPresenter new describedPlotters includes: MRHistogramPlot)
]

{ #category : 'tests - histogram' }
MRStudioPresenterTest >> testHistogramShapeParameterDrawsOutlines [

	| histogram |
	histogram := MRHistogramPlot new.
	(MRHistogramPlot parameters detect: [ :each | each name = #shape ]) applyValue: #outlines to: histogram.
	self assert: histogram shape equals: #outlines
]

{ #category : 'tests - histogram' }
MRStudioPresenterTest >> testHistogramSpeaksTheVocabularyOfTheBarPlot [
	"Bar-like plotters describe the same settings under the same names."

	| barPlot histogram |
	barPlot := MRBarPlot parameters collect: [ :each | each name ].
	histogram := MRHistogramPlot parameters collect: [ :each | each name ].
	#( #arrangement #orientation #barGap: ) do: [ :each |
		self assert: (barPlot includes: each).
		self assert: (histogram includes: each) ]
]

{ #category : 'tests' }
MRStudioPresenterTest >> testKiviatExampleDescribesTheKiviatAtTheChartLevel [

	studio plotterList selectItem: MRKiviatPlot.
	self assert: studio configuration newChart class equals: MRKiviat.
	self assert: studio describedLevels first value value equals: MRKiviat.
	self assert: studio describedLevels second value value equals: MRKiviatPlot
]

{ #category : 'tests' }
MRStudioPresenterTest >> testListsThePlottersWithBaseExamples [

	self assert: (studio plotterList items includes: MRBarPlot).
	self assert: (studio plotterList items allSatisfy: [ :each | each baseExamples isNotEmpty ])
]

{ #category : 'tests - my data' }
MRStudioPresenterTest >> testMyDataCanBeChosenForBarPlots [

	studio plotterList selectItem: MRBarPlot.
	self assert: studio myDataButton isEnabled
]

{ #category : 'tests - my data' }
MRStudioPresenterTest >> testMyDataCannotBeChosenForPlottersWithoutTables [

	studio plotterChosen: MRScatterPlot.
	self deny: studio myDataButton isEnabled
]

{ #category : 'tests' }
MRStudioPresenterTest >> testParametersOfASubclassWithoutBaseExampleAreShownOnTheSuperclassOne [

	| env subclass |
	env := SystemEnvironment new.
	env codeChangeAnnouncer: Announcer new.
	env at: #FixedLayout put: FixedLayout.
	subclass := (MRLinePlot << #MRFixtureLinePlot)
		            environment: env;
		            build.
	self assert: subclass defaultBaseExample equals: MRLinePlot defaultBaseExample.
	self deny: subclass parameters isEmpty
]

{ #category : 'tests' }
MRStudioPresenterTest >> testResetDropsTheChangesAndShowsTheDefaults [

	| arrangement |
	studio plotterList selectItem: MRBarPlot.
	arrangement := self editorOf: #arrangement at: #plot.
	arrangement input selectItem: #stacked.
	studio resetButton click.
	self assertEmpty: studio configuration changes.
	self assert: (self editorOf: #arrangement at: #plot) input selectedItem equals: #grouped
]

{ #category : 'tests - my data' }
MRStudioPresenterTest >> testResetKeepsMyData [

	self applyData: self fruitTableSource.
	studio resetButton click.
	self assert: studio chart plotters first categories equals: #( 'apple' 'cherry' )
]

{ #category : 'tests - chart' }
MRStudioPresenterTest >> testTheFigureFillsTheChartPane [
	"A figure of a fixed size was cut by a narrower pane, hiding the legend in the upper right corner."

	| figure |
	figure := studio chartPresenter blocElement.
	self assert: figure constraints horizontal resizer isMatchParent.
	self assert: figure constraints vertical resizer isMatchParent
]
