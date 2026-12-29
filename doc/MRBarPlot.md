# MRBarPlot

I am a bar plot: for each category or position, a group of bars, one per series (`MRBarSeries`). Each bar is a rectangle (`MRRectanglePatch`) standing on its base at the position of its group and as long as its height on the value axis. A plot of one series is a group of one bar per position.

## Examples

```
MRBarPlot examplePlotType.
MRBarPlot exampleBarColors.
MRBarPlot exampleGrouped.
MRBarPlot exampleStacked.
MRBarPlot exampleHorizontal.
MRBarPlot exampleInteraction
```

`MRBarPlotExamples` shows the whole API in complete scripts.

## Design Rationale

- Marimekko charts and mosaic plots are not classes of their own: `normalized` draws each bar as its share of its group (`absolute` is the default), `proportionalWidths` makes each group as wide as its share of the total, the groups side by side from 0 to 1 (`equalWidths` is the default); stacked, both make a Marimekko chart (`baseMarimekkoMarkets`), and `MRBarPlot class>>mosaicOf:hue:` a mosaic plot of counts.
- Seaborn's countplot is not a class of its own: `MRBarPlot class>>countsOf:` and `countsOf:hue:` count the rows of each label (and hue label) and answer an ordinary bar plot, keeping one bar vocabulary.
- I lay out my series myself, so that the user never shifts bars by hand: grouped (`beGrouped`, the default), the bars of a group share its `width:` side by side, in the order of the series, and the group is centered on its position; stacked (`beStacked`), each bar starts on the end of the bars of the previous series of the same sign, so that positive values go up from the bottom and negative ones down (Plotly's relative bar mode), in a column as wide as a bar of a group, so that switching between the two keeps the bars as wide, centered on its position.
- `MRBarPlot class>>categories:` and `MRBarPlot class>>positions:` say how the groups are placed: categories at 0, 1, 2… and named on the position axis (any objects, numbers too), positions at their numbers, the chart choosing the ticks. `tickLabel:` names the groups at their positions instead.
- `MRBarPlot class>>table:` builds me from rows of data, as a user gives them: a header row, then a category and one value per series in each row. `table` answers my data in that form, so the studio can show the data of an example for the user to edit.
- What describes a measure belongs to its series (heights, label, colors, outline); what describes the layout belongs to me (`width:` for a group or `barWidth:` for a bar, `barGap:`, `showValues` and `valueFormat:` for the labels of the bars, `bottom:`, `align:`, `log:`, `beHorizontal` / `beVertical`). Hence my `label:` is not used: the legend has an entry per series.
- My vocabulary does not depend on my orientation: the position axis holds the groups, the value axis the heights; `beHorizontal` swaps the two axes once, in `oriented:`.
- `MRBarPlot class>>barXValues:heightValues:`, `MRBarPlot class>>barhYValues:widthValues:` and `xValues:heightValues:` are shortcuts for one series, as matplotlib `bar(x, height)`: strings are categories, numbers positions, and a single value is given to every bar.
- The bottoms of the bars of my first series are sticky on the value axis: autoscaling adds no margin below them.

## Usage

1. My class creates me with my groups (`categories:` or `positions:`), `addSeries:heightValues:` adds each series and answers it, and `MRChart>>addPlotter:` adds me to a chart (see `MRPlotter`), which gives me one color of its palette per series (`colorCount`).
2. My chart reads my `stickyValuesOn:` (the bottoms), `managedTicksOn:` (categories or tick labels) and `logAxes` (the value axis when `log:` is true).

- Each bar knows its series (`dataset`), its group (`bin`) and its height (`amount`), so that a handler given to `whenPatch:do:` can tell them apart.
- I am mutable: each setter, mine or of a series, rebuilds my bars.

## Implementation Notes

- Not supported yet: error bars (xerr, yerr, ecolor, capsize), hatches, bar labels.

## Invariants and Assumptions

- Each series has one height per category or position; `addSeries:heightValues:` checks it.
- `xValues:heightValues:` changes my only series: it raises an error when I have several.

## Base examples

### baseFruitSupply

The supply of four fruits, one series.

![baseFruitSupply](images/MRBarPlot-baseFruitSupply.png)

```smalltalk
| bars plot chart |
bars := MRBarPlot categories: #( 'apple' 'blueberry' 'cherry' 'orange' ).
bars addSeries: 'supply' heightValues: #( 40 100 30 55 ).
plot := bars.
chart := MRChart new.
chart addPlotter: plot.
chart
```

### baseMarimekkoMarkets

The sales of four markets and the shares of three products in each: each column as wide as the share of its market, its segments the shares of the products (a Marimekko chart, after Plotly's).

![baseMarimekkoMarkets](images/MRBarPlot-baseMarimekkoMarkets.png)

```smalltalk
| bars plot chart |
bars := MRBarPlot categories: #( 'North' 'South' 'East' 'West' ).
bars
	addSeries: 'Phones' heightValues: #( 50 80 30 20 );
	addSeries: 'Laptops' heightValues: #( 40 20 50 10 );
	addSeries: 'Tablets' heightValues: #( 10 20 40 10 ).
plot := bars
	  beStacked;
	  normalized;
	  proportionalWidths;
	  showValues;
	  yourself.
chart := MRChart new.
chart addPlotter: plot.
chart
```

### baseNormalizedPenguinMasses

The penguins of each species below and above their average body mass, as shares of the species: a 100% stacked bar chart.

![baseNormalizedPenguinMasses](images/MRBarPlot-baseNormalizedPenguinMasses.png)

```smalltalk
| plot chart |
plot := MRBarPlot basePenguinMasses
	  beStacked;
	  normalized;
	  yourself.
chart := MRChart new.
chart addPlotter: plot.
chart
```

### basePenguinAttributes

Three measures of three penguin species, in millimeters.

![basePenguinAttributes](images/MRBarPlot-basePenguinAttributes.png)

```smalltalk
| bars plot chart |
bars := MRBarPlot categories: #( 'Adelie' 'Chinstrap' 'Gentoo' ).
bars
	addSeries: 'Bill Depth' heightValues: #( 18.35 18.43 14.98 );
	addSeries: 'Bill Length' heightValues: #( 38.79 48.83 47.50 );
	addSeries: 'Flipper Length' heightValues: #( 189.95 195.82 217.19 ).
plot := bars.
chart := MRChart new.
chart addPlotter: plot.
chart
```

### basePenguinMasses

The penguins of each species below and above their average body mass.

![basePenguinMasses](images/MRBarPlot-basePenguinMasses.png)

```smalltalk
| bars plot chart |
bars := MRBarPlot categories: #( 'Adelie' 'Chinstrap' 'Gentoo' ).
bars
	addSeries: 'Below' heightValues: #( 70 31 58 );
	addSeries: 'Above' heightValues: #( 82 37 66 ).
plot := bars.
chart := MRChart new.
chart addPlotter: plot.
chart
```

### basePlotlyBasic



![basePlotlyBasic](images/MRBarPlotPlotlyExamples-basePlotlyBasic.png)

```smalltalk
| bars plot chart |
bars := MRBarPlot categories: #( 'giraffes' 'orangutans' 'monkeys' ).
bars addSeries: 'animals' heightValues: #( 20 14 23 ).
plot := bars.
chart := MRChart new.
chart addPlotter: plot.
chart
```

### basePlotlyColoredAndStyled



![basePlotlyColoredAndStyled](images/MRBarPlotPlotlyExamples-basePlotlyColoredAndStyled.png)

```smalltalk
| bars plot chart |
bars := MRBarPlot positions: (1995 to: 2012).
bars
	addSeries: 'Rest of world' heightValues: #( 219 146 112 127 124 180 236 207 236 263 350 430 474 526 488 537 500 439 );
	addSeries: 'China' heightValues: #( 16 13 10 11 28 37 43 55 56 88 105 156 270 299 340 403 549 499 );
	width: 0.85;
	barGap: 0.1.
bars series first color: (Color
	 r: 55
	 g: 83
	 b: 109
	 range: 255).
bars series second color: (Color
	 r: 26
	 g: 118
	 b: 255
	 range: 255).
plot := bars.
chart := MRChart new.
chart addPlotter: plot.
chart
```

### basePlotlyDirectLabels



![basePlotlyDirectLabels](images/MRBarPlotPlotlyExamples-basePlotlyDirectLabels.png)

```smalltalk
| bars plot chart |
bars := MRBarPlot categories: #( 'Product A' 'Product B' 'Product C' ).
bars
	addSeries: 'sales' heightValues: #( 20 14 23 );
	alpha: 0.6;
	showValues.
bars series first
	color: (Color
		 r: 158
		 g: 202
		 b: 225
		 range: 255);
	edgeColor: (Color
		 r: 8
		 g: 48
		 b: 107
		 range: 255);
	lineWidth: 1.5.
plot := bars.
chart := MRChart new.
chart addPlotter: plot.
chart
```

### basePlotlyGrouped



![basePlotlyGrouped](images/MRBarPlotPlotlyExamples-basePlotlyGrouped.png)

```smalltalk
| bars plot chart |
bars := MRBarPlot categories: #( 'giraffes' 'orangutans' 'monkeys' ).
bars
	addSeries: 'SF Zoo' heightValues: #( 20 14 23 );
	addSeries: 'LA Zoo' heightValues: #( 12 18 29 ).
plot := bars.
chart := MRChart new.
chart addPlotter: plot.
chart
```

### basePlotlyGroupedDirectLabels



![basePlotlyGroupedDirectLabels](images/MRBarPlotPlotlyExamples-basePlotlyGroupedDirectLabels.png)

```smalltalk
| bars edge plot chart |
edge := Color
	        r: 8
	        g: 48
	        b: 107
	        range: 255.
bars := MRBarPlot categories: #( 'Product A' 'Product B' 'Product C' ).
bars
	addSeries: 'first' heightValues: #( 20 14 23 );
	addSeries: 'second' heightValues: #( 24 16 20 );
	showValues.
bars series first
	color: (Color
		 r: 158
		 g: 202
		 b: 225
		 range: 255);
	alpha: 0.5;
	edgeColor: edge;
	lineWidth: 1.5.
bars series second
	color: (Color
		 r: 58
		 g: 200
		 b: 225
		 range: 255);
	alpha: 0.5;
	edgeColor: edge;
	lineWidth: 1.5.
plot := bars.
chart := MRChart new.
chart addPlotter: plot.
chart
```

### basePlotlyHoverText



![basePlotlyHoverText](images/MRBarPlotPlotlyExamples-basePlotlyHoverText.png)

```smalltalk
| bars plot chart |
bars := MRBarPlot categories: #( 'Liam' 'Sophie' 'Jacob' 'Mia' 'William' 'Olivia' ).
bars
	addSeries: 'graphs' heightValues: #( 8.0 8.0 12.0 12.0 13.0 20.0 );
	width: 0.95.
bars series first color: (Color
	 r: 142
	 g: 124
	 b: 195
	 range: 255).
plot := bars.
chart := MRChart new.
chart addPlotter: plot.
chart
```

### basePlotlyIndividualColors



![basePlotlyIndividualColors](images/MRBarPlotPlotlyExamples-basePlotlyIndividualColors.png)

```smalltalk
| bars gray plot chart |
gray := Color
	        r: 204
	        g: 204
	        b: 204
	        range: 255.
bars := MRBarPlot categories: #( 'Feature A' 'Feature B' 'Feature C' 'Feature D' 'Feature E' ).
bars addSeries: 'use' heightValues: #( 20 14 23 25 22 ).
bars series first colors: {
	gray.
	((Color
		  r: 222
		  g: 45
		  b: 38
		  range: 255) alpha: 0.8).
	gray.
	gray.
	gray }.
plot := bars.
chart := MRChart new.
chart addPlotter: plot.
chart
```

### basePlotlyIndividualWidths



![basePlotlyIndividualWidths](images/MRBarPlotPlotlyExamples-basePlotlyIndividualWidths.png)

```smalltalk
| bars plot chart |
bars := MRBarPlot positions: #( 1 2 3 5.5 10 ).
bars
	addSeries: 'values' heightValues: #( 10 8 6 4 2 );
	width: #( 0.8 0.8 0.8 3.5 4 ).
plot := bars.
chart := MRChart new.
chart addPlotter: plot.
chart
```

### basePlotlyRelative



![basePlotlyRelative](images/MRBarPlotPlotlyExamples-basePlotlyRelative.png)

```smalltalk
| bars plot chart |
bars := MRBarPlot positions: #( 1 2 3 4 ).
bars
	addSeries: 'Trace1' heightValues: #( 1 4 9 16 );
	addSeries: 'Trace2' heightValues: #( 6 -8 -4.5 8 );
	addSeries: 'Trace3' heightValues: #( -15 -3 4.5 -8 );
	addSeries: 'Trace4' heightValues: #( -1 3 -3 -4 );
	barWidth: 0.8;
	beStacked.
plot := bars.
chart := MRChart new.
chart addPlotter: plot.
chart
```

### basePlotlyRotatedLabels



![basePlotlyRotatedLabels](images/MRBarPlotPlotlyExamples-basePlotlyRotatedLabels.png)

```smalltalk
| bars plot chart |
bars := MRBarPlot categories: #( 'Jan' 'Feb' 'Mar' 'Apr' 'May' 'Jun' 'Jul' 'Aug' 'Sep' 'Oct' 'Nov' 'Dec' ).
bars
	addSeries: 'Primary Product' heightValues: #( 20 14 25 16 18 22 19 15 12 16 14 17 );
	addSeries: 'Secondary Product' heightValues: #( 19 14 22 14 16 19 15 14 10 12 12 16 ).
bars series first color: ((Color
	  r: 49
	  g: 130
	  b: 189
	  range: 255) alpha: 0.7).
bars series second color: ((Color
	  r: 204
	  g: 204
	  b: 204
	  range: 255) alpha: 0.5).
plot := bars.
chart := MRChart new.
chart addPlotter: plot.
chart
```

### basePlotlyStacked



![basePlotlyStacked](images/MRBarPlotPlotlyExamples-basePlotlyStacked.png)

```smalltalk
| bars plot chart |
bars := MRBarPlot categories: #( 'giraffes' 'orangutans' 'monkeys' ).
bars
	addSeries: 'SF Zoo' heightValues: #( 20 14 23 );
	addSeries: 'LA Zoo' heightValues: #( 12 18 29 );
	barWidth: 0.8;
	beStacked.
plot := bars.
chart := MRChart new.
chart addPlotter: plot.
chart
```

### basePlotlyWaterfall



![basePlotlyWaterfall](images/MRBarPlotPlotlyExamples-basePlotlyWaterfall.png)

```smalltalk
| bars plot chart |
bars := MRBarPlot categories:
	        #( 'Product Revenue' 'Services Revenue' 'Total Revenue' 'Fixed Costs' 'Variable Costs' 'Total Costs' 'Total' ).
bars
	addSeries: '_base' heightValues: #( 0 430 0 570 370 370 0 );
	addSeries: 'revenue' heightValues: #( 430 260 690 0 0 0 0 );
	addSeries: 'cost' heightValues: #( 0 0 0 120 200 320 0 );
	addSeries: 'profit' heightValues: #( 0 0 0 0 0 0 370 );
	barWidth: 0.8;
	beStacked;
	showValues.
bars series first
	color: Color transparent;
	texts: #( '' '' '' '' '' '' '' ).
(bars series at: 2) texts: #( '$430K' '$260K' '$690K' '' '' '' '' ).
(bars series at: 3) texts: #( '' '' '' '$-120K' '$-200K' '$-320K' '' ).
(bars series at: 4) texts: #( '' '' '' '' '' '' '$370K' ).
{
	(2 -> (Color
		  r: 55
		  g: 128
		  b: 191
		  range: 255)).
	(3 -> (Color
		  r: 219
		  g: 64
		  b: 82
		  range: 255)).
	(4 -> (Color
		  r: 50
		  g: 171
		  b: 96
		  range: 255)) } do: [ :each |
		(bars series at: each key)
			color: (each value alpha: 0.7);
			edgeColor: each value;
			lineWidth: 2 ].
plot := bars.
chart := MRChart new.
chart addPlotter: plot.
chart
```

### baseSeabornTitanicClasses

The Titanic passengers whose age is known, counted per class: seaborn's countplot(titanic, x='class').

![baseSeabornTitanicClasses](images/MRBarPlot-baseSeabornTitanicClasses.png)

```smalltalk
| plot chart |
plot := MRBarPlot countsOf: MRViolinPlotSeabornExamples titanicRows second.
chart := MRChart new.
chart addPlotter: plot.
chart
```

### baseSeabornTitanicCounts

The Titanic passengers whose age is known, counted per class, of those who died and those who survived: seaborn's countplot(titanic, x='class', hue='alive').

![baseSeabornTitanicCounts](images/MRBarPlot-baseSeabornTitanicCounts.png)

```smalltalk
| rows plot chart |
rows := MRViolinPlotSeabornExamples titanicRows.
plot := MRBarPlot countsOf: rows second hue: rows third.
chart := MRChart new.
chart addPlotter: plot.
chart
```

### baseSeabornTitanicMosaic

The Titanic passengers whose age is known: each class as wide as its share of them, split into those who died and who survived (a mosaic plot).

![baseSeabornTitanicMosaic](images/MRBarPlot-baseSeabornTitanicMosaic.png)

```smalltalk
| rows plot chart |
rows := MRViolinPlotSeabornExamples titanicRows.
plot := MRBarPlot mosaicOf: rows second hue: rows third.
chart := MRChart new.
chart addPlotter: plot.
chart
```

## Parameters of MRBarPlot

| Parameter | Message | Default | Help |
| --- | --- | --- | --- |
| Arrangement | `beGrouped, beStacked` | `#grouped` | Put the series side by side in each group, or on top of each other. |
| Heights | `absolute, normalized` | `#absolute` | Draw the bars as high as their values, or as shares of their group (100% stacked). |
| Group widths | `equalWidths, proportionalWidths` | `#equal` | Give every group the same width, or a width proportional to its total (Marimekko, mosaic). |
| Orientation | `beHorizontal, beVertical` | `#vertical` | Stand the bars up, or lay them along the x axis with the groups on the y axis. |
| Width | `width:` | `0.8` | Set the width of each group along the position axis (0.8 by default), shared by the bars of its series, one for all or one per group. A negative width with align: #edge puts the groups before their positions. See barWidth: to give the width of one bar instead. |
| Bar gap | `barGap:` | `0` | Leave this fraction of the slot of each bar empty, half on each side, so that the bars of a group do not touch (0 by default). The groups keep their width: see width: for the space between them. |
| Values | `hideValues, showValues` | `false` | Write the value of each bar after its end, or in its middle when stacked. |
| Align | `align:` | `#center` | Set how the groups stand on their positions: #center (the default) or #edge (their left edge, or bottom edge when horizontal, at their positions). |
| Log | `log:` | `false` | When true, the value axis of my chart uses a log scale. |
| Alpha | `alpha:` | `1` | Set the opacity of my patches, between 0 (transparent) and 1 (opaque, the default). |

### Arrangement

Put the series side by side in each group, or on top of each other. Shown on `basePenguinMasses`.

| `beGrouped` | `beStacked` |
| --- | --- |
| ![grouped](images/MRBarPlot-arrangement-grouped.png) | ![stacked](images/MRBarPlot-arrangement-stacked.png) |

### Heights

Draw the bars as high as their values, or as shares of their group (100% stacked). Shown on `baseNormalizedPenguinMasses`.

| `absolute` | `normalized` |
| --- | --- |
| ![absolute](images/MRBarPlot-heights-absolute.png) | ![normalized](images/MRBarPlot-heights-normalized.png) |

### Group widths

Give every group the same width, or a width proportional to its total (Marimekko, mosaic). Shown on `baseMarimekkoMarkets`.

| `equalWidths` | `proportionalWidths` |
| --- | --- |
| ![equal](images/MRBarPlot-groupWidths-equal.png) | ![proportional](images/MRBarPlot-groupWidths-proportional.png) |

### Orientation

Stand the bars up, or lay them along the x axis with the groups on the y axis. Shown on `baseFruitSupply`.

| `beVertical` | `beHorizontal` |
| --- | --- |
| ![vertical](images/MRBarPlot-orientation-vertical.png) | ![horizontal](images/MRBarPlot-orientation-horizontal.png) |

### Width

Set the width of each group along the position axis (0.8 by default), shared by the bars of its series, one for all or one per group. A negative width with align: #edge puts the groups before their positions. See barWidth: to give the width of one bar instead. Shown on `baseFruitSupply`.

| `width: 0.4` | `width: 0.8` | `width: 1` |
| --- | --- | --- |
| ![0.4](images/MRBarPlot-width-0.4.png) | ![0.8](images/MRBarPlot-width-0.8.png) | ![1](images/MRBarPlot-width-1.png) |

### Bar gap

Leave this fraction of the slot of each bar empty, half on each side, so that the bars of a group do not touch (0 by default). The groups keep their width: see width: for the space between them. Shown on `basePenguinAttributes`.

| `barGap: 0` | `barGap: 0.1` | `barGap: 0.3` |
| --- | --- | --- |
| ![0](images/MRBarPlot-barGap-0.png) | ![0.1](images/MRBarPlot-barGap-0.1.png) | ![0.3](images/MRBarPlot-barGap-0.3.png) |

### Values

Write the value of each bar after its end, or in its middle when stacked. Shown on `baseFruitSupply`.

| `hideValues` | `showValues` |
| --- | --- |
| ![false](images/MRBarPlot-valuesShown-false.png) | ![true](images/MRBarPlot-valuesShown-true.png) |

### Align

Set how the groups stand on their positions: #center (the default) or #edge (their left edge, or bottom edge when horizontal, at their positions). Shown on `baseFruitSupply`.

| `align: #center` | `align: #edge` |
| --- | --- |
| ![center](images/MRBarPlot-align-center.png) | ![edge](images/MRBarPlot-align-edge.png) |

### Log

When true, the value axis of my chart uses a log scale. Shown on `baseFruitSupply`.

| `log: false` | `log: true` |
| --- | --- |
| ![false](images/MRBarPlot-log-false.png) | ![true](images/MRBarPlot-log-true.png) |

### Alpha

Set the opacity of my patches, between 0 (transparent) and 1 (opaque, the default). Shown on `baseFruitSupply`.

| `alpha: 0.4` | `alpha: 1` |
| --- | --- |
| ![0.4](images/MRBarPlot-alpha-0.4.png) | ![1](images/MRBarPlot-alpha-1.png) |

## Parameters of MRBarSeries (shown on the first one)

| Parameter | Message | Default | Help |
| --- | --- | --- | --- |
| Color | `color:` | `-` | Set the fill color of all my bars. Without it, they take the color my plot gets from the palette of its chart for me. |
| Edge color | `edgeColor:` | `-` | Outline my bars with aColor. They have no outline by default. |
| Line width | `lineWidth:` | `1` | Set the width of the outline of my bars in points (1 by default). |
| Alpha | `alpha:` | `1` | Set the opacity of this series alone; by default it is that of the bar plot. |

### Color

Set the fill color of all my bars. Without it, they take the color my plot gets from the palette of its chart for me. Shown on `baseFruitSupply`.

| `color: Color orange` | `color: Color gray` |
| --- | --- |
| ![orange](images/MRBarSeries-color-orange.png) | ![gray](images/MRBarSeries-color-gray.png) |

### Edge color

Outline my bars with aColor. They have no outline by default. Shown on `baseFruitSupply`.

| `edgeColor: Color black` |
| --- |
| ![black](images/MRBarSeries-edgeColor-black.png) |

### Line width

Set the width of the outline of my bars in points (1 by default). Shown on `baseFruitSupply`.

| `lineWidth: 1` | `lineWidth: 3` |
| --- | --- |
| ![1](images/MRBarSeries-lineWidth-1.png) | ![3](images/MRBarSeries-lineWidth-3.png) |

### Alpha

Set the opacity of this series alone; by default it is that of the bar plot. Shown on `baseFruitSupply`.

| `alpha: 0.5` | `alpha: 1` |
| --- | --- |
| ![0.5](images/MRBarSeries-alpha-0.5.png) | ![1](images/MRBarSeries-alpha-1.png) |

## API

### instance creation (class side)

- `barXValues: aCollectionOrValue heightValues: aCollectionOrNumber`: Answer vertical bars of a single series, as matplotlib bar(x, height): see `MRBarPlot>>xValues:heightValues:`.
- `barhYValues: aCollectionOrValue widthValues: aCollectionOrNumber`: Answer horizontal bars of a single series, as matplotlib barh(y, width): the bars are at the positions aCollectionOrValue on the y axis and aCollectionOrNumber long.
- `categories: aCollection`: Answer a bar plot of one group per element of aCollection, placed at 0, 1, 2... and named by it on the position axis. Add its series with addSeries:heightValues:.
- `countsOf: someLabels`: Answer a bar plot counting someLabels: one bar per distinct label, in the order of their first occurrence, as high as the number of times it occurs (seaborn's countplot).
- `countsOf: someLabels hue: otherLabels`: Answer a bar plot counting the pairs of someLabels and otherLabels, one per row: one group per distinct label of someLabels, one series per distinct label of otherLabels, each in the order of their first occurrence (seaborn's countplot with hue).
- `mosaicOf: someLabels hue: otherLabels`: Answer a mosaic plot of the pairs of someLabels and otherLabels, one per row: one column per distinct label of someLabels, as wide as its share of the rows, split by the shares of the labels of otherLabels in it (countsOf:hue: stacked, normalized, with proportional widths).
- `positions: aCollectionOfNumbers`: Answer a bar plot of one group at each number of aCollectionOfNumbers on the position axis. Add its series with addSeries:heightValues:.
- `table: aCollectionOfRows`: Answer a bar plot of a table: a header row naming the columns, then one row per category, holding the category then one value per column. Each column after the first is a series named by its header.

### testing (class side)

- `readsTables`: Answer true: I can be created from a table of the user's data (see table:), so the chart editor offers me.

### accessing

- `annotations`: Answer the label of each of my bars when my values are shown.
- `heightOf: aSeries at: anIndex`: Answer the height of the bar of aSeries at anIndex: its value, or its share of its group when I am normalized.
- `table`: Answer my data as table: reads it: a header row ('Category' then the label of each series), then one row per group, its category or position then the height of each series.
- `totalAt: anIndex`: Answer the sum of the sizes of the values of the group at anIndex.

### accessing - data

- `addSeries: aString heightValues: aCollectionOfNumbers`: Add a series named aString, with one height per category or position, and answer it (an `MRBarSeries`), to style it. Each series takes one bar of each group.
- `series`: Answer my series, in the order they were added.
- `xValues`: Answer my categories or positions, one per group.
- `xValues: aCollectionOrValue heightValues: aCollectionOrNumber`: Set my only series at once, as matplotlib bar(x, height): strings in aCollectionOrValue are categories, numbers are positions; a single value is given to every bar. Use categories: or positions: and addSeries:heightValues: for several series, or for numbers meant as categories.

### accessing - options

- `align`
- `align: aSymbol`: Set how the groups stand on their positions: #center (the default) or #edge (their left edge, or bottom edge when horizontal, at their positions).
- `barGap: aNumber`: Leave this fraction of the slot of each bar empty, half on each side, so that the bars of a group do not touch (0 by default). The groups keep their width: see width: for the space between them.
- `barWidth: aNumberOrCollection`: Set the width of each bar along the position axis, one for all or one per group: grouped, a group is as wide as its bars side by side; stacked, it is the width of the column. It stays the same when series are added. width: sets the width of the groups instead; the last one sent wins.
- `bottom`
- `bottom: aNumberOrCollection`: Set where the bars of my first series start on the value axis (0 by default), one for all or one per group; stacked series start on the top of the previous ones.
- `isHorizontal`: Answer whether my bars grow along the x axis (see beHorizontal).
- `isStacked`
- `log`
- `log: aBoolean`: When true, the value axis of my chart uses a log scale.
- `tickLabel`
- `tickLabel: aStringOrCollection`: Label the ticks at the positions of the bars, one label for all or one per bar.
- `width`
- `width: aNumberOrCollection`: Set the width of each group along the position axis (0.8 by default), shared by the bars of its series, one for all or one per group. A negative width with align: #edge puts the groups before their positions. See barWidth: to give the width of one bar instead.

### accessing - results

- `categories`: Answer the distinct categories of x in order of appearance, the first at position 0, or nil when x holds numbers.
- `positions`: Answer the position of each group on the position axis: the categories replaced by their positions.

### accessing - style

- `label: aString`: My series have the labels: see `MRBarSeries>>label:`.

### axes

- `colorCount`: Answer one color of the palette per series.
- `legendEntries`: Answer one entry per series with a label, or one per bar for a series with labels; labels starting with an underscore are hidden.
- `logAxes`: With log true, my value axis is on a log scale.
- `managedTicksOn: anAxis`: Answer a tick under each group on my position axis, labeled by my tick labels, my categories or the position.
- `positionAxis`: Answer the axis (#x or #y) along which my bars are placed.
- `requiredValuesOn: anAxis`: Answer, when my values are written after the ends of my bars, room for them beyond the highest and lowest ends.
- `stickyValuesOn: anAxis`: Answer the bottoms of my bars on my value axis: autoscaling adds no margin beyond them.
- `valueAxis`: Answer the axis (#x or #y) along which my bars grow.

### configuring

- `absolute`: Draw the bars as high as their values, the default.
- `equalWidths`: Give every group the same width, the default.
- `normalized`: Draw the bars of each group as fractions of its total, so that each stacked column reaches 1: a 100% stacked bar chart. The values written on the bars stay the ones given.
- `proportionalWidths`: Make each group as wide as its share of the total of all my values, the groups side by side from 0 to 1: with beStacked and normalized, a Marimekko chart, or a mosaic plot of counts.

### options

- `beGrouped`: Put the bars of a group side by side, sharing its width (the default).
- `beHorizontal`: Place my groups along the y axis and let my bars grow to the right.
- `beStacked`: Put the bars of each series on the ones of the previous series of the same sign: positive values go up from the bottom, negative ones down (Plotly's relative bar mode). A column is as wide as a bar of a group: see barWidth:.
- `beVertical`: Place my groups along the x axis and let my bars grow upwards (the default).
- `hideValues`: Stop writing the value of each bar next to it (see showValues).
- `showValues`: Write the value of each bar on it: after its end when grouped, in its middle when stacked (hidden when it does not fit there).
- `valueFormat: aBlock`: Use aBlock to turn the value of a bar into the text shown by showValues. By default, integers and numbers without fraction show no decimals, the others at most two.

### testing

- `fillsPlotArea`: Answer true when my stacked bars are normalized: they reach the top of the plot area.
- `hasProportionalWidths`
- `isNormalized`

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
