# MRBoxPlot

I am a box plot of one or several datasets in a `MRChart`: for each dataset, a box from the first to the third quartile crossed by the median, whiskers to the most extreme data within 1.5 interquartile ranges, caps at their ends, and the fliers beyond them as markers. I get the numbers from `MRBoxStatistics` and draw them with `MRPolygonPatch` lines and boxes and `MRMarkerPatch` fliers and means.

## Examples

```
MRBoxPlot exampleBoxPlotDemo.
MRBoxPlot exampleInteraction.
MRBoxPlot examplePlotType.
MRBoxPlotSeabornExamples exampleTitanicDodged
```

## Design Rationale

- A letter-value plot (seaborn's boxenplot) is not a class of its own: `showLetterValues` draws, instead of whiskers, one box per letter value of Tukey (the fourths, that is the quartiles, then the eighths, sixteenths...: each leaves half of the remaining tails out), each narrower and lighter than the one inside it, and as fliers the values beyond the last one (`MRBoxStatistics>>letterValuesTo:`); their number grows with the size of each dataset (Tukey's rule, `automaticLetterValueDepth`) unless `letterValueDepth:` fixes it. `showWhiskers` comes back to the default.
- I speak the vocabulary of the plotters of the Studio: `displayedAsAreas` / `displayedAsOutlines`, `beHorizontal` / `beVertical`, show/hide pairs (`showNotches`, `showMeans`, `showFliers`, `showCaps`, `showBoxes` and their `hide…`), `meansAsLines` / `meansAsMarkers`, `positionLabels:`, `dodgedAt:among:` and the line styles of `TMRLineStyled`. My settings are Booleans and objects, never Symbols.
- How far the whiskers reach is an `MRWhiskers` object chosen by `whiskersAtInterquartileRanges:`, `whiskersAtPercentiles:to:` or `whiskersAtExtrema`.
- Styles are messages: `color:` (face and edge), `faceColor:`, `edgeColor:` (outline, whiskers, caps), `medianColor:`, `meanColor:`, `flierColor:`, `flierFaceColor:`, `flierSize:`, `flierMarker:`, `lineWidth:`, `whiskerLineWidth:`. The defaults are those of matplotlib: black outlines and whiskers, the face in the color my chart gives me, the median and the mean in the second and third colors of the palette.
- I keep the patches of each part apart (`parts` at `#boxes`, `#medians`, `#whiskers`, `#caps`, `#fliers`, `#means`) and draw them in that layered order: whiskers and caps under the boxes, medians and means over them.
- I work in (position @ value) and swap the coordinates once, in `oriented:`, so horizontal boxes need no other code.
- I put a tick at each position (`managedTicksOn:`) and require half a unit around the extreme positions (`requiredValuesOn:`), which autoscaling does not go past. Ticks fixed with `xTicks:` win.

## Usage

1. `MRBoxPlot class>>values:` gives me a collection of numbers (one box) or a collection of such collections (one box per collection), and `MRChart>>addPlotter:` adds me to a chart (see `MRPlotter`). `MRBoxPlot class>>groups:labels:` answers one dodged box plot per group, as seaborn's hue.
2. My setters rebuild me: `compute` asks `MRBoxStatistics` for the statistics of each dataset, `newPatches` builds the parts.
3. `statistics` answers them, one per dataset; each patch knows its `dataset` index, so a handler given to `whenPatch:do:` finds the box it belongs to.

## Implementation Notes

- The notched box is a ten-vertex polygon narrowed to half its width at the median, between `confidenceLow` and `confidenceHigh`.
- Default widths are 0.15 times the span of the positions, clipped between 0.15 and 0.5. A dodged box plot draws its boxes 1/count as wide, shifted from the position (`drawnPositionAt:`).

## Invariants and Assumptions

- Each dataset has at least one number. `positions:` and per-dataset settings have one entry per dataset.

## Base examples

### baseOutliers

One box of the gallery data: values between 0 and 100, a peak at 50, and outliers on both sides.

![baseOutliers](images/MRBoxPlot-baseOutliers.png)

