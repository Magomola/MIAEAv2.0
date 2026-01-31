#include "trainDataMiner.mqh"



struct crtCandle{
    int wickSize; //Relative wick size in %
    int candleRange; //Relative candle range (using ATR)
    double atr; //Average True Range size   
    int atrPeriod; //ATR period
    double c2Range; //Turtle-souped candle (index2) range
    double c1Range; //crt candle (index1) range

};


class CCRT{
    private:
    crtCandle pCrtCandle;    
    MqlRates rates[];

    public:
    CCRT(){};
    ~CCRT(){};

    //GETTERS

    //SETTERS
    void setAtrPeriod(int atrPeriod){
        pCrtCandle.atrPeriod=atrPeriod;

    }

     

    //METHODS
    bool touchedExtremes(int flag=0){ //Check if the previous candle's extremes are outside its prev candle's extremes
        //safeguard
        if(flag<-1||flag>1){
            Print("INVALID PARAMETERS: ",flag," was not recognized. Value set to 0");
            flag=NULL;
        } //

        
        CopyRates(_Symbol, _Period, 0, 3, rates);
        ArraySetAsSeries(rates,true);
        
        if(flag==0){
           if(rates[1].high > rates[2].high || rates[1].low < rates[2].low){ //raw crt pattern
            return true;
            }
        }
        else{
            if(flag==1) return rates[1].low<rates[2].low; //sellside taken
            else return rates[1].high>rates[2].high; //buyside taken
        }
        
    return false;
    }

    bool touchedExtremes(double liquiditySwept){
        
        CopyRates(_Symbol, _Period, 0, 3, rates);
        ArraySetAsSeries(rates,true);

        if(rates[0].high > liquiditySwept && rates[0].low < liquiditySwept){ //raw crt pattern
            Print("Liquidity at ",liquiditySwept," swept!");
            return true;
        }
    return false;
    }
    
    bool closedInsideRange(){

        CopyRates(_Symbol, _Period, 0, 3, rates);
        ArraySetAsSeries(rates,true);

        if(rates[1].close < rates[2].high && rates[1].close > rates[2].low){
            return true;
        }
    return false;
    }

    void crtPattern(bool &isCrt,int flag=0){ //Check if the current candle is a CRT pattern
        isCrt = false;
        if(touchedExtremes(flag) && closedInsideRange()){
            //call the tester() to call count and log the train data
            pCrtCandle.c1Range = rates[1].high-rates[0].low;
            isCrt=true;
            //try to run through some logic to filter the parameters according to the model 
            //before affirm {isSignal}
        }    
    }


};

//GLOBALS
CCRT crt;
static bool isCrt;
MqlRates rates[];
MqlDateTime time;

datetime lastCrtTime;
int lastCrtIndex;
int crtCount=0;
int weeklyCrt[];
static int lastThursday=-1;
//int thursdayCount=0;


int OnInit(){
    lastCrtTime = 0;
    lastCrtIndex = 0;
    isCrt=false;
return INIT_SUCCEEDED;
}

void OnTick(void){
//updating the GLOBALS
   TimeCurrent(time);
   CopyRates(Symbol(),PERIOD_CURRENT,0,5,rates);
   ArraySetAsSeries(rates,true);
   crt.crtPattern(isCrt);
   if(isCrt&&(lastCrtTime!=rates[0].time)){
      crtCount++;
      Alert("CRT found at ",rates[0].open);
      lastCrtTime=rates[0].time;
    }
   
   if(time.day_of_week==4 && lastThursday!=time.day_of_year){
      ArrayResize(weeklyCrt,ArraySize(weeklyCrt)+1);
      weeklyCrt[ArraySize(weeklyCrt)-1]=crtCount;
      Print("week no.",ArraySize(weeklyCrt)," has ended with ",weeklyCrt[ArraySize(weeklyCrt)-1]," CRTS");
      crtCount=0;
      Print("\nReseting the count");
      //reset the THURSDAY check
      lastThursday=time.day_of_year;
   }
         
}

void OnDeinit(const int reason){
   Print(weeklyCrt[0]);
   ArrayPrint(weeklyCrt);

}