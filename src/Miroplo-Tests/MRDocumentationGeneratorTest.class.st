"
I test `MRDocumentationGenerator` on `MRBarPlot` and `MRChart`. setUp makes a temporary directory, removed by tearDown.
"
Class {
	#name : 'MRDocumentationGeneratorTest',
	#superclass : 'TestCase',
	#instVars : [
		'directory'
	],
	#category : 'Miroplo-Tests-Description',
	#package : 'Miroplo-Tests',
	#tag : 'Description'
}

{ #category : 'helpers' }
MRDocumentationGeneratorTest >> generator [

	^ MRDocumentationGenerator new
		  directory: directory;
		  describedClasses: { MRBarPlot };
		  yourself
]

{ #category : 'running' }
MRDocumentationGeneratorTest >> setUp [

	super setUp.
	directory := FileLocator temp asFileReference / ('miroplo-doc-' , UUID new asString36).
	directory ensureCreateDirectory
]

{ #category : 'running' }
MRDocumentationGeneratorTest >> tearDown [

	directory ensureDeleteAll.
	super tearDown
]

{ #category : 'tests' }
MRDocumentationGeneratorTest >> testChartPageShowsItsParametersOnAChart [

	| page |
	page := self generator pageOf: MRChart.
	self assert: (page includesSubstring: '## Parameters of MRChart').
	self assert: (page includesSubstring: '| `yScale: #linear` | `yScale: #log` |').
	self deny: (page includesSubstring: '## Parameters of MRBarPlot')
]

{ #category : 'tests' }
MRDocumentationGeneratorTest >> testEveryImageOfAPageIsWritten [

	| generator page |
	generator := self generator.
	generator writeAll.
	page := (directory / 'MRBarPlot.md') contents.
	(page lines select: [ :each | each includesSubstring: '](images/' ]) do: [ :line |
		(line substrings: '()') do: [ :each |
			(each beginsWith: 'images/') ifTrue: [ self assert: (directory resolve: each) exists description: each ] ] ]
]

{ #category : 'tests' }
MRDocumentationGeneratorTest >> testEveryParameterHasValuesToShow [

	{
		MRBarPlot.
		MRBarSeries.
		MRHistogram.
		MRChart } do: [ :class | class parameters do: [ :each | self denyEmpty: each shownValues ] ]
]

{ #category : 'tests' }
MRDocumentationGeneratorTest >> testPageHasARowPerParameterOfThePlotAndItsParts [

	| page |
	page := self generator pageOf: MRBarPlot.
	MRBarPlot parameters , MRBarSeries parameters do: [ :each |
		self assert: (page includesSubstring: ('| {1} |' format: { each label })) description: each label ]
]

{ #category : 'tests' }
MRDocumentationGeneratorTest >> testPageNamesThePlotterAndItsSummary [

	| page |
	page := self generator pageOf: MRBarPlot.
	self assert: (page lines first: 3) asArray equals: {
		'# MRBarPlot'.
		''.
		MRBarPlot summary }
]

{ #category : 'tests' }
MRDocumentationGeneratorTest >> testPageShowsTheCodeOfEachVariation [

	| page |
	page := self generator pageOf: MRBarPlot.
	self assert: (page includesSubstring: '| `beGrouped` | `beStacked` |').
	self assert: (page includesSubstring: '| `width: 0.4` | `width: 0.8` | `width: 1` |')
]

{ #category : 'tests' }
MRDocumentationGeneratorTest >> testPageShowsTheCodeOfTheBaseExamples [

	| page |
	page := self generator pageOf: MRBarPlot.
	self assert: (page includesSubstring: (MRChartConfiguration on: MRBarPlot class >> #baseFruitSupply) code withUnixLineEndings)
]

{ #category : 'tests' }
MRDocumentationGeneratorTest >> testPagesAreWrittenWithLinefeeds [

	self generator writeAll.
	self deny: ((directory / 'MRBarPlot.md') contents includes: Character cr)
]

{ #category : 'tests' }
MRDocumentationGeneratorTest >> testTheHistogramHasItsPage [

	self assert: (MRDocumentationGenerator new index includesSubstring: '[MRHistogram](MRHistogram.md)')
]

{ #category : 'tests' }
MRDocumentationGeneratorTest >> testWriteAllWritesAPageAnIndexAndAnImagePerVariation [

	self generator writeAll.
	self assert: (directory / 'MRBarPlot.md') exists.
	self assert: ((directory / 'README.md') contents includesSubstring: '[MRBarPlot](MRBarPlot.md)').
	self assert: (directory / 'images' / 'MRBarPlot-arrangement-stacked.png') exists.
	self assert: (directory / 'images' / 'MRBarSeries-color-orange.png') exists
]
