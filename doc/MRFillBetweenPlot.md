# MRFillBetweenPlot

I am the area between two curves of a `MRChart`. Both curves share their x values; `y1` and `y2` give one value per x, or one for all (a horizontal line, 0 by default). I fill one closed `MRPolygonPatch` per region: `where:` selects the x values to fill and splits the area into separate regions, `interpolate:` ends the regions where the curves cross, and `stepsBefore`, `stepsAfter` or `stepsMiddle` draw the curves as steps (`MRStepping`).

## Examples

```
MRFillBetweenPlot examplePlotType.
MRFillBetweenPlot exampleFillBetweenDemo.
MRFillBetweenPlot exampleSelectiveFill.
MRFillBetweenPlot exampleConfidenceBand.
MRFillBetweenPlot exampleFillBetweenX.
MRFillBetweenPlot exampleSteps.
MRFillBetweenPlot exampleInteraction
```

## Design Rationale

- I compute my polygons as follows: for each run of true values of `where`, the polygon starts at the first x on `y2`, goes along `y1`, comes back along `y2`; with `interpolate:` its two ends are the points where `y1 - y2` changes sign, found by linear interpolation; my stepping (`MRNoSteps` by default, see `MRStepping`) turns the x values and the values of each run into the vertices of its curves before.
- I keep the vocabulary of `MRFillBetweenPlot class>>xValues:y1Values:y2Values:` whatever my orientation: `x` is the independent axis, `y1` and `y2` the dependent one. `MRFillBetweenPlot class>>yValues:x1Values:x2Values:` maps its arguments on them.
- Without color, the fill takes the next color of the palette of my chart and has no outline; `color:` sets both the fill and the outline, `faceColor:` only the fill, `edgeColor:` only the outline; `alpha:` makes both transparent; the line style messages of `TMRLineStyled` style the outline.
- Like all patches, my polygons are drawn above the grid.

## Usage

1. `MRFillBetweenPlot class>>xValues:y1Values:` (down to 0), `MRFillBetweenPlot class>>xValues:y1Values:y2Values:`, and their horizontal counterparts `MRFillBetweenPlot class>>yValues:x1Values:` and `MRFillBetweenPlot class>>yValues:x1Values:x2Values:` create me with my data, and `MRChart>>addPlotter:` adds me to a chart (see `MRPlotter`), which gives me one color of its palette.
2. My chart reads my polygons (`patches`) for autoscaling and my `legendEntries` (a filled rectangle).

## Implementation Notes

- I have one slot and setter per argument, hence many slots.
- Not supported yet: hatches, masked or NaN values.
- I take a color of the palette even when `color:` or `faceColor:` is given, because my chart gives it to me before I am configured.

## Invariants and Assumptions

- `y1`, `y2` and `where`, when they are collections, have the size of `x`; `xValues:y1Values:y2Values:` changes the data at once.

## Base examples

### baseBetweenTwoCurves

The area between two sines.

![baseBetweenTwoCurves](images/MRFillBetweenPlot-baseBetweenTwoCurves.png)

```smalltalk
| plot chart |
plot := MRFillBetweenPlot xValues: MRFillBetweenPlot demoX y1Values: MRFillBetweenPlot demoY1 y2Values: MRFillBetweenPlot demoY2.
chart := MRChart new.
chart addPlotter: plot.
chart
```

### baseConfidenceBand

A band of plus or minus 0.5 around a line, mostly transparent.

![baseConfidenceBand](images/MRFillBetweenPlot-baseConfidenceBand.png)

```smalltalk
| x plot chart |
x := (0 to: 10) asArray.
plot := (MRFillBetweenPlot xValues: x y1Values: (x collect: [ :each | each / 2 + 1.5 ]) y2Values: (x collect: [ :each | each / 2 + 0.5 ]))
	  alpha: 0.3;
	  yourself.
chart := MRChart new.
chart addPlotter: plot.
chart
```

### baseHorizontalBand

The area between two curves of y, laid along the y axis.

![baseHorizontalBand](images/MRFillBetweenPlot-baseHorizontalBand.png)

