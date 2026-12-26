"
I am a Renraku rule reporting the sends of the plotting messages of `MRChart` (`plotX:y:`, `hist:`, `barXValues:heightValues:`…, listed by `MRChartPlottingMessageRule class>>plottingSelectors`). They duplicate the creation of the plotters and will be removed: a plotter is created by its own class (`MRLinePlot xValues: … yValues: …`), usually in an `instance…` method of that class, and added to a chart with `MRChart>>addPlotter:`, as in `MRBarPlot class>>exampleBarColors`.

## Examples

```
MRChartPlottingMessageRule exampleMethodsSendingPlottingMessages
```

## Design Rationale

- I report everywhere: examples, instances, helpers and tests. When I report nothing, the plotting messages can be removed from `MRChart`.
- The selectors are listed in my class rather than read from a protocol of `MRChart`, so I keep reporting the senders after the methods are removed.
- Some creation messages of the plotters have the same selector as a plotting message (`MRBarPlot class>>barXValues:heightValues:`, `MRStemPlot class>>stem:`…). A send to a plotter class, or to `self` on the class side of a plotter, is therefore accepted.
- The methods of `MRChart` and its subclasses are not checked: they implement the plotting messages (`plotX:y:format:` sends `plotX:y:`) until these are removed. Their class-side methods, such as `MRChart class>>instanceHistogram`, are checked.

## Usage

1. Renraku creates me, as every rule whose class answers true to `checksMethod`, and runs me on the methods it criticizes (for instance `ReCriticEngine critiquesOf: aMethod`); I am in the group Miroplo.
2. Renraku sends me `basicCheck:` with a compiled method, and reports a critique when I answer true.

- I hold no state between checks.

## Implementation Notes

- The receiver is checked syntactically: a plotting message sent to a variable holding a plotter is still reported, which is right since plotters do not understand them.
- Renraku caches its rules: after loading me in a running image, `ReRuleManager reset` makes me run.
"
Class {
	#name : 'MRChartPlottingMessageRule',
	#superclass : 'ReAbstractRule',
	#category : 'Miroplo-Rules',
	#package : 'Miroplo-Rules'
}

{ #category : 'testing - interest' }
MRChartPlottingMessageRule class >> checksMethod [

	^ true
]

{ #category : 'examples' }
MRChartPlottingMessageRule class >> exampleMethodsSendingPlottingMessages [
	"Inspect the methods of the Miroplo packages that still send a plotting message of MRChart."

	<example>
	| rule packages |
	rule := self instanceRule.
	packages := self packageOrganizer packages select: [ :each | each name beginsWith: 'Miroplo' ].
	^ (packages flatCollect: [ :each | each methods select: [ :method | rule basicCheck: method ] ]) inspect
]

{ #category : 'accessing' }
MRChartPlottingMessageRule class >> group [

	^ 'Miroplo'
]

{ #category : 'instances' }
MRChartPlottingMessageRule class >> instanceRule [
	"Answer the rule, ready to check methods with basicCheck:."

	<sampleInstance>
	^ self new
]

{ #category : 'accessing' }
MRChartPlottingMessageRule class >> plottingSelectors [
	"Answer the plotting messages of MRChart that duplicate the creation of the plotters, to be removed."

	^ #( #barXValues:heightValues: #barhYValues:widthValues: #boxPlot: #densityPlot: #errorBarX:y:xErr:yErr: #errorBarX:y:yErr: #fillBetweenX:y1:
	     #fillBetweenX:y1:y2: #fillBetweenY:x1: #fillBetweenY:x1:x2: #heatmap: #hexbinX:y: #hist: #plotX:y: #plotX:y:format:
	     #scatterX:y: #stackPlotX:ys: #stairs: #stairs:edges: #stem: #stemLocations:heads: #violinPlot: #violinPlot:positions: )
]

{ #category : 'accessing' }
MRChartPlottingMessageRule class >> ruleName [

	^ 'Plotting message of MRChart'
]

{ #category : 'manifest' }
MRChartPlottingMessageRule class >> uniqueIdentifierName [
	"This name should be unique and should change only when the rule completely changes semantics."

	^ 'MRChartPlottingMessageRule'
]

{ #category : 'running' }
MRChartPlottingMessageRule >> basicCheck: aMethod [
	"Answer whether aMethod, outside the implementation of a chart, sends a plotting message of MRChart."

	(aMethod methodClass includesBehavior: MRChart) ifTrue: [ ^ false ].
	^ aMethod ast sendNodes anySatisfy: [ :node |
		  (self isPlotting: node) and: [ (self isSentToAPlotterClass: node in: aMethod) not ] ]
]

{ #category : 'private - testing' }
MRChartPlottingMessageRule >> isPlotting: aMessageNode [

	^ self class plottingSelectors includes: aMessageNode selector
]

{ #category : 'private - testing' }
MRChartPlottingMessageRule >> isSentToAPlotterClass: aMessageNode in: aMethod [
	"Answer whether aMessageNode goes to the class side of a plotter: to a plotter class named by its global, or to self in a class-side method of a plotter. Some creation messages of the plotters have the same selector as a plotting message."

	| receiver |
	receiver := aMessageNode receiver.
	receiver isSelfVariable ifTrue: [
		^ aMethod methodClass isClassSide and: [ aMethod methodClass instanceSide includesBehavior: MRPlotter ] ].
	^ receiver isGlobalVariable and: [
		  | value |
		  value := receiver variable value.
		  value isClass and: [ value includesBehavior: MRPlotter ] ]
]

{ #category : 'accessing' }
MRChartPlottingMessageRule >> rationale [

	^ 'The plotting messages of MRChart (plotX:y:, hist:, barXValues:heightValues:...) duplicate the creation of the plotters and will be removed. Create the plotter with its class (MRLinePlot x:y:, MRBarPlot barXValues:heightValues:...), usually through an instance method of the plotter class, and add it to the chart with addPlotter:.'
]
