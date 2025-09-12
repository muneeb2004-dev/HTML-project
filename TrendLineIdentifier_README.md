# TrendLineIdentifier.mq5 Documentation

## Overview
The TrendLineIdentifier.mq5 is a MetaTrader 5 custom indicator that automatically identifies and draws trend lines based on swing points analysis.

## Features

### Uptrend Detection
- Identifies 3 consecutive higher lows
- Each subsequent low must be higher than the previous low
- Draws a green trend line connecting the oldest and most recent higher low

### Downtrend Detection  
- Identifies 3 consecutive lower highs
- Each subsequent high must be lower than the previous high
- Draws a red trend line connecting the oldest and most recent lower high

## Input Parameters
- **SwingPeriod**: Period for swing point detection (default: 5)
- **BarsToAnalyze**: Number of bars to analyze (default: 1000)
- **UpTrendColor**: Color for uptrend lines (default: Green)
- **DownTrendColor**: Color for downtrend lines (default: Red)
- **LineWidth**: Width of trend lines (default: 2)

## Key Functions

### CheckUpTrend()
- Finds all swing lows in the analyzed period
- Sorts them chronologically
- Identifies sequences of 3 consecutive higher lows
- Draws trend line from oldest to most recent point

### CheckDownTrend()
- Finds all swing highs in the analyzed period
- Sorts them chronologically  
- Identifies sequences of 3 consecutive lower highs
- Draws trend line from oldest to most recent point

### DetectSwingPoints()
- Identifies swing highs and lows using the specified period
- A swing high/low must be the highest/lowest point within the SwingPeriod on both sides

## Installation
1. Copy TrendLineIdentifier.mq5 to your MetaTrader 5 Indicators folder
2. Compile the indicator in MetaEditor
3. Apply to any chart

## Usage
- The indicator will automatically detect trends and draw lines
- Lines extend to the right to show potential future trend direction
- Only the most recent valid trend in each direction is displayed