```smalltalk
| y plot chart |
y := MRFillBetweenPlot linspaceFrom: 0 to: 2 * Float pi count: 40.
plot := MRFillBetweenPlot yValues: y x1Values: (y collect: [ :each | each sin + 2 ]) x2Values: (y collect: [ :each | each cos / 2 ]).
chart := MRChart new.
chart addPlotter: plot.
chart
```

### baseOutlinedArea

The area under eight points down to 0, outlined in black.

![baseOutlinedArea](images/MRFillBetweenPlot-baseOutlinedArea.png)

```smalltalk
| plot chart |
plot := (MRFillBetweenPlot xValues: MRFillBetweenPlot stepDemoX y1Values: MRFillBetweenPlot stepDemoY)
	  edgeColor: Color black;
	  yourself.
chart := MRChart new.
chart addPlotter: plot.
chart
```

### basePlotlyBasicOverlaid



![basePlotlyBasicOverlaid](images/MRFillBetweenPlotPlotlyExamples-basePlotlyBasicOverlaid.png)

```smalltalk
| blue red chart |
blue := Color r: 99 g: 110 b: 250 range: 255.
red := Color r: 239 g: 85 b: 59 range: 255.
chart := MRChart new
	addPlotter: ((MRFillBetweenPlot xValues: #( 1 2 3 4 ) y1Values: #( 0 2 3 5 ))
		faceColor: blue;
		alpha: 0.5;
		yourself);
	addPlotter: ((MRFillBetweenPlot xValues: #( 1 2 3 4 ) y1Values: #( 3 5 1 7 ) y2Values: #( 0 2 3 5 ))
		faceColor: red;
		alpha: 0.5;
		yourself);
	addPlotter: ((MRLinePlot xValues: #( 1 2 3 4 ) yValues: #( 0 2 3 5 ))
		color: blue;
		marker: MRMarker circle;
		label: 'trace 0';
		yourself);
	addPlotter: ((MRLinePlot xValues: #( 1 2 3 4 ) yValues: #( 3 5 1 7 ))
		color: red;
		marker: MRMarker circle;
		label: 'trace 1';
		yourself);
	legend;
	yourself.
chart
```

### basePlotlyGradientFill



![basePlotlyGradientFill](images/MRFillBetweenPlotPlotlyExamples-basePlotlyGradientFill.png)

```smalltalk
| darkBlue chart |
darkBlue := Color r: 0 g: 0 b: 139 range: 255.
chart := MRChart new
	addPlotter: ((MRFillBetweenPlot xValues: #( 1 2 3 4 ) y1Values: #( 1 6 2 6 ) y2Values: #( 3 4 8 3 ))
		faceColor: (Color r: 65 g: 105 b: 225 range: 255);
		alpha: 0.5;
		yourself);
	addPlotter: ((MRLinePlot xValues: #( 1 2 3 4 ) yValues: #( 3 4 8 3 ))
		color: darkBlue;
		yourself);
	addPlotter: ((MRLinePlot xValues: #( 1 2 3 4 ) yValues: #( 1 6 2 6 ))
		color: darkBlue;
		yourself);
	yourself.
chart
```

### basePlotlyInteriorFilling



![basePlotlyInteriorFilling](images/MRFillBetweenPlotPlotlyExamples-basePlotlyInteriorFilling.png)

```smalltalk
| indigo chart |
indigo := Color r: 75 g: 0 b: 130 range: 255.
chart := MRChart new
	addPlotter: ((MRFillBetweenPlot xValues: #( 1 2 3 4 ) y1Values: #( 1 6 2 6 ) y2Values: #( 3 4 8 3 ))
		faceColor: indigo;
		alpha: 0.5;
		yourself);
	addPlotter: ((MRLinePlot xValues: #( 1 2 3 4 ) yValues: #( 3 4 8 3 ))
		color: indigo;
		label: 'trace 0';
		yourself);
	addPlotter: ((MRLinePlot xValues: #( 1 2 3 4 ) yValues: #( 1 6 2 6 ))
		color: indigo;
		label: 'trace 1';
		yourself);
	legend;
	yourself.
chart
```

