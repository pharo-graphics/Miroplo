# MRScatterPlot

I am a scatter plot of a `MRChart`. I show one `MRMarkerPatch` per point, whose `MRMarker`, size and color may vary from point to point: the numbers given by `colorValues:` are mapped to colors through a color map.

## Examples

```
MRScatterPlot exampleScatter.
MRScatterPlot exampleScatterWithLegend.
MRScatterPlot exampleMarkers.
MRScatterPlot exampleInteraction.
MRScatterPlot exampleColoredPoints
```

## Design Rationale

- I speak the marker vocabulary of `MRLine`: `marker:`, `markerSize:` (in points, 6 by default), `markerEdgeColor:` (the face color by default), `markerEdgeWidth:`, and `hideMarkerEdges`. My colors are `color:` for every point, `colors:` for one per point, or `colorValues:`, numbers mapped through `colorMap:` between `colorValuesFrom:to:`.
- Each setting given for every point has a plural form for one value per point (`markerSizes:`, `colors:`, `markerEdgeColors:`, `markerEdgeWidths:`), so that no message has to guess whether its argument is one value or several; the plural forms check that they get one value per point.
- My results are `offsets` and `patches`.
- `texts:` writes a text next to each point, at the `textPosition:` (`#topCenter` by default), as `MRLine` does: a `MRPointLabel` per point, given to the chart as my `annotations`.
- Alpha applies to the faces and to the edges, and an unfilled marker ('+', 'x', an asterisk) is drawn with the face color.
- Color values are mapped to colors by a `MRColorScale`: placed between the ends given by `colorValuesFrom:to:` (their smallest and largest by default), clipped, then mapped by the color map, a `MRInterpolatedPalette` (`MRInterpolatedPalette class>>viridis` by default) or a block.

## Usage

1. `MRScatterPlot class>>xValues:yValues:` or `MRScatterPlot class>>points:` creates me, and `MRChart>>addPlotter:` adds me to a chart, as `MRScatterPlot class>>exampleScatterWithLegend` does with three scatters (see `MRPlotter`).
2. `MRChart>>addColorBarFor:` tells my color values with a `MRColorBar`.
3. My patches answer their `index`, `dataPoint`, `area` and `amount` (the color value), which interaction handlers given to `whenPatch:do:` use.

## Implementation Notes

- My patches cover only their point in data coordinates, so autoscaling ignores the size of the markers.
- Not supported yet: normalizations other than linear, non-finite and masked values, and legend entries built from the sizes or colors.

## Invariants and Assumptions

- x and y have the same size; `xValues:yValues:` raises an error otherwise.

## Base examples

### baseBodySizes

The height (cm) and weight (kg) of ten people, one point each.

![baseBodySizes](images/MRScatterPlot-baseBodySizes.png)

```smalltalk
| plot chart |
plot := MRScatterPlot xValues: #( 152 158 163 165 170 172 175 178 183 188 ) yValues: #( 48 55 59 62 66 70 72 77 82 90 ).
chart := MRChart new.
chart addPlotter: plot.
chart
```

### baseColorValues

Eight points colored by a number through the viridis color map, growing in size.

![baseColorValues](images/MRScatterPlot-baseColorValues.png)

```smalltalk
| plot chart |
plot := (MRScatterPlot points: {
	   (1 @ 2).
	   (2 @ 4).
	   (3 @ 3).
	   (4 @ 5).
	   (5 @ 1).
	   (6 @ 4).
	   (7 @ 6).
	   (8 @ 3) })
	  colorValues: #( 1 2 3 4 5 6 7 8 );
	  markerSizes: #( 6 8 10 12 14 16 18 20 );
	  yourself.
chart := MRChart new.
chart addPlotter: plot.
chart
```

### baseConnectedScatter

Plotly (Python) Connected Scatterplots: the trajectory of Botswana and Canada from 1952 to 2007 through life expectancy and GDP per capita (gapminder). Each country is a line joining its points in the order of the years, and a scatter plot of the same points in the same color, each named with its year at its bottom right; only the lines are in the legend, at the lower right where it hides no point. MRLinePlotlyExamples class>>basePlotlyConnectedScatter draws it with lines only.

