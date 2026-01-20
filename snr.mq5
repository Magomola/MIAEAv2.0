//+------------------------------------------------------------------+
//|                                                          snr.mq5 |
//|                                  Copyright 2026, MetaQuotes Ltd. |
//|                                             https://www.mql5.com |
//+------------------------------------------------------------------+
#property copyright "Copyright 2026, MetaQuotes Ltd."
#property link      "https://www.mql5.com"
#property version   "1.00"


//INPUT PARAMETER
input ENUM_TIMEFRAMES xtf; // Primary TF
input ENUM_TIMEFRAMES ztf; // Secondary TF
input bool bodyClosure; //BoS mode
input bool lowHangingFruits; //tp mode


//GLOBALS
int bias=0; //1=BULL -1=BEAR
int orderFlow=0; //1=BULL -1=BEAR
double eq50; //Equilibrium of the price leg
double swingh; //swing high
double swingl; //swing low

int setups; // temp tracking

MqlRates rates[]; //for xtf //primary tf
MqlRates rates1[]; //for ztf //secondary tf

//METHODOLOGY IN BRIEF 
 //Allign thyself with {bias}
  //look for opportunities ONLY in deep retracement BEYOND {eq50}
   //Opportunities only can and maybe one of the following
     //{iFVG} || failureOB{cisd} || {bos} 
   //that's only time allowed to {gotoLTF}
     //in LTF look for:
     //failure to make successive swings {2fa} || {bos} followed by turn candle 
     //all of above SHOULD EITHER be BEYOND {eq50} OR recent tapped {eq50}
   // SL Placement SHOULD be EITHER beyond LTF prev swing OR extremes of the prev candle
   // TP CAN be either at HTF eq {lowHangingFruits} OR HTF swing

// OPTIMIZATION 
  //The model should be optimized to provide much more frequently signals 
  // WINRATE second
  // ofcourse it might be at the expense of RR

//HELPER FUNCTIONS
namespace helper{
bool isSwing(int idx, int bias=0){
  if(bias!=0){
    //kumekucha
    if(bias==1){
      return(
      rates[idx].low<rates[idx+1].low &&
      rates[idx].low<rates[idx-1].low);
    } 
    else if(bias==-1){
      return(rates[idx].high>rates[idx+1].high &&
      rates[idx].high>rates[idx-1].high);
    }
  }

  else{ //no bias
    if(rates[idx].high>rates[idx+1].high &&
      rates[idx].high>rates[idx-1].high){
      //swingh
      return true;
      }
    else if(rates[idx].low<rates[idx+1].low &&
      rates[idx].low<rates[idx-1].low){
      //swingl
      return true;
      }
  }
  //else
return false;
}


bool isBos(bool bodyClosure, int bias =0){ //Break of Structure
  if(bias == 0){ //no bias
    if(bodyClosure==true){ //have bodyClosure
      if(rates[1].close<swingl || rates[1].close>swingh){return true;}
    }
    else if(bodyClosure==false){ //no bodyClosure
      if(rates[0].low<swingl || rates[0].high>swingh){return true;}
    }  
  }


  else if(bias!=0){ //have bias
    if(bodyClosure==true){ //have bodyClosure
      return bias>0 ? rates[1].close>swingh : rates[1].close<swingl; 
    }
    else if(bodyClosure==false){ //no bodyClosure
      return bias>0 ? rates[0].high>swingh : rates[0].low<swingl;
    }
  }


return false;
}

}//end of namespace:: HELPER


//+------------------------------------------------------------------+
//| Expert initialization function                                   |
//+------------------------------------------------------------------+
int OnInit()
  {
//////---
   
   if ((xtf==ztf)||(xtf<ztf)){
    Alert("you need at least two distinct preferred TF");
    return (INIT_PARAMETERS_INCORRECT);
   }
   //lookback();
//---
   return(INIT_SUCCEEDED);
  }
//+------------------------------------------------------------------+
//| Expert deinitialization function                                 |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
//---
 Print("Number of setups: ",setups);
   
  }
//+------------------------------------------------------------------+
//| Expert tick function                                             |
//+------------------------------------------------------------------+
void OnTick()
  {
//---
    //Rates for XTF
    CopyRates(Symbol(),xtf,0,25,rates);
    ArraySetAsSeries(rates,true);
    //Rates for ZTF
    CopyRates(Symbol(),ztf,0,25,rates1);
    ArraySetAsSeries(rates1,true);
   
    if(swingl==0 || swingh==0){
    lookback();}
   //Alert("swingh: || swingl: ",swingh,swingl);
   Comment("Swingh:",swingh,"\nSwingl:",swingl,"\neq50:",eq50,"\norderFlow:",orderFlow,"\nbias:",bias);
  }
//+------------------------------------------------------------------+
//
//bool lookback(){
//  // FIND A BETTER && SHORTER WAY FOR THIS
//  //like checking the ihighest Vs iLowest before running the loop
//  for(int i=0;i<20;i++){
//    if(helper::isSwing(i,1)){ //first presented swing low
//      //checking whether its below the current price
//      if(rates[i].low<rates[0].low){
//        //qualified as swingl
//        swingl=rates[i].low;
//        //looking for swingh
//        for(int i=0;i<20;i++){
//          if(helper::isSwing(i,-1)){
//            if(rates[i].high>rates[0].high){
//              swingh=rates[i].high;
//              return true;  
//            //break
//            }
//          }
//      }
//    }
//    
//    
//    }
//  
//}
//return false;
//}

//GEMINI 
bool lookback() {
    // 1. Ensure we have enough data to check 20 bars
    if(ArraySize(rates) < 20) return false;

    int swingL_index = -1;
    int swingH_index = -1;

    // 2. Find the Swing Low first
    for(int i = 2; i < 20; i++) { // Start at 2 to avoid current forming bar
        if(helper::isSwing(i, 1)) {
            if(rates[i].low < rates[0].low) {
                swingL_index = i;
                break; // Exit once first swing low is found
            }
        }
    }

    // 3. If Low found, look for High (using a different counter 'j')
    if(swingL_index != -1) {
        for(int j = 2; j < 20; j++) {
            if(helper::isSwing(j, -1)) {
                if(rates[j].high > rates[0].high) {
                    swingH_index = j;
                    
                    // Assign global variables
                    swingl = rates[swingL_index].low;
                    swingh = rates[swingH_index].high;
                    return true;
                }
            }
        }
    }

    return false;
}
//GEMINI

bool isCisd(){ //change in state of delivery


return false;
}

void gotoLTF(int bias, ENUM_TIMEFRAMES ztf){
  Comment("ZINGATIA LTF!!");

  if(bias==1){
    //look for bullish pattern
  }
  else if(bias==-1){
    //look for bearish pattern
  }

}

bool signal(){




return false;
}