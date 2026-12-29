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
MRDocumentationGeneratorTest >> testChartPageDoesNotListTheMethodsOfBloc [

	| page |
	page := self generator pageOf: MRChart.
	self deny: (page includesSubstring: 'inherited from BlElement')
]

{ #category : 'tests' }
MRDocumentationGeneratorTest >> testChartPageShowsItsParametersOnAChart [

	| page |
	page := self generator pageOf: MRChart.
	self assert: (page includesSubstring: '## Configuring MRChart').
	self assert: (page includesSubstring: '| `yScale: #linear` | `yScale: #log` |').
	self deny: (page includesSubstring: '## Configuring MRBarPlot')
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
MRDocumentationGeneratorTest >> testEveryPageHasTheSameSections [

	| page headings |
	page := self generator pageOf: MRFacetGrid.
	headings := page lines select: [ :each | each beginsWith: '## ' ].
	self
		assert: headings
		equals:
		#( '## Quick start' '## Configuring MRFacetGrid' '## More examples' '## Design' '## API'
		   '## API inherited from MRCompositeChart' )
]

{ #category : 'tests' }
MRDocumentationGeneratorTest >> testEveryParameterHasValuesToShow [

	{
		MRBarPlot.
		MRBarSeries.
		MRHistogramPlot.
		MRLinePlot.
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
MRDocumentationGeneratorTest >> testPageLeavesOutTheInternalHelpersOfThePlotters [

	| page |
	page := self generator pageOf: MRHistogramPlot.
	#( '`dashArrays`' '`dashPatterns`' '`lineStyleNames`' '`lineStyleOf: ' '`pixelsPerPoint`' ) do: [ :each |
		self deny: (page includesSubstring: each) description: each ]
]

{ #category : 'tests' }
MRDocumentationGeneratorTest >> testPageLeavesOutThePrivateMethods [

	| page |
	page := self generator pageOf: MRHistogramPlot.
	self deny: (page includesSubstring: 'private - computing').
	self deny: (page includesSubstring: '`normalize: aRow total: aNumber`')
]

{ #category : 'tests' }
MRDocumentationGeneratorTest >> testPageLinksTheOverviewAndTheConcerns [

	| page |
	page := self generator pageOf: MRBoxPlot.
	self assert: (page includesSubstring: '(MiroploOverview.md)').
	self assert: (page includesSubstring: '(MiroploImplementationConcerns.md)')
]

{ #category : 'tests' }
MRDocumentationGeneratorTest >> testPageListsTheCreationMessages [

	| page |
	page := self generator pageOf: MRBarPlot.
	self assert: (page includesSubstring: '### instance creation').
	self assert: (page includesSubstring: '- `categories: ')
]

{ #category : 'tests' }
MRDocumentationGeneratorTest >> testPageListsTheMethodsInheritedFromThePlotter [

	| page |
	page := self generator pageOf: MRHistogramPlot.
	self assert: (page includesSubstring: '## API inherited from MRPlotter').
	self assert: (page includesSubstring: '- `alpha: ')
]

{ #category : 'tests' }
MRDocumentationGeneratorTest >> testPageListsThePublicMethodsByProtocol [

	| page |
	page := self generator pageOf: MRHistogramPlot.
	self assert: (page includesSubstring: '### options - normalization').
	self assert: (page includesSubstring: '- `normalizedAsPercents`: ' , (MRHistogramPlot >> #normalizedAsPercents) comment lines first).
	self assert: (page includesSubstring: '- `width: aNumber`')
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
MRDocumentationGeneratorTest >> testPageShowsTheWholeClassComment [

	| page |
	page := self generator pageOf: MRHistogramPlot.
	self assert: (page includesSubstring: '- Not supported yet: hatches, the data keyword, the `stone` bin strategy.')
]

{ #category : 'tests' }
MRDocumentationGeneratorTest >> testPagesAreWrittenWithLinefeeds [

	self generator writeAll.
	self deny: ((directory / 'MRBarPlot.md') contents includes: Character cr)
]

{ #category : 'tests' }
MRDocumentationGeneratorTest >> testPublicMethodsOfTheDocumentedClassesHaveAComment [

	| generator |
	generator := MRDocumentationGenerator new.
	self assert: (generator describedClasses flatCollect: [ :each | generator uncommentedMethodsOf: each ] as: Array) equals: #(  )
]

{ #category : 'tests' }
MRDocumentationGeneratorTest >> testQuickStartCreatesThePlotThroughItsApi [

	| generator |
	generator := self generator.
	generator describedClasses do: [ :each |
		self
			assert: (generator showsApiOf: each in: (generator quickStartOf: each))
			description: each name , ' has no quick start creating it through its API' ]
]

{ #category : 'tests' }
MRDocumentationGeneratorTest >> testTheHistogramHasItsPage [

	self assert: (MRDocumentationGenerator new index includesSubstring: '[MRHistogramPlot](MRHistogramPlot.md)')
]

{ #category : 'tests' }
MRDocumentationGeneratorTest >> testTheLineHasItsPage [

	self assert: (MRDocumentationGenerator new index includesSubstring: '[MRLinePlot](MRLinePlot.md)')
]

{ #category : 'tests' }
MRDocumentationGeneratorTest >> testWriteAllWritesAPageAnIndexAndAnImagePerVariation [

	self generator writeAll.
	self assert: (directory / 'MRBarPlot.md') exists.
	self assert: ((directory / 'README.md') contents includesSubstring: '[MRBarPlot](MRBarPlot.md)').
	self assert: (directory / 'images' / 'MRBarPlot-arrangement-stacked.png') exists.
	self assert: (directory / 'images' / 'MRBarSeries-color-orange.png') exists
]