![baseConnectedScatter](images/MRScatterPlot-baseConnectedScatter.png)

```smalltalk
| years botswana canada chart |
years := (1952 to: 2007 by: 5) collect: [ :each | each printString ].
botswana := MRPalette default colorAt: 1.
canada := MRPalette default colorAt: 2.
chart := MRChart new
	addPlotter: ((MRLine
		  xValues: #( 47.622 49.618 51.52 53.298 56.024 59.319 61.484 63.622 62.745 52.556 46.634 50.728 )
		  yValues: #( 851.2411407 918.2325349 983.6539764 1214.709294 2263.611114 3214.857818 4551.14215 6205.88385 7954.111645 8647.142313 11003.60508 12569.85177 ))
		label: 'Botswana';
		color: botswana;
		yourself);
	addPlotter: ((MRScatterPlot
		  xValues: #( 47.622 49.618 51.52 53.298 56.024 59.319 61.484 63.622 62.745 52.556 46.634 50.728 )
		  yValues: #( 851.2411407 918.2325349 983.6539764 1214.709294 2263.611114 3214.857818 4551.14215 6205.88385 7954.111645 8647.142313 11003.60508 12569.85177 ))
		color: botswana;
		texts: years;
		textPosition: #bottomRight;
		yourself);
	addPlotter: ((MRLine
		  xValues: #( 68.75 69.96 71.3 72.13 72.88 74.21 75.76 76.86 77.95 78.61 79.77 80.653 )
		  yValues: #( 11367.16112 12489.95006 13462.48555 16076.58803 18970.57086 22090.88306 22898.79214 26626.51503 26342.88426 28954.92589 33328.96507 36319.23501 ))
		label: 'Canada';
		color: canada;
		yourself);
	addPlotter: ((MRScatterPlot
		  xValues: #( 68.75 69.96 71.3 72.13 72.88 74.21 75.76 76.86 77.95 78.61 79.77 80.653 )
		  yValues: #( 11367.16112 12489.95006 13462.48555 16076.58803 18970.57086 22090.88306 22898.79214 26626.51503 26342.88426 28954.92589 33328.96507 36319.23501 ))
		color: canada;
		texts: years;
		textPosition: #bottomRight;
		yourself);
	xLabel: 'lifeExp';
	yLabel: 'gdpPercap';
	legend;
	legendLocation: #lowerRight;
	yourself.
chart
```

### basePlanets

The six planets known since antiquity: their mean distance from the Sun (astronomical units, on a log scale, so the inner planets do not crowd) and their diameter (Earth = 1), each point named right of it.

![basePlanets](images/MRScatterPlot-basePlanets.png)

```smalltalk
| chart |
chart := MRChart new
	  addPlotter: ((MRScatterPlot xValues: #( 0.39 0.72 1.0 1.52 5.2 9.54 ) yValues: #( 0.38 0.95 1.0 0.53 11.21 9.45 ))
		   texts: #( 'Mercury' 'Venus' 'Earth' 'Mars' 'Jupiter' 'Saturn' );
		   textPosition: #middleRight;
		   yourself);
	  xScale: #log;
	  xLimits: #( 0.3 30 );
	  xLabel: 'distance from the Sun (AU)';
	  yLabel: 'diameter (Earth = 1)';
	  yourself.
chart
```

### baseThreeGroups

The petal length and width (cm) of five irises of three species, a scatter per species, with a legend.

![baseThreeGroups](images/MRScatterPlot-baseThreeGroups.png)

```smalltalk
| chart |
chart := MRChart new
	  addPlotter: ((MRScatterPlot xValues: #( 1.4 1.3 1.5 1.7 1.4 ) yValues: #( 0.2 0.2 0.2 0.4 0.3 ))
		   label: 'setosa';
		   yourself);
	  addPlotter: ((MRScatterPlot xValues: #( 4.7 4.5 4.9 4.0 4.6 ) yValues: #( 1.4 1.5 1.5 1.3 1.5 ))
		   label: 'versicolor';
		   yourself);
	  addPlotter: ((MRScatterPlot xValues: #( 6.0 5.1 5.9 5.6 5.8 ) yValues: #( 2.5 1.9 2.1 1.8 2.2 ))
		   label: 'virginica';
		   yourself);
	  xLabel: 'petal length (cm)';
	  yLabel: 'petal width (cm)';
	  legend;
	  legendLocation: #upperLeft;
	  yourself.
chart
```