### basePlotlyOverlaidWithoutBoundaryLines



![basePlotlyOverlaidWithoutBoundaryLines](images/MRFillBetweenPlotPlotlyExamples-basePlotlyOverlaidWithoutBoundaryLines.png)

```smalltalk
| chart |
chart := MRChart new
	addPlotter: ((MRFillBetweenPlot xValues: #( 1 2 3 4 ) y1Values: #( 0 2 3 5 ))
		faceColor: (Color r: 99 g: 110 b: 250 range: 255);
		alpha: 0.5;
		label: 'trace 0';
		yourself);
	addPlotter: ((MRFillBetweenPlot xValues: #( 1 2 3 4 ) y1Values: #( 3 5 1 7 ) y2Values: #( 0 2 3 5 ))
		faceColor: (Color r: 239 g: 85 b: 59 range: 255);
		alpha: 0.5;
		label: 'trace 1';
		yourself);
	legend;
	yourself.
chart
```

### basePlotlySelectHoverPoints



![basePlotlySelectHoverPoints](images/MRFillBetweenPlotPlotlyExamples-basePlotlySelectHoverPoints.png)

```smalltalk
| darkViolet violet chart |
darkViolet := Color r: 148 g: 0 b: 211 range: 255.
violet := Color r: 238 g: 130 b: 238 range: 255.
chart := MRChart new
	addPlotter: ((MRFillBetweenPlot xValues: #( 0 0.5 1 1.5 2 ) y1Values: #( 0 1 2 1 0 ))
		faceColor: darkViolet;
		yourself);
	addPlotter: ((MRFillBetweenPlot xValues: #( 3 3.5 4 4.5 5 ) y1Values: #( 0 1 2 1 0 ))
		faceColor: violet;
		yourself);
	addPlotter: ((MRLinePlot xValues: #( 0 0.5 1 1.5 2 ) yValues: #( 0 1 2 1 0 ))
		color: darkViolet;
		marker: MRMarker circle;
		label: 'Points + Fills';
		yourself);
	addPlotter: ((MRLinePlot xValues: #( 3 3.5 4 4.5 5 ) yValues: #( 0 1 2 1 0 ))
		color: violet;
		marker: MRMarker circle;
		label: 'Points only';
		yourself);
	title: 'hover on points or fill';
	xLimits: #( 0 5.2 );
	yLimits: #( 0 3 );
	legend;
	yourself.
chart
```

### basePositiveHumps

A sine filled down to 0 only where it is positive: one region per hump, ending where the sine crosses 0.

![basePositiveHumps](images/MRFillBetweenPlot-basePositiveHumps.png)

```smalltalk
| x y plot chart |
x := MRFillBetweenPlot linspaceFrom: 0 to: 4 * Float pi count: 50.
y := x collect: [ :each | each sin ].
plot := (MRFillBetweenPlot xValues: x y1Values: y)
	  where: (y collect: [ :each | each >= 0 ]);
	  interpolate: true;
	  yourself.
chart := MRChart new.
chart addPlotter: plot.
chart
```

### baseSeabornFmriEstimate

For each event, the mean signal by timepoint as a line, and the 95% confidence interval of the mean as a band around it.

![baseSeabornFmriEstimate](images/MRFillBetweenPlotSeabornExamples-baseSeabornFmriEstimate.png)

```smalltalk
| chart timepoints |
chart := MRChart new.
timepoints := (0 to: 18) asArray.
{
	('stim' -> MRFillBetweenPlotSeabornExamples fmriStim -> (Color r: 31 g: 119 b: 180 range: 255)).
	('cue' -> MRFillBetweenPlotSeabornExamples fmriCue -> (Color r: 255 g: 127 b: 14 range: 255)) } do: [ :each |
	| values color |
	values := each key value.
	color := each value.
	chart addPlotter: ((MRFillBetweenPlot xValues: timepoints y1Values: values second y2Values: values third)
			 faceColor: color;
			 alpha: 0.2;
			 yourself).
	chart addPlotter: ((MRLinePlot xValues: timepoints yValues: values first)
			 color: color;
			 label: each key key;
			 yourself) ].
chart := chart
	  xLabel: 'timepoint';
	  yLabel: 'signal';
	  legend;
	  yourself.
chart
```