```smalltalk
| plot chart |
plot := MRBoxPlot outlierDemoBox.
chart := MRChart new.
chart addPlotter: plot.
chart
```

### baseSeabornTitanicAge

The ages of the passengers, one horizontal box: seaborn's boxplot(x=titanic['age']).

![baseSeabornTitanicAge](images/MRBoxPlotSeabornExamples-baseSeabornTitanicAge.png)

```smalltalk
| chart |
chart := MRChart new
	  addPlotter: ((MRBoxPlotSeabornExamples
		    seabornStyled: (MRBoxPlot values: (MRViolinPlotSeabornExamples titanicAgesByClass flatCollect: [ :each | each ]))
		    color: MRViolinPlotSeabornExamples deepColors first)
			   beHorizontal;
			   widths: 0.8;
			   yourself);
	  xLabel: 'age';
	  hideYTicks;
	  yourself.
chart
```

### baseSeabornTitanicAgeByClass

The ages of the passengers of each class, horizontal boxes: seaborn's boxplot(data=titanic, x='age', y='class').

![baseSeabornTitanicAgeByClass](images/MRBoxPlotSeabornExamples-baseSeabornTitanicAgeByClass.png)

```smalltalk
| chart |
chart := MRChart new
	  addPlotter: ((MRBoxPlotSeabornExamples
		    seabornStyled: (MRBoxPlot values: MRViolinPlotSeabornExamples titanicAgesByClass)
		    color: MRViolinPlotSeabornExamples deepColors first)
			   beHorizontal;
			   widths: 0.8;
			   positionLabels: MRBoxPlotSeabornExamples classLabels;
			   yourself);
	  xLabel: 'age';
	  yLabel: 'class';
	  yourself.
chart
```

### baseSeabornTitanicDodged

The ages in each class of the passengers who died and who survived, side by side: seaborn's hue='alive'.

![baseSeabornTitanicDodged](images/MRBoxPlotSeabornExamples-baseSeabornTitanicDodged.png)

```smalltalk
| chart |
chart := MRChart new.
(MRBoxPlot
	 groups: {
		 (MRViolinPlotSeabornExamples titanicAgesOfAlive: 1).
		 (MRViolinPlotSeabornExamples titanicAgesOfAlive: 2) }
	 labels: MRBoxPlotSeabornExamples classLabels) withIndexDo: [ :boxes :index |
		chart addPlotter: ((MRBoxPlotSeabornExamples seabornStyled: boxes color: (MRViolinPlotSeabornExamples deepColors at: index))
			 label: (#( 'no' 'yes' ) at: index);
			 yourself) ].
chart := chart
	  xLabel: 'class';
	  yLabel: 'age';
	  legend;
	  yourself.
chart
```

### baseSeabornTitanicExtrema

The ages of each class, narrower boxes whose whiskers reach the extrema: seaborn's whis=(0, 100), width=.5.

![baseSeabornTitanicExtrema](images/MRBoxPlotSeabornExamples-baseSeabornTitanicExtrema.png)

```smalltalk
| chart |
chart := MRChart new
	  addPlotter: ((MRBoxPlotSeabornExamples
		    seabornStyled: (MRBoxPlot values: MRViolinPlotSeabornExamples titanicAgesByClass)
		    color: MRViolinPlotSeabornExamples deepColors first)
			   whiskersAtExtrema;
			   widths: 0.5;
			   positionLabels: MRBoxPlotSeabornExamples classLabels;
			   yourself);
	  xLabel: 'class';
	  yLabel: 'age';
	  yourself.
chart
```

### baseSeabornTitanicLetterValues

The ages of the passengers of each class as letter-value boxes: seaborn's boxenplot(data=titanic, x='class', y='age').

![baseSeabornTitanicLetterValues](images/MRBoxPlotSeabornExamples-baseSeabornTitanicLetterValues.png)

