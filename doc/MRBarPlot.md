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

## Parameters of MRBarPlot

| Parameter | Message | Default | Help |
| --- | --- | --- | --- |
| Arrangement | `beGrouped, beStacked` | `#grouped` | Put the series side by side in each group, or on top of each other. |
| Orientation | `beHorizontal, beVertical` | `#vertical` | Stand the bars up, or lay them along the x axis with the groups on the y axis. |
| Width | `width:` | `0.8` | Set the width of each group along the position axis (0.8 by default), shared by the bars of its series, one for all or one per group. A negative width with align: #edge puts the groups before their positions. |
| Bar gap | `barGap:` | `0` | Leave this fraction of the slot of each bar empty, half on each side, so that the bars of a group do not touch (0 by default). The groups keep their width: see width: for the space between them. |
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

Set the width of each group along the position axis (0.8 by default), shared by the bars of its series, one for all or one per group. A negative width with align: #edge puts the groups before their positions. Shown on `baseFruitSupply`.

| `width: 0.4` | `width: 0.8` | `width: 1` |
| --- | --- | --- |
| ![0.4](images/MRBarPlot-width-0.4.png) | ![0.8](images/MRBarPlot-width-0.8.png) | ![1](images/MRBarPlot-width-1.png) |

### Bar gap

Leave this fraction of the slot of each bar empty, half on each side, so that the bars of a group do not touch (0 by default). The groups keep their width: see width: for the space between them. Shown on `basePenguinAttributes`.

| `barGap: 0` | `barGap: 0.1` | `barGap: 0.3` |
| --- | --- | --- |
| ![0](images/MRBarPlot-barGap-0.png) | ![0.1](images/MRBarPlot-barGap-0.1.png) | ![0.3](images/MRBarPlot-barGap-0.3.png) |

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