### baseSeabornFmriFullExtent

For each event, a thin line per subject, and a band covering all the values, from their minimum to their maximum at each timepoint.

![baseSeabornFmriFullExtent](images/MRFillBetweenPlotSeabornExamples-baseSeabornFmriFullExtent.png)

```smalltalk
| chart timepoints |
chart := MRChart new.
timepoints := (0 to: 18) asArray.
{
	('stim' -> MRFillBetweenPlotSeabornExamples fmriStim -> MRFillBetweenPlotSeabornExamples fmriStimBySubject -> (Color r: 31 g: 119 b: 180 range: 255)).
	('cue' -> MRFillBetweenPlotSeabornExamples fmriCue -> MRFillBetweenPlotSeabornExamples fmriCueBySubject -> (Color r: 255 g: 127 b: 14 range: 255)) } do: [ :each |
	| values subjects color |
	values := each key key value.
	subjects := each key value.
	color := each value.
	subjects do: [ :signal |
		chart addPlotter: ((MRLinePlot xValues: timepoints yValues: signal)
				 color: color;
				 lineWidth: 0.5;
				 yourself) ].
	chart addPlotter: ((MRFillBetweenPlot xValues: timepoints y1Values: (values at: 4) y2Values: (values at: 5))
			 faceColor: color;
			 alpha: 0.2;
			 label: each key key key;
			 yourself) ].
chart := chart
	  xLabel: 'timepoint';
	  yLabel: 'signal';
	  legend;
	  yourself.
chart
```

### baseSeabornSeaIce

The interval between the sea ice extents of 1980 and 2019, day by day: a faint ribbon without edges.

![baseSeabornSeaIce](images/MRFillBetweenPlotSeabornExamples-baseSeabornSeaIce.png)

```smalltalk
| chart |
chart := MRChart new
	addPlotter: ((MRFillBetweenPlot
		  xValues: MRFillBetweenPlotSeabornExamples seaIceDays
		  y1Values: MRFillBetweenPlotSeabornExamples seaIce1980
		  y2Values: MRFillBetweenPlotSeabornExamples seaIce2019)
		faceColor: (Color r: 31 g: 119 b: 180 range: 255);
		alpha: 0.2;
		yourself);
	xLabel: 'Day';
	yourself.
chart
```

### baseSeabornSeaIceWithEdges

The same interval, half transparent, with opaque edges 2 points wide.

![baseSeabornSeaIceWithEdges](images/MRFillBetweenPlotSeabornExamples-baseSeabornSeaIceWithEdges.png)

```smalltalk
| chart |
chart := MRChart new
	addPlotter: ((MRFillBetweenPlot
		  xValues: MRFillBetweenPlotSeabornExamples seaIceDays
		  y1Values: MRFillBetweenPlotSeabornExamples seaIce1980
		  y2Values: MRFillBetweenPlotSeabornExamples seaIce2019)
		color: (Color r: 31 g: 119 b: 180 range: 255);
		alpha: 0.5;
		edgeAlpha: 1;
		lineWidth: 2;
		yourself);
	xLabel: 'Day';
	yourself.
chart
```

### baseWhereFirstIsHigher

Two crossing curves filled only where the first is above the second, the regions ending where they cross.

![baseWhereFirstIsHigher](images/MRFillBetweenPlot-baseWhereFirstIsHigher.png)

```smalltalk
| x y1 y2 plot chart |
x := MRFillBetweenPlot linspaceFrom: 0 to: 2 * Float pi count: 60.
y1 := x collect: [ :each | each sin ].
y2 := x collect: [ :each | (2 * each) cos / 2 ].
plot := (MRFillBetweenPlot xValues: x y1Values: y1 y2Values: y2)
	  where: (y1 with: y2 collect: [ :a :b | a > b ]);
	  interpolate: true;
	  yourself.
chart := MRChart new.
chart addPlotter: plot.
chart
```

