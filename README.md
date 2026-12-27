<p align="center">
  <img alt="Miroplo" src="doc/logo/miroplo-logo.svg" width="220" />
</p>

# Miroplo

<a href="https://www.pharo.org">
    <img alt="Pharo" src="https://img.shields.io/static/v1?style=for-the-badge&message=Pharo&color=3297d4&logo=Harbor&logoColor=FFFFFF&label=" />
</a>

Pay attention this is a proof of concept. We are not sure to keep it. 

A matplotlib-like plotting library for [Bloc](https://github.com/pharo-graphics/Bloc): figures, axes and plotters
for pie charts, histograms, scatter plots, line plots and box plots, with interactive patches and SVG, PDF and
PNG export.  Main design is based on matplotlib but we will revise. .

Plan:
- get the important plots
- refactor, refactor, refactor by confronting with Roassal.
- separate DSL from core entities.
- Avoid dsl inside strings.
- Minimize isNil, exception, asArray
- More pharoism
- Get uniform options such as beHorizontal, beVertical
- Legend as a first class object
- More metadescription


Miroplo depends on [Bloc](https://github.com/pharo-graphics/Bloc) and [Rainbows](https://github.com/pharo-graphics/Rainbows), which holds the color palettes.

## Gallery

Four charts per plotter; each name links to the page of the plotter, with its API, parameters and examples.

### [MRBarPlot](doc/MRBarPlot.md)

![MRBarPlot](doc/images/overview-MRBarPlot.png)

### [MRHistogramPlot](doc/MRHistogramPlot.md)

![MRHistogramPlot](doc/images/overview-MRHistogramPlot.png)

### [MRLinePlot](doc/MRLinePlot.md)

![MRLinePlot](doc/images/overview-MRLinePlot.png)

### [MRScatterPlot](doc/MRScatterPlot.md)

![MRScatterPlot](doc/images/overview-MRScatterPlot.png)

### [MRDotIntervalPlot](doc/MRDotIntervalPlot.md)

![MRDotIntervalPlot](doc/images/overview-MRDotIntervalPlot.png)

### [MRDumbbellPlot](doc/MRDumbbellPlot.md)

![MRDumbbellPlot](doc/images/overview-MRDumbbellPlot.png)

### [MRStairsPlot](doc/MRStairsPlot.md)

![MRStairsPlot](doc/images/overview-MRStairsPlot.png)

### [MRStemPlot](doc/MRStemPlot.md)

![MRStemPlot](doc/images/overview-MRStemPlot.png)

### [MRFillBetweenPlot](doc/MRFillBetweenPlot.md)

![MRFillBetweenPlot](doc/images/overview-MRFillBetweenPlot.png)

### [MRStackPlot](doc/MRStackPlot.md)

![MRStackPlot](doc/images/overview-MRStackPlot.png)

### [MRDensityPlot](doc/MRDensityPlot.md)

![MRDensityPlot](doc/images/overview-MRDensityPlot.png)

### [MRViolinPlot](doc/MRViolinPlot.md)

![MRViolinPlot](doc/images/overview-MRViolinPlot.png)

### [MRBoxPlot](doc/MRBoxPlot.md)

![MRBoxPlot](doc/images/overview-MRBoxPlot.png)

### [MRErrorBarPlot](doc/MRErrorBarPlot.md)

![MRErrorBarPlot](doc/images/overview-MRErrorBarPlot.png)

### [MRHeatmapPlot](doc/MRHeatmapPlot.md)

![MRHeatmapPlot](doc/images/overview-MRHeatmapPlot.png)

### [MRHexbinPlot](doc/MRHexbinPlot.md)

![MRHexbinPlot](doc/images/overview-MRHexbinPlot.png)

### [MRKiviatPlot](doc/MRKiviatPlot.md)

![MRKiviatPlot](doc/images/overview-MRKiviatPlot.png)

### [MRPiePlot](doc/MRPiePlot.md)

![MRPiePlot](doc/images/overview-MRPiePlot.png)

## Loading

```smalltalk
Metacello new
	mvs;
	baseline: 'Miroplo';
	repository: 'github://pharo-graphics/Miroplo:master/src';
	load.
```

To load the library without its tests, replace `load` with `load: 'Core'`.

## If you want to depend on it

```smalltalk
spec
	baseline: 'Miroplo'
	with: [ spec repository: 'github://pharo-graphics/Miroplo:master/src' ].
```

----

> The best way to predict the future is to do it!
> Less talking more doing.
> Stéphane Ducasse
