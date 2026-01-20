struct ACTUAL{
    int FALSE;
    int TRUE;
};

struct PREDICTED{
    int PRED_FALSE;
    int PRED_TRUE;
};

struct confusionMatrix{
    ACTUAL actual;
    PREDICTED predicted;
};

bool predictNextCandle(int pred, bool &results) {
   if (pred > 1 || pred < -1) return false; // invalid pred

   int act; // actual prev candle outcome 1=BULL, -1=BEAR
   datetime predTime = iTime(Symbol(), PERIOD_CURRENT, 0);

   // Retrieve the actual outcome of the previous candle
   MqlRates rates[];
   if (CopyRates(Symbol(), PERIOD_CURRENT, 0, 2, rates) < 2) {
      Print("Error: Unable to retrieve rates.");
      return false;
   }

   // Determine the actual outcome based on the previous candle
   if (rates[1].close > rates[1].open)
      act = 1; // BULL
   else if (rates[1].close < rates[1].open)
      act = -1; // BEAR
   else
      act = 0; // NEUTRAL (no movement)

   // Compare prediction with actual outcome
   if (pred == act) {
      results = true; // Prediction was correct
      return true;
   } else {
      results = false; // Prediction was incorrect
      return true;
   }

   return false; // Default return
}