```smalltalk
| chart |
chart := MRChart new
	  addPlotter: ((MRBoxPlotSeabornExamples
		    seabornStyled: (MRBoxPlot values: MRViolinPlotSeabornExamples titanicAgesByClass)
		    color: MRViolinPlotSeabornExamples deepColors first)
			   showLetterValues;
			   widths: 0.8;
			   positionLabels: MRBoxPlotSeabornExamples classLabels;
			   yourself);
	  xLabel: 'class';
	  yLabel: 'age';
	  yourself.
chart
```

### baseSeabornTitanicLetterValuesDodged

The ages in each class of the passengers who died and who survived, as letter-value boxes side by side, three letter values each: seaborn's boxenplot(data=titanic, x='class', y='age', hue='alive', k_depth=3).

![baseSeabornTitanicLetterValuesDodged](images/MRBoxPlotSeabornExamples-baseSeabornTitanicLetterValuesDodged.png)

```smalltalk
| chart |
chart := MRChart new.
(MRBoxPlot
	 groups: {
		 (MRViolinPlotSeabornExamples titanicAgesOfAlive: 1).
		 (MRViolinPlotSeabornExamples titanicAgesOfAlive: 2) }
	 labels: MRBoxPlotSeabornExamples classLabels) withIndexDo: [ :boxes :index |
		chart addPlotter: ((MRBoxPlotSeabornExamples seabornStyled: boxes color: (MRViolinPlotSeabornExamples deepColors at: index))
			 showLetterValues;
			 letterValueDepth: 3;
			 label: (#( 'no' 'yes' ) at: index);
			 yourself) ].
chart := chart
	  xLabel: 'class';
	  yLabel: 'age';
	  legend;
	  yourself.
chart
```

### baseSeabornTitanicNotched

The ages of each class in notched boxes without caps, crosses as fliers and thick red medians: seaborn's notch=True, showcaps=False, flierprops, medianprops.

![baseSeabornTitanicNotched](images/MRBoxPlotSeabornExamples-baseSeabornTitanicNotched.png)

```smalltalk
| chart |
chart := MRChart new
	  addPlotter: ((MRBoxPlotSeabornExamples
		    seabornStyled: (MRBoxPlot values: MRViolinPlotSeabornExamples titanicAgesByClass)
		    color: ((Color r: 0.3 g: 0.5 b: 0.7) alpha: 0.5))
			   beHorizontal;
			   widths: 0.8;
			   showNotches;
			   hideCaps;
			   flierMarker: MRMarker cross;
			   medianColor: Color red;
			   positionLabels: MRBoxPlotSeabornExamples classLabels;
			   yourself);
	  xLabel: 'age';
	  yLabel: 'class';
	  yourself.
chart
```

### baseSeabornTitanicOutlines

The same groups drawn as outlines in the colors of the groups: seaborn's fill=False.

![baseSeabornTitanicOutlines](images/MRBoxPlotSeabornExamples-baseSeabornTitanicOutlines.png)

```smalltalk
| chart |
chart := MRChart new.
(MRBoxPlot
	 groups: {
		 (MRViolinPlotSeabornExamples titanicAgesOfAlive: 1).
		 (MRViolinPlotSeabornExamples titanicAgesOfAlive: 2) }
	 labels: MRBoxPlotSeabornExamples classLabels) withIndexDo: [ :boxes :index |
		| color |
		color := MRViolinPlotSeabornExamples deepColors at: index.
		chart addPlotter: (boxes
			 displayedAsOutlines;
			 color: color;
			 medianColor: color;
			 flierColor: color;
			 lineWidth: 1.25;
			 label: (#( 'no' 'yes' ) at: index);
			 yourself) ].
chart := chart
	  xLabel: 'class';
	  yLabel: 'age';
	  legend;
	  yourself.
chart
```

### baseThreeBoxes

Three boxes of normal samples of growing spread.

![baseThreeBoxes](images/MRBoxPlot-baseThreeBoxes.png)

```smalltalk
| random plot chart |
random := Random seed: 3.
plot := MRBoxPlot values:
	  ((1 to: 3) collect: [ :each | (1 to: 200) collect: [ :index | random nextNormalMean: each deviation: each / 2 ] ]).
chart := MRChart new.
chart addPlotter: plot.
chart
```

