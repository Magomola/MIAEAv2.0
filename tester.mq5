//+------------------------------------------------------------------+
//|                                              CandlePredictor.mq5 |
//+------------------------------------------------------------------+
#property strict

// Variables to hold statistics
int TotalPredictions = 0;
int CorrectPredictions = 0;

// Internal state tracking
datetime lastBarTime = 0;
int lastPrediction = 0; // 0: None, 1: Bullish, -1: Bearish

//+------------------------------------------------------------------+
//| Expert initialization function                                   |
//+------------------------------------------------------------------+
int OnInit() {
   lastBarTime = iTime(_Symbol, _Period, 0);
   return(INIT_SUCCEEDED);
}

//+------------------------------------------------------------------+
//| Expert deinitialization function                                 |
//+------------------------------------------------------------------+
void OnDeinit(const int reason) {
   double accuracy = (TotalPredictions > 0) ? ((double)CorrectPredictions / TotalPredictions) * 100 : 0;
   
   Print("--- Prediction Results ---");
   Print("Total Predictions: ", TotalPredictions);
   Print("Correct Hits: ", CorrectPredictions);
   PrintFormat("Accuracy: %.2f%%", accuracy);
   Print("--------------------------");
}

//+------------------------------------------------------------------+
//| Expert tick function                                             |
//+------------------------------------------------------------------+
void OnTick() {
   datetime currentTime = iTime(_Symbol, _Period, 0);
   
   // Check if a new candle has just opened
   if(currentTime != lastBarTime) {
      
      // 1. EVALUATE PREVIOUS PREDICTION (if one exists)
      if(lastPrediction != 0) {
         TotalPredictions++;
         double prevClose = iClose(_Symbol, _Period, 1);
         double prevOpen  = iOpen(_Symbol, _Period, 1);
         
         // Did the candle close in the direction we predicted?
         if((lastPrediction == 1 && prevClose > prevOpen) || 
            (lastPrediction == -1 && prevClose < prevOpen)) {
            CorrectPredictions++;
         }
      }

      // 2. MAKE NEW PREDICTION for the current candle
      // We look at Candle 1 (just closed) vs Candle 2 (the one before it)
      double close1 = iClose(_Symbol, _Period, 1);
      double open1  = iOpen(_Symbol, _Period, 1);
      double high2  = iHigh(_Symbol, _Period, 2);
      double low2   = iLow(_Symbol, _Period, 2);
      double close2 = iClose(_Symbol, _Period, 2);
      double open2  = iOpen(_Symbol, _Period, 2);
      
      
      bool isBullish2 = (close2 > open2);

      // LOGIC: Closed beyond extremes -> Continuation
      if(close1 > high2) {
         lastPrediction = 1; // Predict Bullish
      }
      else if(close1 < low2) {
         lastPrediction = -1; // Predict Bearish
      }
      // LOGIC: Failed to break extremes -> Reverse from Candle 1's direction
      else {
         lastPrediction = isBullish2 ? -1 : 1; 
      }

      lastBarTime = currentTime;
   }
   
   Comment("Last Prediction: ",lastPrediction,"\nCorrect Predictions: ",CorrectPredictions);
}