## Parameters of MRFillBetweenPlot

| Parameter | Message | Default | Help |
| --- | --- | --- | --- |
| Shape | `displayedAsAreas, displayedAsOutlines` | `#areas` | Fill the area between the curves, or draw only its outline. |
| Steps | `noSteps, stepsAfter, stepsBefore, stepsMiddle` | `#none` | Join the points by straight lines, or draw steps holding each value before its x, after it, or around it. |
| Orientation | `beHorizontal, beVertical` | `#vertical` | Fill between curves of x, or lay the area along the y axis, between curves of y. |
| Color | `color:` | `-` | Set the color of the fill and of the outline. Without it, the fill takes the next color of the palette of its chart and has no outline. |
| Face color | `faceColor:` | `-` | Set the color of the fill only. |
| Edge color | `edgeColor:` | `-` | Set the color of the outline only. |
| Line width | `lineWidth:` | `1` | Set the width of the outline, in points; 0 removes it. |
| Line style | `lineStyleDashdot, lineStyleDashed, lineStyleDotted, lineStyleSolid` | `#solid` | Draw the outline solid, with dashes, dots, or both. |
| Edge alpha | `edgeAlpha:` | `1` | Set the opacity of the outline alone, between 0 and 1. Without it, the outline takes the opacity of the fill. |
| Alpha | `alpha:` | `1` | Set the opacity of my patches, between 0 (transparent) and 1 (opaque, the default). |

### Shape

Fill the area between the curves, or draw only its outline. Shown on `baseBetweenTwoCurves`.

| `displayedAsAreas` | `displayedAsOutlines` |
| --- | --- |
| ![areas](images/MRFillBetweenPlot-shape-areas.png) | ![outlines](images/MRFillBetweenPlot-shape-outlines.png) |

### Steps

Join the points by straight lines, or draw steps holding each value before its x, after it, or around it. Shown on `baseOutlinedArea`.

| `noSteps` | `stepsBefore` | `stepsAfter` | `stepsMiddle` |
| --- | --- | --- | --- |
| ![none](images/MRFillBetweenPlot-steps-none.png) | ![before](images/MRFillBetweenPlot-steps-before.png) | ![after](images/MRFillBetweenPlot-steps-after.png) | ![middle](images/MRFillBetweenPlot-steps-middle.png) |

### Orientation

Fill between curves of x, or lay the area along the y axis, between curves of y. Shown on `baseBetweenTwoCurves`.

| `beVertical` | `beHorizontal` |
| --- | --- |
| ![vertical](images/MRFillBetweenPlot-orientation-vertical.png) | ![horizontal](images/MRFillBetweenPlot-orientation-horizontal.png) |

### Color

Set the color of the fill and of the outline. Without it, the fill takes the next color of the palette of its chart and has no outline. Shown on `baseBetweenTwoCurves`.

| `color: Color orange` | `color: Color gray` |
| --- | --- |
| ![orange](images/MRFillBetweenPlot-color-orange.png) | ![gray](images/MRFillBetweenPlot-color-gray.png) |

### Face color

Set the color of the fill only. Shown on `baseBetweenTwoCurves`.

| `faceColor: Color lightGray` |
| --- |
| ![lightGray](images/MRFillBetweenPlot-faceColor-lightGray.png) |

### Edge color

Set the color of the outline only. Shown on `baseBetweenTwoCurves`.

| `edgeColor: Color black` |
| --- |
| ![black](images/MRFillBetweenPlot-edgeColor-black.png) |

### Line width

Set the width of the outline, in points; 0 removes it. Shown on `baseOutlinedArea`.

| `lineWidth: 1` | `lineWidth: 3` |
| --- | --- |
| ![1](images/MRFillBetweenPlot-lineWidth-1.png) | ![3](images/MRFillBetweenPlot-lineWidth-3.png) |

