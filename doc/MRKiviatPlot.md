# MRKiviatPlot

I am the plotter of a `MRKiviat`: I hold its rows (`MRKiviatRow`), each a polygon with a corner on each axis, and draw them.

## Examples

```
MRKiviat exampleRestaurants.
MRKiviat exampleCars
```

## Design Rationale

- The work is split as for the other charts: my kiviat owns the coordinate system (its axes, their limits and scales, the rings, the frame) and I own the data drawn in it. A kiviat holds one plotter, me, so that the Studio and the documentation see a kiviat as they see any chart: the kiviat at the chart level, me at the plot level, and my rows as my parts, as the series of a `MRBarPlot`.
- My rows take the colors of their places in the palette of my kiviat, and my alpha (0.25 by default) for their fill, so that the rows below stay visible.

## Usage

1. `MRKiviat>>addRow:` creates me on its first row, and adds me to itself; `MRKiviat>>addKiviatPlot:` adds one built elsewhere.
2. `addRow:` creates a row and answers it, to be configured.
3. At each rebuild my kiviat computes the limits of its axes from my values, then asks me to `place` my rows on them.

## Base examples

### baseCars

Two cars on five axes, each with its own limits: the price axis runs from expensive at the center to cheap at the edge, with its ticks in thousands, and the production is on a log scale.

![baseCars](images/MRKiviatPlot-baseCars.png)

```smalltalk
| kiviat chart |
kiviat := MRKiviat new.
kiviat
	axisNames: #( 'Speed (km/h)' 'Price' 'Produced' 'Seats' 'Trunk (l)' );
	title: 'Cars'.
(kiviat axisNamed: 'Speed (km/h)') limits: #( 100 250 ).
(kiviat axisNamed: 'Price')
	limits: #( 60000 10000 );
	tickFormatter: [ :each | (each / 1000) printString , ' k' ].
(kiviat axisNamed: 'Produced')
	logScale;
	limits: #( 1 100000 ).
(kiviat axisNamed: 'Seats') limits: #( 0 10 ).
(kiviat axisNamed: 'Trunk (l)') limits: #( 0 1000 ).
#( 'City' 'Family' )
	with: (kiviat addRows: #( #( 140 15000 80000 4 250 ) #( 210 42000 3000 7 800 ) ))
	do: [ :label :row | row label: label ].
chart := kiviat
	  legend;
	  yourself.
chart
```

### baseChemistry

Five factors and their shares in nine chemicals: spiky rows, most values near 0, on a shaded circular frame as in Roassal.

![baseChemistry](images/MRKiviatPlot-baseChemistry.png)

```smalltalk
| kiviat chart |
kiviat := MRKiviat new.
MRKiviat showShadedFactors: MRKiviat factorProfiles first value in: kiviat.
chart := kiviat
	  title: 'Basecase';
	  legend;
	  yourself.
chart
```

### baseRestaurants

Three restaurants rated from 1 to 5, as outlines with dots, in a circular kiviat.

![baseRestaurants](images/MRKiviatPlot-baseRestaurants.png)

```smalltalk
| kiviat chart |
kiviat := MRKiviat new.
kiviat
	axisNames: #( 'Food Quality' 'Food Variety' 'Service Quality' 'Ambience' 'Affordability' );
	beCircular;
	limits: #( 0 5 ).
#( 'Restaurant A' 'Restaurant B' 'Restaurant C' )
	with: (kiviat addRows: #( #( 4 4 5 4 3 ) #( 5 5 4 5 2 ) #( 3 4 5 3 5 ) ))
	do: [ :label :row |
		row
			label: label;
			displayedAsOutlines;
			showMarkers ].
chart := kiviat
	  legend;
	  yourself.
chart
```

### baseShadedRestaurants

The restaurants on a shaded frame, as Roassal draws its kiviats: a pale background color, white rings and spokes, no edge.

![baseShadedRestaurants](images/MRKiviatPlot-baseShadedRestaurants.png)

```smalltalk
| kiviat chart |
kiviat := MRKiviat new.
kiviat
	axisNames: #( 'Food Quality' 'Food Variety' 'Service Quality' 'Ambience' 'Affordability' );
	beCircular;
	limits: #( 0 5 );
	backgroundColor: (Color r: 0.89 g: 0.91 b: 0.96);
	gridColor: Color white;
	hideFrame.
#( 'Restaurant A' 'Restaurant B' 'Restaurant C' )
	with: (kiviat addRows: #( #( 4 4 5 4 3 ) #( 5 5 4 5 2 ) #( 3 4 5 3 5 ) ))
	do: [ :label :row |
		row
			label: label;
			displayedAsOutlines;
			showMarkers ].
chart := kiviat
	  legend;
	  yourself.
chart
```

### baseTwoProfiles

Two profiles on six skills, filled, on the same scale from 0 to 10.

![baseTwoProfiles](images/MRKiviatPlot-baseTwoProfiles.png)

