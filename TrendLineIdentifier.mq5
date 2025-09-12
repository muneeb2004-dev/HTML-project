//+------------------------------------------------------------------+
//|                                           TrendLineIdentifier.mq5 |
//|                                                                    |
//|                                     Trend Line Identifier Indicator |
//+------------------------------------------------------------------+
#property copyright "TrendLineIdentifier"
#property link      ""
#property version   "1.00"
#property indicator_chart_window
#property indicator_buffers 0
#property indicator_plots   0

//--- input parameters
input int    SwingPeriod = 5;      // Period for swing detection
input int    BarsToAnalyze = 1000; // Number of bars to analyze
input color  UpTrendColor = clrGreen;   // Uptrend line color
input color  DownTrendColor = clrRed;   // Downtrend line color
input int    LineWidth = 2;         // Line width

//--- global variables
struct SwingPoint
{
   datetime time;
   double   price;
   int      barIndex;
   bool     isHigh;  // true for swing high, false for swing low
};

SwingPoint swingPoints[];
int swingPointsCount = 0;

//+------------------------------------------------------------------+
//| Custom indicator initialization function                         |
//+------------------------------------------------------------------+
int OnInit()
{
   //--- indicator buffers mapping
   ArrayResize(swingPoints, 1000);
   swingPointsCount = 0;
   
   return(INIT_SUCCEEDED);
}

//+------------------------------------------------------------------+
//| Custom indicator iteration function                              |
//+------------------------------------------------------------------+
int OnCalculate(const int rates_total,
                const int prev_calculated,
                const datetime &time[],
                const double &open[],
                const double &high[],
                const double &low[],
                const double &close[],
                const long &tick_volume[],
                const long &volume[],
                const int &spread[])
{
   //--- check for minimum bars
   if(rates_total < SwingPeriod * 2 + 3)
      return(0);
      
   //--- detect swing points
   DetectSwingPoints(rates_total, time, high, low);
   
   //--- check for trends and draw lines
   CheckUpTrend();
   CheckDownTrend();
   
   return(rates_total);
}

//+------------------------------------------------------------------+
//| Detect swing highs and lows                                     |
//+------------------------------------------------------------------+
void DetectSwingPoints(int rates_total, const datetime &time[], const double &high[], const double &low[])
{
   swingPointsCount = 0;
   
   int startBar = MathMin(rates_total - 1, BarsToAnalyze);
   
   for(int i = startBar - SwingPeriod; i >= SwingPeriod; i--)
   {
      // Check for swing high
      bool isSwingHigh = true;
      for(int j = 1; j <= SwingPeriod; j++)
      {
         if(high[i] <= high[i + j] || high[i] <= high[i - j])
         {
            isSwingHigh = false;
            break;
         }
      }
      
      if(isSwingHigh)
      {
         swingPoints[swingPointsCount].time = time[i];
         swingPoints[swingPointsCount].price = high[i];
         swingPoints[swingPointsCount].barIndex = i;
         swingPoints[swingPointsCount].isHigh = true;
         swingPointsCount++;
      }
      
      // Check for swing low
      bool isSwingLow = true;
      for(int j = 1; j <= SwingPeriod; j++)
      {
         if(low[i] >= low[i + j] || low[i] >= low[i - j])
         {
            isSwingLow = false;
            break;
         }
      }
      
      if(isSwingLow)
      {
         swingPoints[swingPointsCount].time = time[i];
         swingPoints[swingPointsCount].price = low[i];
         swingPoints[swingPointsCount].barIndex = i;
         swingPoints[swingPointsCount].isHigh = false;
         swingPointsCount++;
      }
   }
}