## Parameters of MRBoxPlot

| Parameter | Message | Default | Help |
| --- | --- | --- | --- |
| Display | `displayedAsAreas, displayedAsOutlines` | `#outlines` | Draw only the outline of the boxes, or fill them with their face color. |
| Orientation | `beHorizontal, beVertical` | `#vertical` | Stand the boxes up, or lay them along the x axis. |
| Summary | `showLetterValues, showWhiskers` | `#whiskers` | Draw a box and whiskers, or a box per letter value (fourths, eighths, sixteenths...) as seaborn's boxenplot. |
| Letter value depth | `letterValueDepth:` | `4` | Draw this many letter values for every dataset, instead of a number growing with its size. |
| Whiskers at interquartile ranges | `whiskersAtInterquartileRanges:` | `1.5` | Make the whiskers reach this many interquartile ranges beyond the quartiles; more values are fliers with less. |
| Notches | `hideNotches, showNotches` | `#hidden` | Narrow the boxes around their medians over the confidence interval of the median, or not. |
| Fliers | `hideFliers, showFliers` | `#shown` | Draw the values beyond the whiskers as markers, or not. |
| Caps | `hideCaps, showCaps` | `#shown` | Draw a cap at the end of each whisker, or not. |
| Boxes | `hideBoxes, showBoxes` | `#shown` | Draw the boxes, or only their whiskers, medians, means and fliers. |
| Means | `hideMeans, showMeans` | `#hidden` | Draw the mean of each box, or not. |
| Mean style | `meansAsLines, meansAsMarkers` | `#markers` | Draw the shown means as triangles, or as dashed lines across the boxes. |
| Widths | `widths:` | `0.5` | Set the width of the boxes, in data units. |
| Color | `color:` | `-` | Draw the faces and the edges of the boxes in this color. |
| Face color | `faceColor:` | `-` | Fill the boxes with this color, when they are displayed as areas. |
| Edge color | `edgeColor:` | `-` | Draw the outlines of the boxes, the whiskers and the caps in this color. |
| Median color | `medianColor:` | `-` | Draw the medians in this color. |
| Flier color | `flierColor:` | `-` | Outline the fliers in this color. |
| Flier size | `flierSize:` | `6` | Set the size of the flier markers, in points. |
| Line width | `lineWidth:` | `1` | Set the width of the outlines and the medians, in points. |
| Whisker line width | `whiskerLineWidth:` | `1` | Set the width of the whiskers and the caps, in points. |
| Line style | `lineStyleDashdot, lineStyleDashed, lineStyleDotted, lineStyleSolid` | `#solid` | Draw the lines solid, with dashes, dots, or both. |
| Alpha | `alpha:` | `1` | Set the opacity of my patches, between 0 (transparent) and 1 (opaque, the default). |

### Display

Draw only the outline of the boxes, or fill them with their face color. Shown on `baseOutliers`.

| `displayedAsOutlines` | `displayedAsAreas` |
| --- | --- |
| ![outlines](images/MRBoxPlot-display-outlines.png) | ![areas](images/MRBoxPlot-display-areas.png) |

### Orientation

Stand the boxes up, or lay them along the x axis. Shown on `baseOutliers`.

| `beVertical` | `beHorizontal` |
| --- | --- |
| ![vertical](images/MRBoxPlot-orientation-vertical.png) | ![horizontal](images/MRBoxPlot-orientation-horizontal.png) |

### Summary

Draw a box and whiskers, or a box per letter value (fourths, eighths, sixteenths...) as seaborn's boxenplot. Shown on `baseOutliers`.

| `showWhiskers` | `showLetterValues` |
| --- | --- |
| ![whiskers](images/MRBoxPlot-summary-whiskers.png) | ![letterValues](images/MRBoxPlot-summary-letterValues.png) |

### Letter value depth

Draw this many letter values for every dataset, instead of a number growing with its size. Shown on `baseSeabornTitanicLetterValues`.