```smalltalk
| kiviat chart |
kiviat := MRKiviat new.
kiviat
	axisNames: #( 'Speed' 'Strength' 'Stamina' 'Agility' 'Technique' 'Vision' );
	limits: #( 0 10 ).
(kiviat addRow: #( 8 4 6 9 7 5 )) label: 'Winger'.
(kiviat addRow: #( 5 9 8 4 6 7 )) label: 'Defender'.
chart := kiviat
	  legend;
	  yourself.
chart
```

## Parameters of MRKiviatPlot

| Parameter | Message | Default | Help |
| --- | --- | --- | --- |
| Alpha | `alpha:` | `1` | Set the opacity of my patches, between 0 (transparent) and 1 (opaque, the default). |

### Alpha

Set the opacity of my patches, between 0 (transparent) and 1 (opaque, the default). Shown on `baseCars`.

| `alpha: 0.4` | `alpha: 1` |
| --- | --- |
| ![0.4](images/MRKiviatPlot-alpha-0.4.png) | ![1](images/MRKiviatPlot-alpha-1.png) |

## Parameters of MRKiviatRow (shown on the first one)

| Parameter | Message | Default | Help |
| --- | --- | --- | --- |
| Display | `displayedAsAreas, displayedAsOutlines` | `#areas` | Fill the polygon of the row with its color made transparent, or draw only its outline. |
| Markers | `hideMarkers, showMarkers` | `#hidden` | Show a dot on each value of the row, or not. |
| Marker size | `markerSize:` | `6` | Set the diameter of the dots, in points. |
| Color | `color:` | `-` | Draw the outline, the dots and the fill of the row in this color. |
| Line width | `lineWidth:` | `1.5` | Set the width of the outline, in points. |
| Line style | `lineStyleDashdot, lineStyleDashed, lineStyleDotted, lineStyleSolid` | `#solid` | Draw the outline solid, with dashes, dots, or both. |
| Alpha | `alpha:` | `-` | Set the opacity of the fill of the row; without it, the row takes the one of its plot. |

### Display

Fill the polygon of the row with its color made transparent, or draw only its outline. Shown on `baseCars`.

| `displayedAsAreas` | `displayedAsOutlines` |
| --- | --- |
| ![areas](images/MRKiviatRow-display-areas.png) | ![outlines](images/MRKiviatRow-display-outlines.png) |

### Markers

Show a dot on each value of the row, or not. Shown on `baseCars`.

| `hideMarkers` | `showMarkers` |
| --- | --- |
| ![hidden](images/MRKiviatRow-markers-hidden.png) | ![shown](images/MRKiviatRow-markers-shown.png) |

### Marker size

Set the diameter of the dots, in points. Shown on `baseCars`.

| `markerSize: 10` |
| --- |
| ![10](images/MRKiviatRow-markerSize-10.png) |

### Color

Draw the outline, the dots and the fill of the row in this color. Shown on `baseCars`.

| `color: Color red` |
| --- |
| ![red](images/MRKiviatRow-color-red.png) |

### Line width

Set the width of the outline, in points. Shown on `baseCars`.

| `lineWidth: 4` |
| --- |
| ![4](images/MRKiviatRow-lineWidth-4.png) |

### Line style

Draw the outline solid, with dashes, dots, or both. Shown on `baseCars`.

| `lineStyleSolid` | `lineStyleDashed` | `lineStyleDotted` | `lineStyleDashdot` |
| --- | --- | --- | --- |
| ![solid](images/MRKiviatRow-lineStyle-solid.png) | ![dashed](images/MRKiviatRow-lineStyle-dashed.png) | ![dotted](images/MRKiviatRow-lineStyle-dotted.png) | ![dashdot](images/MRKiviatRow-lineStyle-dashdot.png) |

### Alpha

Set the opacity of the fill of the row; without it, the row takes the one of its plot. Shown on `baseCars`.

| `alpha: 1` |
| --- |
| ![1](images/MRKiviatRow-alpha-1.png) |

## API

### accessing

- `colorCount`: Answer one color of the palette per row.
- `defaultColorAt: anIndex`: Answer the color my kiviat gave to my row at anIndex, or the one of that place in its palette for a row added later.
- `describedParts`: Answer my rows, each with parameters of its own.
- `legendEntries`: Answer the legend entry of each of my rows that has a label.
- `rows`

### adding

- `addRow: aCollectionOfNumbers`: Draw aCollectionOfNumbers, one per axis of my kiviat, and answer the row (`MRKiviatRow`), to be configured.

### computing

- `compute`: Nothing to compute: the axes of my kiviat place my values (see place).
- `newPatches`: Answer the patches of all my rows, each row a dataset, with my interaction handlers.
- `place`: Move the patches of my rows to where the axes of my kiviat now show their values.

### inspecting

- `liveElement`: Answer the figure showing me. When I am in no kiviat yet, I am added to the one of a new figure.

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
