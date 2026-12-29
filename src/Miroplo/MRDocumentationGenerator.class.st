"
I write the documentation of plotters and charts from their code: their class comments, the comments of their public methods and their descriptions (`TMRDescribed`). I write a Microdown page per class with a `MicMicrodownTextualBuilder`, readable both on GitHub and by Microdown, an index (`README.md`), and a PNG image per base example and per shown value of each parameter.

Every page has the same sections, in this order:
1. the first paragraph of the class comment, the overview image of the class (`images/overview-<Class>.png`, when there is one) and links to the two pages about Miroplo as a whole, MiroploOverview and MiroploImplementationConcerns (written by hand in the same directory);
2. Quick start: the shortest base example creating the class through its API (`quickStartOf:`), with its image and code;
3. Configuring: for each level (the plot and its parts, or the chart) a table of the parameters (label, message, default, help) and a section per parameter showing its values side by side, each with its code;
4. More examples: the other base examples;
5. Design: the rest of the class comment, its headings one level lower;
6. API: the methods of the public protocols, class side first, with their signature and comment, then those inherited from the superclasses of the same package (`MRPlotter`).

## Examples

```
MRDocumentationGenerator instanceForBars
```

## Design Rationale

- The page is only as good as the comments: `uncommentedMethodsOf:` answers the public methods that need a comment and have none, so that a test keeps them all commented. Accessors need none.
- What is not API is left out by protocol: `private…`, `initialization`, extensions, the inspector extensions, the descriptions, the examples, and the layout, building and tool protocols (`isApiProtocol:`). An internal method must therefore be in a private protocol.

## Usage

`directory:` names where to write (its `images` subdirectory holds the images) and `describedClasses:` what to document (the plotters of the Studio and `MRChart` by default); `writeAll` writes everything again. The documentation of the repository is in its `doc` directory, written by `writeAll` and committed.

## Implementation Notes

- The builder writes the language of a code block as `language=smalltalk`, which GitHub does not highlight, and has no table message: `writeCode:on:`, `writeRow:on:` and `writeSeparatorOf:on:` write them.
- The parameters of the parts of a plot are shown on its first part.
- Images are 400 by 300 pixels, so three of them fit side by side in a table.
"
Class {
	#name : 'MRDocumentationGenerator',
	#superclass : 'Object',
	#instVars : [
		'directory',
		'describedClasses'
	],
	#category : 'Miroplo-Description',
	#package : 'Miroplo',
	#tag : 'Description'
}