| `letterValueDepth: 2` | `letterValueDepth: 6` |
| --- | --- |
| ![2](images/MRBoxPlot-letterValueDepth-2.png) | ![6](images/MRBoxPlot-letterValueDepth-6.png) |

### Whiskers at interquartile ranges

Make the whiskers reach this many interquartile ranges beyond the quartiles; more values are fliers with less. Shown on `baseOutliers`.

| `whiskersAtInterquartileRanges: 0.75` | `whiskersAtInterquartileRanges: 3` |
| --- | --- |
| ![0.75](images/MRBoxPlot-whiskersAtInterquartileRanges-0.75.png) | ![3](images/MRBoxPlot-whiskersAtInterquartileRanges-3.png) |

### Notches

Narrow the boxes around their medians over the confidence interval of the median, or not. Shown on `baseOutliers`.

| `hideNotches` | `showNotches` |
| --- | --- |
| ![hidden](images/MRBoxPlot-notches-hidden.png) | ![shown](images/MRBoxPlot-notches-shown.png) |

### Fliers

Draw the values beyond the whiskers as markers, or not. Shown on `baseOutliers`.

| `showFliers` | `hideFliers` |
| --- | --- |
| ![shown](images/MRBoxPlot-fliers-shown.png) | ![hidden](images/MRBoxPlot-fliers-hidden.png) |

### Caps

Draw a cap at the end of each whisker, or not. Shown on `baseOutliers`.

| `showCaps` | `hideCaps` |
| --- | --- |
| ![shown](images/MRBoxPlot-caps-shown.png) | ![hidden](images/MRBoxPlot-caps-hidden.png) |

### Boxes

Draw the boxes, or only their whiskers, medians, means and fliers. Shown on `baseOutliers`.

| `showBoxes` | `hideBoxes` |
| --- | --- |
| ![shown](images/MRBoxPlot-boxes-shown.png) | ![hidden](images/MRBoxPlot-boxes-hidden.png) |

### Means

Draw the mean of each box, or not. Shown on `baseOutliers`.

| `hideMeans` | `showMeans` |
| --- | --- |
| ![hidden](images/MRBoxPlot-means-hidden.png) | ![shown](images/MRBoxPlot-means-shown.png) |

### Mean style

Draw the shown means as triangles, or as dashed lines across the boxes. Shown on `baseOutliers`.

| `meansAsMarkers` | `meansAsLines` |
| --- | --- |
| ![markers](images/MRBoxPlot-meanStyle-markers.png) | ![lines](images/MRBoxPlot-meanStyle-lines.png) |

### Widths

Set the width of the boxes, in data units. Shown on `baseOutliers`.

| `widths: 0.3` | `widths: 0.9` |
| --- | --- |
| ![0.3](images/MRBoxPlot-widths-0.3.png) | ![0.9](images/MRBoxPlot-widths-0.9.png) |

### Color

Draw the faces and the edges of the boxes in this color. Shown on `baseOutliers`.

| `color: Color black` |
| --- |
| ![black](images/MRBoxPlot-color-black.png) |

### Face color

Fill the boxes with this color, when they are displayed as areas. Shown on `baseOutliers`.

| `faceColor: Color gray` |
| --- |
| ![gray](images/MRBoxPlot-faceColor-gray.png) |

### Edge color

Draw the outlines of the boxes, the whiskers and the caps in this color. Shown on `baseOutliers`.

| `edgeColor: Color black` |
| --- |
| ![black](images/MRBoxPlot-edgeColor-black.png) |

### Median color

Draw the medians in this color. Shown on `baseOutliers`.

| `medianColor: Color red` |
| --- |
| ![red](images/MRBoxPlot-medianColor-red.png) |

### Flier color

Outline the fliers in this color. Shown on `baseOutliers`.

| `flierColor: Color red` |
| --- |
| ![red](images/MRBoxPlot-flierColor-red.png) |

### Flier size

Set the size of the flier markers, in points. Shown on `baseOutliers`.

| `flierSize: 3` | `flierSize: 10` |
| --- | --- |
| ![3](images/MRBoxPlot-flierSize-3.png) | ![10](images/MRBoxPlot-flierSize-10.png) |