### Line style

Draw the outline solid, with dashes, dots, or both. Shown on `baseOutlinedArea`.

| `lineStyleSolid` | `lineStyleDashed` | `lineStyleDotted` | `lineStyleDashdot` |
| --- | --- | --- | --- |
| ![solid](images/MRFillBetweenPlot-lineStyle-solid.png) | ![dashed](images/MRFillBetweenPlot-lineStyle-dashed.png) | ![dotted](images/MRFillBetweenPlot-lineStyle-dotted.png) | ![dashdot](images/MRFillBetweenPlot-lineStyle-dashdot.png) |

### Edge alpha

Set the opacity of the outline alone, between 0 and 1. Without it, the outline takes the opacity of the fill. Shown on `baseOutlinedArea`.

| `edgeAlpha: 0.3` | `edgeAlpha: 1` |
| --- | --- |
| ![0.3](images/MRFillBetweenPlot-edgeAlpha-0.3.png) | ![1](images/MRFillBetweenPlot-edgeAlpha-1.png) |

### Alpha

Set the opacity of my patches, between 0 (transparent) and 1 (opaque, the default). Shown on `baseBetweenTwoCurves`.

| `alpha: 0.4` | `alpha: 1` |
| --- | --- |
| ![0.4](images/MRFillBetweenPlot-alpha-0.4.png) | ![1](images/MRFillBetweenPlot-alpha-1.png) |

## API

### instance creation (class side)

- `xValues: aCollection y1Values: aCollectionOrNumber`: Answer the area between the curve aCollectionOrNumber over aCollection and 0.
- `xValues: aCollection y1Values: aCollectionOrNumber y2Values: anotherCollectionOrNumber`: Answer the area between two curves over aCollection, each one value per x or one for all.
- `yValues: aCollection x1Values: aCollectionOrNumber`: Answer the area between the curve aCollectionOrNumber over the y values aCollection and 0 (see `MRFillBetweenPlot class>>yValues:x1Values:x2Values:`).
- `yValues: aCollection x1Values: aCollectionOrNumber x2Values: anotherCollectionOrNumber`: Answer the area between two curves over the y values aCollection, the horizontal counterpart of `MRFillBetweenPlot class>>xValues:y1Values:y2Values:`. The fill keeps the vocabulary of `xValues:y1Values:y2Values:`: its x values are the y values, its y1 and y2 values the x1 and x2 values.

### accessing - data

- `xValues`
- `xValues: aCollection y1Values: aCollectionOrNumber y2Values: anotherCollectionOrNumber`: Set the x values and the two curves to fill between: one value per x, or one for all.
- `y1Values`
- `y2Values`

### accessing - options

- `interpolate`
- `interpolate: aBoolean`: When true, each region selected by where ends where y1 and y2 cross, instead of on its last selected x.
- `isHorizontal`
- `where`
- `where: aCollectionOfBooleans`: Fill only at the x values whose boolean is true; each run of true values is a separate region.

### accessing - style

- `color`
- `color: aColor`: Set the color of the fill and of its outline.
- `edgeAlpha`
- `edgeAlpha: aNumber`: Set the opacity of my outline alone, between 0 and 1.
- `edgeColor`
- `edgeColor: aColor`: Set the color of the outline only. The fill has no outline by default.
- `faceColor`
- `faceColor: aColor`: Set the color of the fill only; `Color transparent` leaves it empty.
- `lineStyle`
- `lineWidth`
- `lineWidth: aNumber`: Set the width of the outline in points (1 by default); 0 removes it.

### axes

- `legendEntries`: Answer my label with a rectangle filled and outlined as my polygons.

### options

- `beHorizontal`: Fill between curves of x over y (`MRChart>>fillBetweenY:x1:x2:`), keeping the vocabulary of `MRFillBetweenPlot class>>xValues:y1Values:y2Values:`.
- `beVertical`: Fill between curves of y over x (`MRChart>>fillBetweenX:y1:y2:`), the default.
- `displayedAsAreas`: Fill the area between my curves, the default. As MRHistogramPlot>>displayedAsAreas.
- `displayedAsOutlines`: Draw only the outline of the area between my curves, in my edge color, else my color, else the color my chart gave me. As MRHistogramPlot>>displayedAsOutlines.
- `fillEverywhere`: Fill at all the x values, the default.
- `sameEdgeAlpha`: Give my outline my alpha, as my fill, the default.