//+------------------------------------------------------------------+
//| Check for uptrend (3 consecutive higher lows)                   |
//+------------------------------------------------------------------+
void CheckUpTrend()
{
   // Find swing lows only
   SwingPoint lows[];
   int lowsCount = 0;
   
   // Collect all swing lows
   for(int i = 0; i < swingPointsCount; i++)
   {
      if(!swingPoints[i].isHigh)
      {
         ArrayResize(lows, lowsCount + 1);
         lows[lowsCount] = swingPoints[i];
         lowsCount++;
      }
   }
   
   // Sort lows by time (most recent first)
   for(int i = 0; i < lowsCount - 1; i++)
   {
      for(int j = i + 1; j < lowsCount; j++)
      {
         if(lows[i].barIndex > lows[j].barIndex)
         {
            SwingPoint temp = lows[i];
            lows[i] = lows[j];
            lows[j] = temp;
         }
      }
   }
   
   // Check for 3 consecutive higher lows
   if(lowsCount >= 3)
   {
      for(int i = 0; i <= lowsCount - 3; i++)
      {
         // Check if we have 3 consecutive higher lows
         if(lows[i + 1].price > lows[i].price && 
            lows[i + 2].price > lows[i + 1].price)
         {
            // Draw trendline from oldest to most recent
            string lineName = "UpTrendLine_" + IntegerToString(lows[i].barIndex) + "_" + IntegerToString(lows[i + 2].barIndex);
            
            // Delete existing line if it exists
            ObjectDelete(0, lineName);
            
            // Create new trendline
            ObjectCreate(0, lineName, OBJ_TREND, 0, 
                        lows[i].time, lows[i].price,
                        lows[i + 2].time, lows[i + 2].price);
            
            ObjectSetInteger(0, lineName, OBJPROP_COLOR, UpTrendColor);
            ObjectSetInteger(0, lineName, OBJPROP_WIDTH, LineWidth);
            ObjectSetInteger(0, lineName, OBJPROP_STYLE, STYLE_SOLID);
            ObjectSetInteger(0, lineName, OBJPROP_RAY_RIGHT, true);
            
            // Only draw the most recent valid uptrend
            break;
         }
      }
   }
}

//+------------------------------------------------------------------+
//| Check for downtrend (3 consecutive lower highs)                 |
//+------------------------------------------------------------------+
void CheckDownTrend()
{
   // Find swing highs only
   SwingPoint highs[];
   int highsCount = 0;
   
   // Collect all swing highs
   for(int i = 0; i < swingPointsCount; i++)
   {
      if(swingPoints[i].isHigh)
      {
         ArrayResize(highs, highsCount + 1);
         highs[highsCount] = swingPoints[i];
         highsCount++;
      }
   }
   
   // Sort highs by time (most recent first)
   for(int i = 0; i < highsCount - 1; i++)
   {
      for(int j = i + 1; j < highsCount; j++)
      {
         if(highs[i].barIndex > highs[j].barIndex)
         {
            SwingPoint temp = highs[i];
            highs[i] = highs[j];
            highs[j] = temp;
         }
      }
   }
   
   // Check for 3 consecutive lower highs
   if(highsCount >= 3)
   {
      for(int i = 0; i <= highsCount - 3; i++)
      {
         // Check if we have 3 consecutive lower highs
         if(highs[i + 1].price < highs[i].price && 
            highs[i + 2].price < highs[i + 1].price)
         {
            // Draw trendline from oldest to most recent
            string lineName = "DownTrendLine_" + IntegerToString(highs[i].barIndex) + "_" + IntegerToString(highs[i + 2].barIndex);
            
            // Delete existing line if it exists
            ObjectDelete(0, lineName);
            
            // Create new trendline
            ObjectCreate(0, lineName, OBJ_TREND, 0, 
                        highs[i].time, highs[i].price,
                        highs[i + 2].time, highs[i + 2].price);
            
            ObjectSetInteger(0, lineName, OBJPROP_COLOR, DownTrendColor);
            ObjectSetInteger(0, lineName, OBJPROP_WIDTH, LineWidth);
            ObjectSetInteger(0, lineName, OBJPROP_STYLE, STYLE_SOLID);
            ObjectSetInteger(0, lineName, OBJPROP_RAY_RIGHT, true);
            
            // Only draw the most recent valid downtrend
            break;
         }
      }
   }
}

//+------------------------------------------------------------------+
//| Custom indicator deinitialization function                      |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
{
   // Clean up any objects created by this indicator
   for(int i = ObjectsTotal(0) - 1; i >= 0; i--)
   {
      string objName = ObjectName(0, i);
      if(StringFind(objName, "UpTrendLine_") >= 0 || StringFind(objName, "DownTrendLine_") >= 0)
      {
         ObjectDelete(0, objName);
      }
   }
}