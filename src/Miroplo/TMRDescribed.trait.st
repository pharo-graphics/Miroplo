"
I describe the variation points of a class of Miroplo on its class side: what a user can set on its instances (`parametersOn:`, answered as `MRParameter`s by `parameters`) and the examples on which they are shown (class-side methods marked `<baseExample>`, and methods of other classes marked `<baseExampleOf: #MyClassName>`, such as the ones of `MRBarPlotPlotlyExamples`, all answered by `baseExamples`).

`MRPlotter`, `MRChart` and the parts of plotters (`MRBarSeries`) use me. `MRChartConfiguration`, `MRDocumentationGenerator` and `MRStudioPresenter` are built entirely on what I answer, as the layout studio of Laymina is built on its layout classes.

## Examples

```
MRParameterBuilder instanceForBars
```

## Design Rationale

- A class describes only its own settings: the chart, the plot and the parts of the plot are documented and edited at their own level, and nested by the tools.
- A base example answers a plotter with its data only (or a chart, when several plotters are needed), without style: the user's changes and the variations are the only settings, so the code shown is the example followed by them.
- `defaultBaseExample` is the first base example by selector; a part class (`MRBarSeries`) answers the one of its plotter. A parameter needing other data names its own (`MRParameter>>baseExample:`).

## Usage

1. A class overrides the class-side `parametersOn:`, calling super, and writes one to three `<baseExample>` methods.
2. `parameters` builds an `MRParameterBuilder`, lets `parametersOn:` fill it and answers its parameters.
3. `MRPlotter class>>partsSelector` and `MRPlotter>>describedParts` say which parts of a plotter have parameters of their own (the series of an `MRBarPlot`).
"
Trait {
	#name : 'TMRDescribed',
	#category : 'Miroplo-Description',
	#package : 'Miroplo',
	#tag : 'Description'
}

{ #category : 'description' }
TMRDescribed classSide >> baseExamples [
	"Answer my class-side methods marked <baseExample>, and the methods of other classes marked <baseExampleOf: #MyName>, sorted by selector."

	| mine elsewhere |
	mine := self class methods select: [ :each | each hasPragmaNamed: #baseExample ].
	elsewhere := (Pragma allNamed: #baseExampleOf:)
		             select: [ :each | each arguments first = self instanceSide name ]
		             thenCollect: [ :each | each method ].
	^ mine , elsewhere asSortedCollection: [ :a :b | a selector <= b selector ]
]

{ #category : 'description' }
TMRDescribed classSide >> defaultBaseExample [
	"Answer the base example on which my parameters are shown, unless they name another one: my first own base example, else the first one marked for me elsewhere, else, when I have none and inherit my parameters, the one of my superclass."

	| examples |
	examples := self baseExamples.
	examples ifEmpty: [
		(self superclass respondsTo: #defaultBaseExample) ifTrue: [ ^ self superclass defaultBaseExample ].
		self error: ('{1} has no base example' format: { self name }) ].
	^ examples detect: [ :each | each methodClass = self class ] ifNone: [ examples first ]
]

{ #category : 'description' }
TMRDescribed classSide >> parameters [
	"Answer the descriptions of what a user can set on my instances, in the order of parametersOn:."

	| builder |
	builder := MRParameterBuilder for: self.
	self parametersOn: builder.
	^ builder parameters
]

{ #category : 'description' }
TMRDescribed classSide >> parametersOn: aBuilder [
	"Describe what a user can set on my instances, with the messages of aBuilder (number:, choice:, ...)."

	
]

{ #category : 'description' }
TMRDescribed classSide >> summary [
	"Answer the first paragraph of my comment, which says what I am."

	^ (self comment ifNil: [ '' ]) lines ifEmpty: [ '' ] ifNotEmpty: [ :lines | lines first ]
]
