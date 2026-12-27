# MRKiviatRowPlot

I am one row of a `MRKiviat`: a value on each of its axes, shown by a polygon and, after `showMarkers`, by a dot on each value.

## Examples

```
MRKiviatRowPlot instanceMaterial.
MRKiviat exampleRestaurants
```

## Design Rationale

- I do not know the scales: my kiviat turns my values into the points of my patches (`MRKiviat>>pointsFor:`), again at each rebuild because another row may change the limits.
- My outline and my dots have my color and my fill the same one made transparent by `alpha:` (0.25 by default), so that the rows below me stay visible. `displayedAsOutlines` leaves my outline only.

## Usage

1. `MRKiviat>>addRow:` and `MRKiviat>>addRows:` create me and add me to the kiviat, which gives me the next color of its palette; see `MRPlotter` for the rest of the life cycle.
2. `MRKiviat>>rebuild` sends me `place`.
3. My base examples answer a whole `MRKiviat`: the Studio shows the parameters of the kiviat (`MRKiviat class>>parametersOn:`) for the chart, and mine for its first row.

## Base examples

### baseCars

Two cars on five axes, each axis with its own limits, the production on a log scale.

![baseCars](images/MRKiviatRowPlot-baseCars.png)

```smalltalk
| kiviat chart |
kiviat := MRKiviat new.
MRKiviat showCarsIn: kiviat.
chart := kiviat.
chart
```

### baseChemistry

Five factors and their shares in nine chemicals: spiky rows, most values near 0, on a shaded circular frame as in Roassal.

![baseChemistry](images/MRKiviatRowPlot-baseChemistry.png)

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

![baseRestaurants](images/MRKiviatRowPlot-baseRestaurants.png)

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

![baseShadedRestaurants](images/MRKiviatRowPlot-baseShadedRestaurants.png)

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

![baseTwoProfiles](images/MRKiviatRowPlot-baseTwoProfiles.png)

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

## Parameters of MRKiviatRowPlot

| Parameter | Message | Default | Help |
| --- | --- | --- | --- |
| Display | `displayedAsAreas, displayedAsOutlines` | `#areas` | Fill the polygon of the row with its color made transparent, or draw only its outline. |
| Markers | `hideMarkers, showMarkers` | `#hidden` | Show a dot on each value of the row, or not. |
| Marker size | `markerSize:` | `6` | Set the diameter of the dots, in points. |
| Color | `color:` | `-` | Draw the outline, the dots and the fill of the row in this color. |
| Line width | `lineWidth:` | `1.5` | Set the width of the outline, in points. |
| Line style | `lineStyleDashdot, lineStyleDashed, lineStyleDotted, lineStyleSolid` | `#solid` | Draw the outline solid, with dashes, dots, or both. |
| Alpha | `alpha:` | `1` | Set the opacity of my patches, between 0 (transparent) and 1 (opaque, the default). |

### Display

Fill the polygon of the row with its color made transparent, or draw only its outline. Shown on `baseCars`.

| `displayedAsAreas` | `displayedAsOutlines` |
| --- | --- |
| ![areas](images/MRKiviatRowPlot-display-areas.png) | ![outlines](images/MRKiviatRowPlot-display-outlines.png) |

### Markers

Show a dot on each value of the row, or not. Shown on `baseCars`.

| `hideMarkers` | `showMarkers` |
| --- | --- |
| ![hidden](images/MRKiviatRowPlot-markers-hidden.png) | ![shown](images/MRKiviatRowPlot-markers-shown.png) |

### Marker size

Set the diameter of the dots, in points. Shown on `baseCars`.

| `markerSize: 10` |
| --- |
| ![10](images/MRKiviatRowPlot-markerSize-10.png) |

### Color

Draw the outline, the dots and the fill of the row in this color. Shown on `baseCars`.

| `color: Color red` |
| --- |
| ![red](images/MRKiviatRowPlot-color-red.png) |

### Line width

Set the width of the outline, in points. Shown on `baseCars`.

| `lineWidth: 4` |
| --- |
| ![4](images/MRKiviatRowPlot-lineWidth-4.png) |

### Line style

Draw the outline solid, with dashes, dots, or both. Shown on `baseCars`.

| `lineStyleSolid` | `lineStyleDashed` | `lineStyleDotted` | `lineStyleDashdot` |
| --- | --- | --- | --- |
| ![solid](images/MRKiviatRowPlot-lineStyle-solid.png) | ![dashed](images/MRKiviatRowPlot-lineStyle-dashed.png) | ![dotted](images/MRKiviatRowPlot-lineStyle-dotted.png) | ![dashdot](images/MRKiviatRowPlot-lineStyle-dashdot.png) |

### Alpha

Set the opacity of my patches, between 0 (transparent) and 1 (opaque, the default). Shown on `baseCars`.

| `alpha: 0.4` | `alpha: 1` |
| --- | --- |
| ![0.4](images/MRKiviatRowPlot-alpha-0.4.png) | ![1](images/MRKiviatRowPlot-alpha-1.png) |

## API

### accessing

- `isFilled`
- `lineStyle`
- `markerPatches`
- `polygonPatch`
- `showsMarkers`

### accessing - data

- `values`
- `values: aCollectionOfNumbers`: Set my values, one per axis.

### accessing - style

- `color`
- `color: aColorOrNil`: Set the color of my outline, markers and fill; nil takes the one given by the palette of my kiviat. The fill is made transparent by alpha:.
- `lineWidth`
- `lineWidth: aNumber`: Set the width of my outline in points (1.5 by default).
- `markerSize`
- `markerSize: aNumber`: Set the diameter of my dots in points (6 by default).

### axes

- `legendEntries`: Answer my label with a swatch painted as my polygon, or nothing without a label.
- `newSwatch`: Answer the rectangle of my legend entry, outlined and filled as my polygon.
- `place`: Move my patches to where the axes of my kiviat now show my values.

### options

- `displayedAsAreas`: Fill my polygon with my color made transparent by alpha:, the default.
- `displayedAsOutlines`: Draw only the outline of my polygon.
- `hideMarkers`: Show no dot on my values, the default.
- `showMarkers`: Show a dot on each of my values.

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

### interaction

- `whenPatch: anEventClass do: aBlock`: Evaluate aBlock with the event and the patch each time one of my patches receives an event of anEventClass. The handler is kept when my patches are rebuilt.

### testing

- `isBelowGrid`: Answer whether the grid of my chart is drawn over my patches. By default it is not: the grid stays behind the plot.
- `isChart`: Answer false: I am a plotter, drawn inside a chart.
