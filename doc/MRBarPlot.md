# MRBarPlot

I am a bar plot: for each category or position, a group of bars, one per series (`MRBarSeries`). Each bar is a rectangle (`MRRectanglePatch`) standing on its base at the position of its group and as long as its height on the value axis. A plot of one series is a group of one bar per position.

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

Plotly Basic Bar Chart: three animals.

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

Plotly Colored and Styled Bar Chart: the US export of plastic scrap per year, with gaps between and within the years.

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

Plotly Bar Chart with Direct Labels: the sales of three products, translucent and outlined, with their values.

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

Plotly Grouped Bar Chart: the animals of two zoos.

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

Plotly Grouped Bar Chart with Direct Labels: two series of sales, translucent and outlined, with their values.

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
	color: ((Color
		  r: 158
		  g: 202
		  b: 225
		  range: 255) alpha: 0.5);
	edgeColor: edge;
	lineWidth: 1.5.
bars series second
	color: ((Color
		  r: 58
		  g: 200
		  b: 225
		  range: 255) alpha: 0.5);
	edgeColor: edge;
	lineWidth: 1.5.
plot := bars.
chart := MRChart new.
chart addPlotter: plot.
chart
```

### basePlotlyHoverText

Plotly Bar Chart with Hover Text: the graphs made by six people, close bars.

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

Plotly Customizing Individual Bar Colors: the least used feature in red.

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

Plotly Customizing Individual Bar Widths: numbers place the bars, one width per bar.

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

Plotly Bar Chart with Relative Barmode: four traces with negative values, stacked: the positive values go up from 0, the negative ones down.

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

Plotly Bar Chart with Rotated Labels: the sales of two products per month.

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

Plotly Stacked Bar Chart: the animals of two zoos, one on the other, in columns of 0.8.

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

Plotly Waterfall Bar Chart: stacked series whose first one, transparent, lifts the others, with the amount of each column written in it.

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

## Parameters of MRBarPlot

| Parameter | Message | Default | Help |
| --- | --- | --- | --- |
| Arrangement | `beGrouped, beStacked` | `#grouped` | Put the series side by side in each group, or on top of each other. |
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
