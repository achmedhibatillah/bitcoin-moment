#property indicator_chart_window
#property indicator_buffers 2
#property indicator_plots   2

#property indicator_label1  "BullishMomentum"
#property indicator_type1   DRAW_ARROW
#property indicator_color1  clrLime
#property indicator_width1  2

#property indicator_label2  "BearishMomentum"
#property indicator_type2   DRAW_ARROW
#property indicator_color2  clrRed
#property indicator_width2  2

input double MinBodyFactor = 1.5;
input int LookbackBody = 10;
input double ArrowDistance = 50;

double BullBuffer[];
double BearBuffer[];

int OnInit()
{
   SetIndexBuffer(0, BullBuffer, INDICATOR_DATA);
   SetIndexBuffer(1, BearBuffer, INDICATOR_DATA);

   PlotIndexSetInteger(0, PLOT_ARROW, 233);
   PlotIndexSetInteger(1, PLOT_ARROW, 234);

   return(INIT_SUCCEEDED);
}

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
   int start = MathMax(prev_calculated - 1, LookbackBody);

   for(int i = start; i < rates_total; i++)
   {
      BullBuffer[i] = EMPTY_VALUE;
      BearBuffer[i] = EMPTY_VALUE;

      double sum = 0;
      for(int k = 1; k <= LookbackBody; k++)
         sum += MathAbs(close[i-k] - open[i-k]);

      double avgBody = sum / LookbackBody;
      double body    = MathAbs(close[i] - open[i]);

      bool bullish = close[i] > open[i];
      bool bearish = close[i] < open[i];

      if(body >= avgBody * MinBodyFactor)
      {
         if(bullish)
            BullBuffer[i] = low[i] - ArrowDistance;
         else if(bearish)
            BearBuffer[i] = high[i] + ArrowDistance;
      }
   }

   return(rates_total);
}
