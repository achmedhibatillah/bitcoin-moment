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
    if(rates_total < LookbackBody + 1) return(0);

    double sum = 0;
    for(int k = 1; k <= LookbackBody; k++)
        sum += MathAbs(close[rates_total-1-k] - open[rates_total-1-k]);
    double avgBody = sum / LookbackBody;

    BullBuffer[rates_total-1] = EMPTY_VALUE;
    BearBuffer[rates_total-1] = EMPTY_VALUE;

    double body = MathAbs(close[rates_total-1] - open[rates_total-1]);
    bool bullish = close[rates_total-1] > open[rates_total-1];
    bool bearish = close[rates_total-1] < open[rates_total-1];

    if(body >= avgBody * MinBodyFactor)
    {
        double totalHeight = high[rates_total-1] - low[rates_total-1];
        double upperWickOpen = high[rates_total-1] - open[rates_total-1];
        double upperWickClose = high[rates_total-1] - close[rates_total-1];
        double lowerWickOpen = open[rates_total-1] - low[rates_total-1];
        double lowerWickClose = close[rates_total-1] - low[rates_total-1];

        double upperWickCombined = upperWickOpen + upperWickClose;
        double lowerWickCombined = lowerWickOpen + lowerWickClose;

        if(upperWickCombined <= 0.25 * totalHeight && lowerWickCombined <= 0.25 * totalHeight)
        {
            if(bullish)
                BullBuffer[rates_total-1] = low[rates_total-1] - ArrowDistance;
            else if(bearish)
                BearBuffer[rates_total-1] = high[rates_total-1] + ArrowDistance;
        }
    }

    return(rates_total);
}