### options - steps

- `noSteps`: Join the points by straight lines, the default.
- `stepsAfter`: Draw the curves as steps that hold each value on the interval after its x, until the next one.
- `stepsBefore`: Draw the curves as steps that hold each value on the interval before its x.
- `stepsMiddle`: Draw the curves as steps that hold each value around its x, changing halfway between two x.

### testing

- `isFilled`: Answer whether the area between my curves is filled (see displayedAsAreas).

## API inherited from MRPlotter

### composites (class side)

- `canBeDisplayedIn: aCompositeClass`: Answer whether my instances can stand in the main chart of a composite chart of aCompositeClass (see `MRCompositeChart`). By default they cannot: the plotters showing pairs of values answer what the composite needs.

### studio (class side)

- `firstParagraph`: Answer the first paragraph of my comment, which says what I am.
- `summary`: Answer the first paragraph of my comment, which says what I am, then the composite charts I can stand in, asking them at the time (see `canBeDisplayedIn:`).

### testing (class side)

- `readsTables`: Answer whether I can be built from a table of the user's data (table:), as the studio needs for its data pane.

### accessing

- `alpha`: Answer the opacity of my patches, from 0 to 1.
- `annotations`: Answer the elements I show over my patches, such as the labels of bars, placed by the plot area after them.
- `chart`
- `chart: aChart`
- `patches`: Answer the patches I currently draw.

### accessing - style

- `alpha: aNumber`: Set the opacity of my patches, between 0 (transparent) and 1 (opaque).
- `label: aStringOrCollection`: Set the label shown in the legend: one string, or one per dataset for a histogram of several datasets.

### axes

- `allPatches`: Answer all my patches, as a flat collection.
- `aspectRatio`: Answer the ratio of the width to the height that my chart must give its plot area, or nil to let it fill the room.
- `colorCount`: Answer how many colors of the palette of my chart I take.
- `defaultColors: aCollectionOfColors`: Set the colors my chart gives me from its palette, one per color I need (colorCount).
- `invertedAxes`: Answer the axes (#x, #y) I turn around: their values go down to the left or to the top, unless the limits of my chart are given.
- `legendEntries`: Answer my legend entries: associations from a label to a swatch element.
- `logAxes`: Answer the axes (#x, #y) I put on a log scale.
- `managedTicksOn: anAxis`: Answer the ticks I place on anAxis, as location -> label associations, or nil to let my chart choose them.
- `palette`: Answer the palette of my chart, or the default one while I am in no chart.
- `requiredValuesOn: anAxis`: Answer values on anAxis (#x or #y) that autoscaling must cover besides my patches.
- `showsNumbersByColors`: Answer whether the colors of my patches show numbers, on the `MRColorScale` answered by colorScale: I can then have a color bar.
- `stickyValuesOn: anAxis`: Answer the values autoscaling margins must not go past on anAxis (#x or #y).

### composites

- `colorOfPoints`: Answer the color standing for my data, for the marginal plots of a composite chart: the first color my chart gave me, or the first of my palette.

### interaction

- `whenPatch: anEventClass do: aBlock`: Evaluate aBlock with the event and the patch each time one of my patches receives an event of anEventClass. The handler is kept when my patches are rebuilt.

### options

- `opaque`: Draw my patches opaque, without changing the transparency of their colors, the default.

### testing

- `fillsPlotArea`: Answer whether my patches cover my whole plot area, leaving no room for a legend inside it: the automatic legend location then puts it beside.
- `isBelowGrid`: Answer whether the grid of my chart is drawn over my patches. By default it is not: the grid stays behind the plot.
- `isChart`: Answer false: I am a plotter, drawn inside a chart.