{ #category : 'instances' }
MRDocumentationGenerator class >> instanceForBars [

	<sampleInstance>
	^ self new
		  describedClasses: { MRBarPlot };
		  yourself
]

{ #category : 'api' }
MRDocumentationGenerator >> apiMethodsOf: aBehavior [
	"Answer the methods of aBehavior that its documentation lists, sorted by selector: those of its public protocols, without those it gets from a trait."

	^ ((aBehavior localMethods select: [ :each | self isApiProtocol: each protocolName ]) sorted: [ :a :b | a selector <= b selector ]) asArray
]

{ #category : 'private' }
MRDocumentationGenerator >> codeTextOf: aParameter value: aValue [
	"Answer the code giving aValue, or (default) for a default that no message gives."

	^ (aParameter hasMessageFor: aValue)
		  ifTrue: [ '`' , (aParameter codeFor: aValue) , '`' ]
		  ifFalse: [ '(default)' ]
]

{ #category : 'private' }
MRDocumentationGenerator >> configurationOf: aParameter at: aTarget value: aValue [

	^ (MRChartConfiguration on: aParameter baseExample)
		  at: aTarget set: aParameter to: aValue;
		  yourself
]

{ #category : 'accessing' }
MRDocumentationGenerator >> describedClasses [

	^ describedClasses
]

{ #category : 'accessing' }
MRDocumentationGenerator >> describedClasses: aCollection [
	"Document these plotters and charts, one page each."

	describedClasses := aCollection asArray
]

{ #category : 'private' }
MRDocumentationGenerator >> describedLevelsOf: aClass [
	"Answer the target -> described class of each level documented on the page of aClass: the plot and the class of its parts, or the chart, a composite chart standing as one."

	| parts |
	((aClass includesBehavior: MRChart) or: [ aClass includesBehavior: MRCompositeChart ]) ifTrue: [ ^ { (#chart -> aClass) } ].
	parts := (MRChartConfiguration on: aClass defaultBaseExample) newPlot describedParts.
	^ parts ifEmpty: [ { (#plot -> aClass) } ] ifNotEmpty: [
		  {
			  (#plot -> aClass).
			  (1 -> parts first class) } ]
]

{ #category : 'private' }
MRDocumentationGenerator >> designOf: aClass [
	"Answer the comment of aClass after its first paragraph, its headings one level lower, to stand in the Design section of its page."

	| comment end |
	comment := aClass comment withUnixLineEndings trimBoth.
	end := comment indexOfSubCollection: String lf , String lf.
	end = 0 ifTrue: [ ^ '' ].
	^ String lf join: ((comment allButFirst: end + 1) lines collect: [ :each |
		   (each beginsWith: '#')
			   ifTrue: [ '#' , each ]
			   ifFalse: [ each ] ])
]

{ #category : 'accessing' }
MRDocumentationGenerator >> directory: aFileReference [
	"Write the documentation in aFileReference, its images in its subdirectory images."

	directory := aFileReference asFileReference
]

{ #category : 'api' }
MRDocumentationGenerator >> documentedSuperclassesOf: aClass [
	"Answer the superclasses of aClass whose API is documented with it: those of its own package."

	^ aClass allSuperclasses select: [ :each | each package = aClass package ]
]

{ #category : 'private' }
MRDocumentationGenerator >> imageNameOf: aCompiledMethod [

	^ aCompiledMethod methodClass instanceSide name , '-' , aCompiledMethod selector , '.png'
]

{ #category : 'private' }
MRDocumentationGenerator >> imageNameOf: aParameter value: aValue [

	^ aParameter describedClass name , '-' , (aParameter name copyWithout: $:) , '-' , (aParameter fileNameOf: aValue) , '.png'
]

{ #category : 'pages' }
MRDocumentationGenerator >> index [
	"Answer the page listing the documented classes, after the two pages about Miroplo as a whole."

	| builder |
	builder := self newBuilder.
	builder
		header: [ builder text: 'Miroplo documentation' ] withLevel: 1;
		newLine;
		unorderedListDuring: [
			builder item: [
				builder raw:
					'[MiroploOverview](MiroploOverview.md): figures, charts, composite charts and plotters, and what each is responsible for.' ].
			builder item: [
				builder raw:
					'[MiroploImplementationConcerns](MiroploImplementationConcerns.md): what the plots share (limits, ticks, legends, fonts, export, the Studio, this documentation), the design rules of the API, and the histogram normalisations and weights compared with Plotly and matplotlib.' ] ];
		newLine;
		paragraph: [
			builder
				text:
					'One page per plot, composite chart and chart, all built the same way: what it is, a quick start, how each message configures it (with images), more examples, its design, then its API. They are generated by ';
				monospace: 'MRDocumentationGenerator';
				text: ' from the class comments, the method comments, the descriptions of the classes (';
				monospace: 'parametersOn:';
				text: ') and their base examples (';
				monospace: '<baseExample>';
				text: ').' ];
		newLine;
		unorderedListDuring: [
			describedClasses do: [ :each |
				builder item: [
					builder
						raw: '[';
						text: each name;
						raw: '](';
						raw: each name;
						raw: '.md): ';
						text: (self summaryOf: each) ] ] ].
	^ builder contents
]

{ #category : 'initialization' }
MRDocumentationGenerator >> initialize [

	super initialize.
	describedClasses := {
		                    MRBarPlot.
		                    MRHistogramPlot.
		                    MRLinePlot.
		                    MRScatterPlot.
		                    MRRegressionPlot.
		                    MRDotIntervalPlot.
		                    MRDumbbellPlot.
		                    MRStairsPlot.
		                    MRStemPlot.
		                    MRFillBetweenPlot.
		                    MRStackPlot.
		                    MRDensityPlot.
		                    MREcdfPlot.
		                    MRBivariateDensityPlot.
		                    MRRugPlot.
		                    MRViolinPlot.
		                    MRBoxPlot.
		                    MRStripPlot.
		                    MRErrorBarPlot.
		                    MRHeatmapPlot.
		                    MRHexbinPlot.
		                    MRContourPlot.
		                    MRKiviatPlot.
		                    MRPiePlot.
		                    MRTreeMapPlot.
		                    MRJointPlot.
		                    MRPairPlot.
		                    MRClusterMap.
		                    MRFacetGrid.
		                    MRChart }
]

{ #category : 'api' }
MRDocumentationGenerator >> isAccessor: aMethod [
	"Answer whether aMethod only answers or sets an instance variable."

	| statements |
	aMethod isReturnField ifTrue: [ ^ true ].
	statements := aMethod ast statements.
	^ statements size = 1 and: [ statements first isAssignment and: [ statements first value isArgumentVariable ] ]
]

{ #category : 'api' }
MRDocumentationGenerator >> isApiProtocol: aString [
	"Answer whether the methods of the protocol named aString belong to the documented API. Private, initialization, extension, layout and tool protocols, and the examples, do not."

	^ ((aString beginsWith: 'private') or: [
		   (aString beginsWith: '*') or: [
			   #( 'initialization' 'inspector extensions' 'description' 'examples' 'instances' 'base examples' 'layout'
			      'accessing - layout' 'building' 'studio' 'inspecting' 'composites' ) includes: aString ] ]) not
]

{ #category : 'private' }
MRDocumentationGenerator >> newBuilder [

	^ MicMicrodownTextualBuilder new
		  setNewLineCharacterString: String lf;
		  yourself
]

{ #category : 'pages' }
MRDocumentationGenerator >> pageOf: aClass [
	"Answer the Microdown page of aClass, the same for every documented class: what it is and its overview, a quick start, how each message configures it (with images), more examples, its design, then its API."

	| builder |
	builder := self newBuilder.
	builder
		header: [ builder text: aClass name ] withLevel: 1;
		newLine;
		raw: (self summaryOf: aClass);
		newLine.
	self writeOverviewOf: aClass on: builder.
	self writeQuickStartOf: aClass on: builder.
	(self describedLevelsOf: aClass) do: [ :each | self writeParametersOf: each value at: each key on: builder ].
	self writeBaseExamplesOf: aClass on: builder.
	self writeDesignOf: aClass on: builder.
	self writeApiOf: aClass on: builder.
	^ builder contents
]

{ #category : 'private' }
MRDocumentationGenerator >> quickStartOf: aClass [
	"Answer the base example of aClass a reader tries first: the shortest of those whose code creates it through its API, else the shortest one."

	| examples showingApi |
	examples := aClass baseExamples.
	showingApi := examples select: [ :each | self showsApiOf: aClass in: each ].
	^ (showingApi ifEmpty: [ examples ]) detectMin: [ :each | (MRChartConfiguration on: each) code size ]
]

{ #category : 'writing' }
MRDocumentationGenerator >> render: aConfiguration as: aString [

	| figure file |
	figure := MRFigure new.
	figure extent: 400 @ 300.
	figure chartAtRow: 1 column: 1 put: aConfiguration newChart.
	file := directory / 'images' / aString.
	file ensureDelete.
	figure saveAsPNG: file
]

{ #category : 'private' }
MRDocumentationGenerator >> showsApiOf: aClass in: aCompiledMethod [
	"Answer whether the code of the base example aCompiledMethod sends aClass a creation message, not one answering a ready-made instance."

	| code |
	code := ' ' join: (MRChartConfiguration on: aCompiledMethod) code substrings.
	^ (code includesSubstring: aClass name , ' ') and: [ (code includesSubstring: aClass name , ' instance') not ]
]

{ #category : 'private' }
MRDocumentationGenerator >> summaryOf: aClass [
	"Answer the first paragraph of the comment of aClass: what it is."

	| comment end |
	comment := aClass comment withUnixLineEndings trimBoth.
	end := comment indexOfSubCollection: String lf , String lf.
	^ end = 0
		  ifTrue: [ comment ]
		  ifFalse: [ comment first: end - 1 ]
]

{ #category : 'private' }
MRDocumentationGenerator >> tableText: aString [
	"Answer aString on one line, without the bars that would end a table cell."

	^ ' ' join: (((aString copyReplaceAll: '|' with: '/') lines collect: [ :each | each trimBoth ]) reject: [ :each | each isEmpty ])
]

{ #category : 'api' }
MRDocumentationGenerator >> uncommentedMethodsOf: aClass [
	"Answer the names of the methods listed in the API of aClass that need a comment and have none. Accessors need none."

	^ { aClass } , (self documentedSuperclassesOf: aClass) flatCollect: [ :each |
		  (self apiMethodsOf: each class) , (self apiMethodsOf: each)
			  select: [ :method | method comment isNil and: [ (self isAccessor: method) not ] ]
			  thenCollect: [ :method | method printString ] ] as: Array
]

{ #category : 'writing' }
MRDocumentationGenerator >> write: aString to: aFileReference [

	aFileReference ensureDelete.
	aFileReference writeStreamDo: [ :stream | stream nextPutAll: aString withUnixLineEndings ]
]

{ #category : 'writing' }
MRDocumentationGenerator >> writeAll [
	"Write a page and its images per described class, and an index of the pages."

	(directory / 'images') ensureCreateDirectory.
	describedClasses do: [ :each | self writePageOf: each ].
	self write: self index to: directory / 'README.md'
]

{ #category : 'pages' }
MRDocumentationGenerator >> writeApiOf: aClass on: aBuilder [
	"Write the public methods of aClass, then those it inherits from the superclasses of its package, each class in its own section."

	self writeMethodsOf: aClass titled: 'API' on: aBuilder.
	(self documentedSuperclassesOf: aClass) do: [ :each | self writeMethodsOf: each titled: ('API inherited from {1}' format: { each name }) on: aBuilder ]
]

{ #category : 'pages' }
MRDocumentationGenerator >> writeBaseExamplesOf: aClass on: aBuilder [
	"Write the base examples of aClass but the quick start, each with its image and code."

	| others |
	others := aClass baseExamples copyWithout: (self quickStartOf: aClass).
	others ifEmpty: [ ^ self ].
	aBuilder
		newLine;
		header: [ aBuilder text: 'More examples' ] withLevel: 2.
	others do: [ :each |
		self
			writeExample: each
			titled: each selector
			level: 3
			on: aBuilder ]
]

{ #category : 'private' }
MRDocumentationGenerator >> writeCode: aString on: aBuilder [
	"Write aString in a Smalltalk code block. The builder would write its language as language=smalltalk, which GitHub does not highlight."

	aBuilder
		raw: '```smalltalk';
		newLine;
		raw: aString withUnixLineEndings;
		newLine;
		raw: '```';
		newLine
]

{ #category : 'pages' }
MRDocumentationGenerator >> writeDesignOf: aClass on: aBuilder [
	"Write the rest of the class comment of aClass: its examples to run, its design rationale and usage."

	| design |
	design := self designOf: aClass.
	design ifEmpty: [ ^ self ].
	aBuilder
		newLine;
		header: [ aBuilder text: 'Design' ] withLevel: 2;
		newLine;
		raw: design;
		newLine
]

{ #category : 'pages' }
MRDocumentationGenerator >> writeExample: aCompiledMethod titled: aString level: aNumber on: aBuilder [
	"Write a section titled aString showing the base example aCompiledMethod: its comment, its image and its code."

	aBuilder
		newLine;
		header: [ aBuilder text: aString ] withLevel: aNumber;
		newLine;
		paragraph: [ aBuilder text: (aCompiledMethod comment ifNil: [ '' ]) ];
		newLine;
		figureURLString: ('images/{1}' format: { (self imageNameOf: aCompiledMethod) })
		withCaption: [ aBuilder text: aCompiledMethod selector ];
		newLine;
		newLine.
	self writeCode: (MRChartConfiguration on: aCompiledMethod) code on: aBuilder
]

{ #category : 'writing' }
MRDocumentationGenerator >> writeImagesOf: aClass [

	aClass baseExamples do: [ :each | self render: (MRChartConfiguration on: each) as: (self imageNameOf: each) ].
	(self describedLevelsOf: aClass) do: [ :level |
		level value parameters do: [ :parameter |
			parameter shownValues do: [ :value |
				self render: (self configurationOf: parameter at: level key value: value) as: (self imageNameOf: parameter value: value) ] ] ]
]

{ #category : 'pages' }
MRDocumentationGenerator >> writeMethod: aMethod on: aBuilder [

	aBuilder item: [
		aBuilder monospace: aMethod ast selectorAndArgumentNames.
		aMethod comment ifNotNil: [ :comment | aBuilder text: ': ' , (self tableText: comment) ] ]
]

{ #category : 'pages' }
MRDocumentationGenerator >> writeMethodsOf: aClass titled: aString on: aBuilder [
	"Write a section titled aString, with a subsection per public protocol of aClass, class side first, listing the signature and the comment of each method."

	aBuilder
		newLine;
		header: [ aBuilder text: aString ] withLevel: 2.
	{ aClass class. aClass } do: [ :behavior |
		| groups |
		groups := (self apiMethodsOf: behavior) groupedBy: [ :each | each protocolName ].
		groups keysSortedSafely do: [ :protocol |
			aBuilder
				newLine;
				header: [
					aBuilder text: protocol.
					behavior isMeta ifTrue: [ aBuilder text: ' (class side)' ] ]
				withLevel: 3;
				newLine;
				unorderedListDuring: [ (groups at: protocol) do: [ :each | self writeMethod: each on: aBuilder ] ] ] ]
]

{ #category : 'pages' }
MRDocumentationGenerator >> writeOverviewOf: aClass on: aBuilder [
	"Write the overview image of aClass, when there is one, and the links to the pages every class shares."

	| name |
	name := 'overview-{1}.png' format: { aClass name }.
	(directory / 'images' / name) exists ifTrue: [
		aBuilder
			newLine;
			figureURLString: 'images/' , name withCaption: [ aBuilder text: aClass name ];
			newLine ].
	aBuilder
		newLine;
		raw:
			'Part of [Miroplo](README.md): [MiroploOverview](MiroploOverview.md) tells how figures, charts, composite charts and plotters share the work; [MiroploImplementationConcerns](MiroploImplementationConcerns.md) covers what they have in common.';
		newLine
]

{ #category : 'writing' }
MRDocumentationGenerator >> writePageOf: aClass [

	self write: (self pageOf: aClass) to: directory / (aClass name , '.md').
	self writeImagesOf: aClass
]

{ #category : 'pages' }
MRDocumentationGenerator >> writeParametersOf: aClass at: aTarget on: aBuilder [
	"Write how to configure aClass: a table of its messages, then a section per message with the code and image of each shown value, set on aTarget."

	aBuilder
		newLine;
		header: [
			aBuilder
				text: 'Configuring ';
				text: aClass name;
				text: (aTarget isInteger
					 ifTrue: [ ' (shown on the first one)' ]
					 ifFalse: [ '' ]) ]
		withLevel: 2;
		newLine.
	self
		writeRow: {
			[ aBuilder text: 'Parameter' ].
			[ aBuilder text: 'Message' ].
			[ aBuilder text: 'Default' ].
			[ aBuilder text: 'Help' ] }
		on: aBuilder.
	self writeSeparatorOf: 4 on: aBuilder.
	aClass parameters do: [ :each | self writeRowOf: each on: aBuilder ].
	aClass parameters do: [ :each | self writeVariationsOf: each at: aTarget on: aBuilder ]
]

{ #category : 'pages' }
MRDocumentationGenerator >> writeQuickStartOf: aClass on: aBuilder [
	"Write the shortest base example of aClass: its comment, its image and its code."

	self
		writeExample: (self quickStartOf: aClass)
		titled: 'Quick start'
		level: 2
		on: aBuilder
]

{ #category : 'private' }
MRDocumentationGenerator >> writeRow: aCollectionOfBlocks on: aBuilder [
	"Write a table row whose cells are written by aCollectionOfBlocks."

	aCollectionOfBlocks do: [ :each | aBuilder cell: each ].
	aBuilder
		raw: '|';
		newLine
]

{ #category : 'pages' }
MRDocumentationGenerator >> writeRowOf: aParameter on: aBuilder [

	self
		writeRow: {
				[ aBuilder text: aParameter label ].
				[ aBuilder monospace: aParameter messageCode ].
				[ aBuilder monospace: aParameter defaultCode ].
				[ aBuilder text: (self tableText: aParameter help) ] }
		on: aBuilder
]

{ #category : 'private' }
MRDocumentationGenerator >> writeSeparatorOf: anInteger on: aBuilder [
	"Write the row separating the header of a table of anInteger columns from its rows."

	anInteger timesRepeat: [ aBuilder headCell ].
	aBuilder
		raw: '|';
		newLine
]

{ #category : 'pages' }
MRDocumentationGenerator >> writeVariationsOf: aParameter at: aTarget on: aBuilder [
	"Write the section of aParameter: its help, then a table with the code and the image of each of its shown values."

	| values |
	values := aParameter shownValues.
	aBuilder
		newLine;
		header: [ aBuilder text: aParameter label ] withLevel: 3;
		newLine;
		paragraph: [
			aBuilder
				text: (self tableText: aParameter help);
				text: ' Shown on ';
				monospace: aParameter baseExample selector;
				text: '.' ];
		newLine.
	self writeRow: (values collect: [ :each | [ aBuilder raw: (self codeTextOf: aParameter value: each) ] ]) on: aBuilder.
	self writeSeparatorOf: values size on: aBuilder.
	self
		writeRow: (values collect: [ :each |
				 [ aBuilder figureURLString: 'images/' , (self imageNameOf: aParameter value: each) withCaption: [ aBuilder text: (aParameter fileNameOf: each) ] ] ])
		on: aBuilder
]
