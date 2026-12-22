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
MRStudioPresenterTest >> editorOf: aSymbol at: aTarget [

	^ studio editors detect: [ :each | each parameter name = aSymbol and: [ each target = aTarget ] ]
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

{ #category : 'tests' }
MRStudioPresenterTest >> testChoosingAPlotterListsItsBaseExamplesAndShowsTheFirst [

	studio plotterList selectItem: MRBarPlot.
	self assert: studio exampleList items asArray equals: MRBarPlot baseExamples asArray.
	self assert: studio configuration baseExample equals: MRBarPlot baseExamples first.
	self assert: studio summaryText text asString equals: MRBarPlot summary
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

{ #category : 'tests' }
MRStudioPresenterTest >> testFormHasAnEditorPerParameterOfTheChartThePlotAndEachSeries [

	studio plotterList selectItem: MRBarPlot.
	studio exampleList selectItem: MRBarPlot class >> #basePenguinMasses.
	self assert: studio editors size equals: MRChart parameters size + MRBarPlot parameters size + (2 * MRBarSeries parameters size).
	self assert: (self editorOf: #color: at: 2) parameter describedClass equals: MRBarSeries
]

{ #category : 'tests' }
MRStudioPresenterTest >> testListsThePlottersWithBaseExamples [

	self assert: (studio plotterList items includes: MRBarPlot).
	self assert: (studio plotterList items allSatisfy: [ :each | each baseExamples isNotEmpty ])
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