### Line width

Set the width of the outlines and the medians, in points. Shown on `baseOutliers`.

| `lineWidth: 1` | `lineWidth: 3` |
| --- | --- |
| ![1](images/MRBoxPlot-lineWidth-1.png) | ![3](images/MRBoxPlot-lineWidth-3.png) |

### Whisker line width

Set the width of the whiskers and the caps, in points. Shown on `baseOutliers`.

| `whiskerLineWidth: 1` | `whiskerLineWidth: 3` |
| --- | --- |
| ![1](images/MRBoxPlot-whiskerLineWidth-1.png) | ![3](images/MRBoxPlot-whiskerLineWidth-3.png) |

### Line style

Draw the lines solid, with dashes, dots, or both. Shown on `baseOutliers`.

| `lineStyleSolid` | `lineStyleDashed` | `lineStyleDotted` | `lineStyleDashdot` |
| --- | --- | --- | --- |
| ![solid](images/MRBoxPlot-lineStyle-solid.png) | ![dashed](images/MRBoxPlot-lineStyle-dashed.png) | ![dotted](images/MRBoxPlot-lineStyle-dotted.png) | ![dashdot](images/MRBoxPlot-lineStyle-dashdot.png) |

### Alpha

Set the opacity of my patches, between 0 (transparent) and 1 (opaque, the default). Shown on `baseOutliers`.

| `alpha: 0.4` | `alpha: 1` |
| --- | --- |
| ![0.4](images/MRBoxPlot-alpha-0.4.png) | ![1](images/MRBoxPlot-alpha-1.png) |

## API

### instance creation (class side)

- `groups: someGroups labels: someStrings`: Answer one filled box plot per group of someGroups, dodged side by side at the positions 1, 2, 3, ... labeled someStrings: each group holds one collection of numbers per position. Add them all to a chart, which gives each the next color of its palette. As seaborn's hue.
- `values: aCollection`: Answer boxes of the data aCollection (a collection of numbers for one box, or one collection per box) at the positions 1, 2, 3, ...

### accessing