## Parameters of MRScatterPlot

| Parameter | Message | Default | Help |
| --- | --- | --- | --- |
| Marker | `marker:` | `MRMarker circle` | Draw each point as a circle, a square, a triangle or a diamond. |
| Marker size | `markerSize:` | `6` | Set the size of the markers, in points. |
| Color | `color:` | `-` | Draw every point in this color. Without it, the points take the next color of the palette of their chart. |
| Marker edge color | `markerEdgeColor:` | `-` | Draw the edges of the markers in another color than their faces. |
| Marker edge width | `markerEdgeWidth:` | `1.5` | Set the width of the edges of the markers, in points; 0 draws none. |
| Text position | `textPosition:` | `#topCenter` | Write the texts of the points above, below or level with them, and left of them, right of them or centered on them. |
| Alpha | `alpha:` | `1` | Set the opacity of my patches, between 0 (transparent) and 1 (opaque, the default). |

### Marker

Draw each point as a circle, a square, a triangle or a diamond. Shown on `baseBodySizes`.

| `marker: MRMarker circle` | `marker: MRMarker square` | `marker: MRMarker triangleUp` | `marker: MRMarker diamond` |
| --- | --- | --- | --- |
| ![circle](images/MRScatterPlot-marker-circle.png) | ![square](images/MRScatterPlot-marker-square.png) | ![triangleUp](images/MRScatterPlot-marker-triangleUp.png) | ![diamond](images/MRScatterPlot-marker-diamond.png) |

### Marker size

Set the size of the markers, in points. Shown on `baseBodySizes`.

| `markerSize: 6` | `markerSize: 12` |
| --- | --- |
| ![6](images/MRScatterPlot-markerSize-6.png) | ![12](images/MRScatterPlot-markerSize-12.png) |

### Color

Draw every point in this color. Without it, the points take the next color of the palette of their chart. Shown on `baseBodySizes`.

| `color: Color orange` | `color: Color gray` |
| --- | --- |
| ![orange](images/MRScatterPlot-color-orange.png) | ![gray](images/MRScatterPlot-color-gray.png) |

### Marker edge color

Draw the edges of the markers in another color than their faces. Shown on `baseBodySizes`.

| `markerEdgeColor: Color black` |
| --- |
| ![black](images/MRScatterPlot-markerEdgeColor-black.png) |

### Marker edge width

Set the width of the edges of the markers, in points; 0 draws none. Shown on `baseBodySizes`.

| `markerEdgeWidth: 0` | `markerEdgeWidth: 3` |
| --- | --- |
| ![0](images/MRScatterPlot-markerEdgeWidth-0.png) | ![3](images/MRScatterPlot-markerEdgeWidth-3.png) |

### Text position

Write the texts of the points above, below or level with them, and left of them, right of them or centered on them. Shown on `basePlanets`.

| `textPosition: #topLeft` | `textPosition: #topCenter` | `textPosition: #topRight` | `textPosition: #middleLeft` | `textPosition: #middleCenter` | `textPosition: #middleRight` | `textPosition: #bottomLeft` | `textPosition: #bottomCenter` | `textPosition: #bottomRight` |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| ![topLeft](images/MRScatterPlot-textPosition-topLeft.png) | ![topCenter](images/MRScatterPlot-textPosition-topCenter.png) | ![topRight](images/MRScatterPlot-textPosition-topRight.png) | ![middleLeft](images/MRScatterPlot-textPosition-middleLeft.png) | ![middleCenter](images/MRScatterPlot-textPosition-middleCenter.png) | ![middleRight](images/MRScatterPlot-textPosition-middleRight.png) | ![bottomLeft](images/MRScatterPlot-textPosition-bottomLeft.png) | ![bottomCenter](images/MRScatterPlot-textPosition-bottomCenter.png) | ![bottomRight](images/MRScatterPlot-textPosition-bottomRight.png) |

### Alpha

