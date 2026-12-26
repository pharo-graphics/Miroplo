# Histogram weights

By default each value of a `MRHistogramPlot` adds 1 to the bar of its bin. With `weights:`, each value adds its own weight instead, so a bar is the sum of the weights of the values in its bin.

Weights are shaped like the values: one number per value for a single dataset, or one collection of numbers per dataset.

## One shape rule for the values and the weights

The histogram cuts both its values (`xValues:`) and its weights (`weights:`) into datasets with the same rule:

```smalltalk
MRHistogramPlot >> isFlat: aCollection
	^ aCollection isEmpty or: [ aCollection first isNumber ]

MRHistogramPlot >> datasetsOf: aCollection
	(self isFlat: aCollection) ifTrue: [ ^ { aCollection asArray } ].
	^ aCollection asArray collect: [ :each | each asArray ]
```

`datasetsOf:` always answers a list of datasets: a flat collection is wrapped in a one-element list, a nested one is kept as it is. The weights are then held by a `MRGivenWeights`, which always has one list per dataset (`perDataset`) and all of them end to end (`all`). Without `weights:`, the histogram holds a `MRNoWeights`, for which every value weighs 1.

## Example 1: one dataset

```smalltalk
histogram := MRHistogramPlot new.
histogram xValues: #( 1 3 ).
histogram weights: #( 2 0.5 ).
histogram binEdges: #( 0 2 4 ).
histogram counts. "#( 2 0.5 )"
```

`xValues: #( 1 3 )`: the first element, 1, is a number, so the values are flat:

```
datasets = #( #( 1 3 ) )          one dataset, wrapped
```

`weights: #( 2 0.5 )`: the same rule, so the weights are flat too:

```
perDataset = #( #( 2 0.5 ) )
all        = #( 2 0.5 )
```

When it computes, the histogram:

1. checks that the weights match the values (`checkMatch:`): one dataset on each side, and dataset 1 has 2 values and 2 weights;
2. gives the binning all the values and all the weights (`concatenated`): `#( 2 0.5 )`;
3. counts dataset 1 with its weights (`ofDataset: 1`):
   - value 1 falls in the bin 0–2 and adds its weight 2,
   - value 3 falls in the bin 2–4 and adds its weight 0.5.

The counts are `#( 2 0.5 )`.

## Example 2: two datasets

```smalltalk
histogram := MRHistogramPlot new.
histogram xValues: #( #( 1 3 ) #( 1 ) ).
histogram weights: #( #( 2 0.5 ) #( 4 ) ).
histogram binEdges: #( 0 2 4 ).
histogram counts. "#( #( 2 0.5 ) #( 4 0 ) )"
```

`xValues:`: the first element, `#( 1 3 )`, is not a number, so the values are nested:

```
datasets = #( #( 1 3 ) #( 1 ) )
```

`weights:`: nested too, kept as it is:

```
perDataset = #( #( 2 0.5 ) #( 4 ) )
all        = #( 2 0.5 4 )           the datasets end to end
```

When it computes, the histogram:

1. checks the match: 2 datasets on each side; dataset 1 has 2 values and 2 weights, dataset 2 has 1 value and 1 weight;
2. gives the binning all the values `#( 1 3 1 )` and all the weights `#( 2 0.5 4 )`: position 3 is the first value of dataset 2, and its weight is at position 3 too, so the two lists line up;
3. counts each dataset with its own weights:
   - `ofDataset: 1` is `#( 2 0.5 )`, so the counts are `#( 2 0.5 )`,
   - `ofDataset: 2` is `#( 4 )`: value 1 falls in the bin 0–2 and adds 4, so the counts are `#( 4 0 )`.

## When the weights do not fit the values

Since the values and the weights are cut the same way, the histogram can compare them. Flat weights for two datasets:

```smalltalk
MRHistogramPlot new
	xValues: #( #( 1 3 ) #( 1 ) );
	weights: #( 2 0.5 ).
```

raise `The values have 2 datasets, the weights 1`, and a dataset with more values than weights raises, for example, `Dataset 1 has 3 values and 2 weights`.
