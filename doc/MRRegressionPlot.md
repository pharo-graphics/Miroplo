# MRRegressionPlot

I am a regression plot of a `MRChart`: points, the polynomial fitted to them by least squares, and the confidence band of that curve, as seaborn's regplot. I show a trend and how sure the data make it.

## Examples

```
MRRegressionPlotSeabornExamples exampleAnscombe.
MRRegressionPlotSeabornExamples examplePenguins
```

## Design Rationale

- One plotter draws the points, the band and the curve, in that order and in one color, so that several regressions on one chart (one per group, as seaborn's hue) take one color of the palette each and one legend entry (`label:`).
- The fit is a `MRPolynomialFit` of degree `order:` (1, a line, by default). The band is analytic: the fitted value plus or minus the t quantile (`criticalValue`) times the standard error of the fitted mean. Seaborn bootstraps it instead; the analytic band is close, does not change from one drawing to the next, and costs nothing.
- The t quantile comes from the normal quantile (`normalQuantile:`, a rational approximation) by its Cornish-Fisher expansion: within a few percent from 3 degrees of freedom, exact enough for a band.
- The curve covers the range of the data (`truncate`, the default) or the whole x axis (`extendToLimits`). The x limits are only known once the chart has autoscaled, from the data among others: the extended curve and band are `MRFittedCurvePatch`es, sampled over the limits when the plot area measures them, while autoscaling sees only the data range.
- Booleans are set by message pairs: `showBand` / `hideBand`, `showPoints` / `hidePoints`, `truncate` / `extendToLimits`.

## Usage

1. `MRRegressionPlot class>>xValues:yValues:` creates me; `MRChart>>addPlotter:` shows me.
2. Each setting refits and rebuilds my patches; `fit` answers the polynomial, `hasFit` tells whether there were enough points for one.

## Base examples

### baseAnscombeFirst

The first dataset of Anscombe's quartet, its fitted line and its 95% confidence band.

![baseAnscombeFirst](images/MRRegressionPlot-baseAnscombeFirst.png)

```smalltalk
| plot chart |
plot := MRRegressionPlot instanceAnscombeFirst.
chart := MRChart new.
chart addPlotter: plot.
chart
```

### baseSeabornAnscombeQuadratic

The second dataset of Anscombe's quartet fitted by a parabola, which the line misses: seaborn's lmplot of the dataset II with order=2.

![baseSeabornAnscombeQuadratic](images/MRRegressionPlotSeabornExamples-baseSeabornAnscombeQuadratic.png)

```smalltalk
| dataset chart |
dataset := MRRegressionPlotSeabornExamples anscombe second.
chart := MRChart new
	  addPlotter: ((MRRegressionPlot xValues: dataset key yValues: dataset value)
		   order: 2;
		   markerSize: 8;
		   yourself);
	  xLabel: 'x';
	  yLabel: 'y';
	  yourself.
chart
```

### baseSeabornPenguins

The bill depth against the bill length of all the penguins, with the fitted line and its 95% band: seaborn's regplot(data=penguins, x='bill_length_mm', y='bill_depth_mm').

![baseSeabornPenguins](images/MRRegressionPlotSeabornExamples-baseSeabornPenguins.png)

```smalltalk
| chart |
chart := MRRegressionPlotSeabornExamples penguinChartOf:
	  { (MRRegressionPlot
		   xValues: MRHexbinPlotSeabornExamples penguinBillLengths
		   yValues: MRHexbinPlotSeabornExamples penguinBillDepths) }.
chart
```

### baseSeabornPenguinsBySpecies

One fit per species: seaborn's lmplot(data=penguins, x='bill_length_mm', y='bill_depth_mm', hue='species'). Within each species deeper bills go with longer ones, though over all the penguins the line goes down: Simpson's paradox.

![baseSeabornPenguinsBySpecies](images/MRRegressionPlotSeabornExamples-baseSeabornPenguinsBySpecies.png)

```smalltalk
| chart |
chart := (MRRegressionPlotSeabornExamples penguinChartOf: (MRRegressionPlotSeabornExamples penguinSpecies collect: [ :each | MRRegressionPlotSeabornExamples regressionOf: each ]))
	  legend;
	  yourself.
chart
```

## Parameters of MRRegressionPlot

| Parameter | Message | Default | Help |
| --- | --- | --- | --- |
| Order | `order:` | `1` | Fit a polynomial of this degree: 1 is a line. |
| Band | `hideBand, showBand` | `#shown` | Draw the confidence band of the fitted curve, or the curve alone. |
| Confidence | `confidence:` | `0.95` | Set the confidence of the band. |
| Points | `hidePoints, showPoints` | `#shown` | Draw the points under the curve, or the curve alone. |
| Extent | `extendToLimits, truncate` | `#truncated` | Draw the curve over the range of the data, or over the whole x axis. |
| Color | `color:` | `-` | Draw the points, the curve and the band in this color. |
| Marker size | `markerSize:` | `5` | Set the size of the markers of the points, in points. |
| Line width | `lineWidth:` | `1.5` | Set the width of the fitted curve, in points. |
| Band alpha | `bandAlpha:` | `0.15` | Set the opacity of the confidence band. |
| Alpha | `alpha:` | `1` | Set the opacity of my patches, between 0 (transparent) and 1 (opaque, the default). |

### Order

Fit a polynomial of this degree: 1 is a line. Shown on `baseAnscombeFirst`.

| `order: 2` | `order: 3` |
| --- | --- |
| ![2](images/MRRegressionPlot-order-2.png) | ![3](images/MRRegressionPlot-order-3.png) |

### Band

Draw the confidence band of the fitted curve, or the curve alone. Shown on `baseAnscombeFirst`.

| `showBand` | `hideBand` |
| --- | --- |
| ![shown](images/MRRegressionPlot-band-shown.png) | ![hidden](images/MRRegressionPlot-band-hidden.png) |

### Confidence

Set the confidence of the band. Shown on `baseAnscombeFirst`.

| `confidence: 0.68` | `confidence: 0.99` |
| --- | --- |
| ![0.68](images/MRRegressionPlot-confidence-0.68.png) | ![0.99](images/MRRegressionPlot-confidence-0.99.png) |

### Points

Draw the points under the curve, or the curve alone. Shown on `baseAnscombeFirst`.

| `showPoints` | `hidePoints` |
| --- | --- |
| ![shown](images/MRRegressionPlot-points-shown.png) | ![hidden](images/MRRegressionPlot-points-hidden.png) |

### Extent

Draw the curve over the range of the data, or over the whole x axis. Shown on `baseAnscombeFirst`.

| `truncate` | `extendToLimits` |
| --- | --- |
| ![truncated](images/MRRegressionPlot-extent-truncated.png) | ![extended](images/MRRegressionPlot-extent-extended.png) |

### Color

Draw the points, the curve and the band in this color. Shown on `baseAnscombeFirst`.

| `color: Color black` |
| --- |
| ![black](images/MRRegressionPlot-color-black.png) |

### Marker size

Set the size of the markers of the points, in points. Shown on `baseAnscombeFirst`.

| `markerSize: 10` |
| --- |
| ![10](images/MRRegressionPlot-markerSize-10.png) |

### Line width

Set the width of the fitted curve, in points. Shown on `baseAnscombeFirst`.

| `lineWidth: 3` |
| --- |
| ![3](images/MRRegressionPlot-lineWidth-3.png) |

### Band alpha

Set the opacity of the confidence band. Shown on `baseAnscombeFirst`.

| `bandAlpha: 0.4` |
| --- |
| ![0.4](images/MRRegressionPlot-bandAlpha-0.4.png) |

### Alpha

Set the opacity of my patches, between 0 (transparent) and 1 (opaque, the default). Shown on `baseAnscombeFirst`.

| `alpha: 0.4` | `alpha: 1` |
| --- | --- |
| ![0.4](images/MRRegressionPlot-alpha-0.4.png) | ![1](images/MRRegressionPlot-alpha-1.png) |

## API

### composites (class side)

- `canBeDisplayedIn: aCompositeClass`: Answer true for a composite showing pairs of values, such as `MRJointPlot`: I show points (x, y).

### computing (class side)

- `normalQuantile: aProbability`: Answer the quantile of the standard normal distribution at aProbability, between 0 and 1 excluded, by the rational approximation 26.2.23 of Abramowitz and Stegun (error below 5e-4).

### instance creation (class side)

- `xValues: someXs yValues: someYs`: Answer a regression plot of the points, one y value per x value.

### accessing - data

- `fit`: Answer the polynomial fitted to my points, a MRPolynomialFit.
- `xValues`
- `xValues: someXs yValues: someYs`: Set the points I fit, one y value per x value.
- `yValues`

### accessing - style

- `bandAlpha`
- `bandAlpha: aFraction`: Set the opacity of the confidence band (0.15 by default).
- `color`: Answer my color, or the one my chart gave me.
- `color: aColor`: Draw the points, the curve and the band in aColor.
- `lineWidth`
- `lineWidth: aNumberOfPoints`: Set the width of the fitted curve, in points (1.5 by default).
- `marker`
- `marker: aMarker`: Draw the points with aMarker, a circle by default.
- `markerSize`
- `markerSize: aNumberOfPoints`: Set the size of the markers of the points, in points (5 by default).

### axes

- `legendEntries`: Answer my label and a marker on a line of my color, when I have a label.

### composites

- `colorOfPoints`: Answer my color.
- `pairsOfValues`: Answer my x values and my y values, for the marginal plots of a composite chart.

### computing

- `bandFrom: aLow to: aHigh`: Answer the vertices of the confidence band between aLow and aHigh: its upper side, then its lower side back.
- `criticalValue`: Answer the quantile of the t distribution of the residual degrees of freedom for my confidence, by its Cornish-Fisher expansion from the normal quantile: the half width of the band in standard errors.
- `curveFrom: aLow to: aHigh`: Answer the vertices of the fitted curve between aLow and aHigh.
- `curveXsFrom: aLow to: aHigh`: Answer the x values at which the fitted curve is sampled between aLow and aHigh.

### options

- `confidence`
- `confidence: aFraction`: Set the confidence of the band around the fitted curve, 0.95 by default (seaborn's ci=95).
- `extendToLimits`: Draw the fitted curve over the whole x axis of my chart, as seaborn's truncate=False.
- `hideBand`: Draw the fitted curve alone, without its confidence band (seaborn's ci=None).
- `hidePoints`: Draw the fitted curve without the points (seaborn's scatter=False).
- `order`
- `order: anInteger`: Fit a polynomial of degree anInteger, 1 (a line) by default, as seaborn's order.
- `showBand`: Draw the confidence band of the fitted curve, the default.
- `showPoints`: Draw the points under the fitted curve, the default.
- `truncate`: Draw the fitted curve over the range of the x values, the default (seaborn's truncate=True).

### testing

- `hasFit`: Answer whether I have enough points to fit my polynomial and give it a confidence band: more than its number of coefficients.
- `isTruncated`
- `showsBand`
- `showsPoints`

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