- `capWidths`
- `capWidths: aNumberOrCollection`: Set the width of the caps in data units (half the width of the boxes by default).
- `color: aColorOrCollection`: Set the face and the edge color of the boxes: one for all boxes or one per box.
- `dodgeCount`
- `dodgeIndex`
- `edgeColor`
- `edgeColor: aColorOrCollection`: Set the color of the outline of the boxes, of the whiskers and of the caps: one for all boxes or one per box (black by default).
- `faceColor`
- `faceColor: aColorOrCollection`: Set the color filling the boxes when they are displayed as areas: one for all boxes or one per box (the color of my chart's palette by default).
- `flierColor`
- `flierColor: aColor`: Set the color of the outline of the fliers (black by default).
- `flierFaceColor`
- `flierFaceColor: aColor`: Set the color filling the fliers (none by default).
- `flierMarker`
- `flierMarker: aMarker`: Set the marker of the fliers, such as MRMarker diamond; MRMarker circle by default.
- `flierSize`
- `flierSize: aNumberOfPoints`: Set the size of the flier markers, in points (6 by default).
- `isFilled`
- `isHorizontal`
- `isNotched`
- `letterValueDepthOf: aStatistics`: Answer the number of letter values drawn for the dataset of aStatistics.
- `lineStyle`
- `lineWidth`
- `lineWidth: aNumberOfPoints`: Set the width of the outlines of the boxes, of the medians and, unless whiskerLineWidth: says otherwise, of the whiskers and caps, in points (1 by default).
- `meanColor`
- `meanColor: aColor`: Set the color of the means (the third color of my chart's palette by default).
- `medianColor`
- `medianColor: aColor`: Set the color of the medians (the second color of my chart's palette by default).
- `parts`: Answer my patches by role: #boxes, #medians, #whiskers, #caps, #fliers and #means.
- `positionLabels`
- `positionLabels: someStrings`: Label my positions with someStrings, one per position, instead of their numbers.
- `positions`: Answer where the boxes are on the position axis: the given positions, or 1, 2, 3, ...
- `positions: aCollectionOfNumbers`: Set where the boxes are on the position axis, one per box (1, 2, 3, ... by default).
- `showsBoxes`
- `showsCaps`
- `showsFliers`
- `showsMeans`
- `showsMeansAsLines`
- `statistics`: Answer the statistics of each box (`MRBoxStatistics`).
- `values`
- `values: aCollection`: Set the data: a collection of numbers for one box, or one collection of numbers per box.
- `whiskerLineWidth`: Answer the width of the whiskers and caps, in points: the line width unless set.
- `whiskerLineWidth: aNumberOfPoints`: Set the width of the whiskers and caps, in points (the line width by default).
- `whiskers`
- `widths`: Answer the width of each box: the given ones, or 0.15 times the distance between the extreme positions, kept between 0.15 and 0.5.
- `widths: aNumberOrCollection`: Set the width of the boxes in data units, for all boxes or one per box.

### axes

- `legendEntries`: Answer my label with a rectangle painted as my first box.
- `managedTicksOn: anAxis`: Answer a tick at each of my positions on my position axis, labeled by my position labels, else by the position.
- `positionAxis`: Answer the axis along which my boxes are placed: #x for vertical boxes, #y for horizontal ones.
- `requiredValuesOn: anAxis`: Answer half a unit around my extreme positions on my position axis, so that even a single box looks right.
- `stickyValuesOn: anAxis`: Answer the values my required ones on my position axis: autoscaling adds no margin beyond them.

### configuring

- `automaticLetterValueDepth`: Draw for each dataset as many letter values as Tukey's rule gives for its size (about 8 values left in each tail), the default.
- `letterValueDepth: anInteger`: Draw anInteger letter values for every dataset, instead of a number depending on its size (see automaticLetterValueDepth).
- `showLetterValues`: Draw, instead of whiskers, a box per letter value of each dataset (Tukey's fourths, eighths, sixteenths...), each narrower and lighter than the one inside it, and as fliers the values beyond the last one: a letter-value plot (seaborn's boxenplot).
- `showWhiskers`: Draw a box and whiskers per dataset, the default.

### options

- `beHorizontal`: Lay the boxes along the x axis, their positions on the y axis.
- `beVertical`: Stand the boxes up, their positions on the x axis, the default.
- `displayedAsAreas`: Fill the boxes with their face color, the color of my chart's palette by default.
- `displayedAsOutlines`: Draw only the outline of the boxes, the default.
- `dodgedAt: anIndex among: aCount`: Make me the box plot anIndex of aCount drawn side by side at the same positions: each takes 1/aCount of the width, shifted so that the group is centered on the position. As seaborn's hue.
- `hideBoxes`: Draw only the whiskers, the caps, the medians, the means and the fliers.
- `hideCaps`: Draw the whiskers without caps.
- `hideFliers`: Draw no value beyond the whiskers.
- `hideMeans`: Draw no mean, the default.
- `hideNotches`: Draw straight boxes, the default.
- `meansAsLines`: Draw the shown means as dashed lines across the boxes.
- `meansAsMarkers`: Draw the shown means as triangles, the default.
- `showBoxes`: Draw the boxes, the default.
- `showCaps`: Draw a cap at the end of each whisker, the default.
- `showFliers`: Draw the values beyond the whiskers as markers, the default.
- `showMeans`: Draw the mean of each box, as a marker or a line (see `meansAsLines`).
- `showNotches`: Narrow the boxes around their medians, over the confidence interval of the median.
- `whiskersAtExtrema`: Make the whiskers reach the smallest and largest values: no value is a flier.
- `whiskersAtInterquartileRanges: aNumber`: Make the whiskers reach aNumber interquartile ranges beyond the quartiles (1.5 by default, Tukey).
- `whiskersAtPercentiles: aLowPercentile to: aHighPercentile`: Make the whiskers reach two percentiles of the values, between 0 and 100.

### testing

- `showsLetterValues`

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