Set the opacity of my patches, between 0 (transparent) and 1 (opaque, the default). Shown on `baseBodySizes`.

| `alpha: 0.4` | `alpha: 1` |
| --- | --- |
| ![0.4](images/MRScatterPlot-alpha-0.4.png) | ![1](images/MRScatterPlot-alpha-1.png) |

## API

### accessing (class side)

- `defaultMarkerSize`: Answer the size of a marker in points when none is given.

### instance creation (class side)

- `points: aCollectionOfPoints`: Answer a scatter plot of aCollectionOfPoints, such as { 1 @ 2. 3 @ 4 }.
- `xValues: aCollectionOfNumbers yValues: anotherCollectionOfNumbers`: Answer a scatter plot of the points given by their x values, aCollectionOfNumbers, and their y values, anotherCollectionOfNumbers, of the same size.

### accessing

- `annotations`: Answer the label of each of my points when I was given texts.

### accessing - options

- `color: aColor`: Draw every point in aColor, instead of the color my chart gives me from its palette.
- `colorMap: aPaletteOrBlock`: Set what maps my color values to colors: a `MRInterpolatedPalette`, or a block from a fraction between 0 and 1 to a color.
- `colorValues: aCollectionOfNumbers`: Color each point by its number, one per point, mapped through my color map; a color bar of my chart can tell them (`MRChart>>addColorBarFor:`).
- `colorValuesFrom: aNumber to: anotherNumber`: Map aNumber to the start of my color map and anotherNumber to its end; numbers beyond them are clipped. By default, the smallest and largest color values.
- `colors: aCollectionOfColors`: Draw each point in its own color, one per point.
- `marker: aMarker`: Set the marker of all points, such as MRMarker circle.
- `markerEdgeColor: aColor`: Draw the edge of every marker in aColor. By default the edge has the color of its face.
- `markerEdgeColors: aCollectionOfColors`: Draw the edge of each marker in its own color, one per point.
- `markerEdgeWidth: aNumber`: Set the width of the edge of every marker, in points (1.5 by default).
- `markerEdgeWidths: aCollectionOfNumbers`: Set the width of the edge of each marker, in points, one per point.
- `markerSize: aNumber`: Set the size of every marker, in points (6 by default).
- `markerSizes: aCollectionOfNumbers`: Set the size of each marker, in points, one per point.

### accessing - results

- `offsets`: Answer the points shown, in data coordinates.

### accessing - texts

- `textPosition: aSymbol`: Write my texts at this position around their point: #topLeft, #topCenter (by default), #topRight, #middleLeft, #middleCenter, #middleRight, #bottomLeft, #bottomCenter or #bottomRight (Plotly's textposition).
- `texts: aCollectionOfStrings`: Write these texts next to my points, one per point, at my text position (Plotly's text).

### axes

- `colorScale`: Answer what maps my color values to colors.
- `legendEntries`: Answer my label with a marker of my first point.
- `showsNumbersByColors`: Answer whether my points are colored by numbers (see colorValues:).

### options

- `hideMarkerEdges`: Draw the markers without edges.

## API inherited from MRPlotter

### testing (class side)

- `readsTables`: Answer whether I can be built from a table of the user's data (table:), as the studio needs for its data pane.

### accessing

- `alpha`: Answer the opacity of my patches, from 0 to 1.
- `annotations`: Answer the elements I show over my patches, such as the labels of bars, placed by the plot area after them.
- `chart`
- `chart: aChart`
- `patches`: Answer the patches I currently draw.

### accessing - style

- `alpha: aNumberOrNil`: Set the opacity of my patches, between 0 and 1 (nil for opaque).
- `label: aStringOrCollection`: Set the label shown in the legend: one string, or one per dataset for a histogram of several datasets.

### axes

- `allPatches`: Answer all my patches, as a flat collection.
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

### interaction

- `whenPatch: anEventClass do: aBlock`: Evaluate aBlock with the event and the patch each time one of my patches receives an event of anEventClass. The handler is kept when my patches are rebuilt.

### testing

- `isBelowGrid`: Answer whether the grid of my chart is drawn over my patches. By default it is not: the grid stays behind the plot.
- `isChart`: Answer false: I am a plotter, drawn inside a chart.
