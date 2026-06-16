//+------------------------------------------------------------------+
//|                                                 CRiskManager.mqh |
//+------------------------------------------------------------------+
#property copyright "MT5 Trading Bot"
#property strict
#include "Defines.mqh"

class CRiskManager
{
private:
   double m_riskPct; int m_maxPerSymbol; int m_maxTotal;
   int m_maxConsecLoss; double m_maxDailyDD; double m_maxAccountDD;
   int m_magic; double m_dailyBal; int m_dailyDate;
   int m_consecLoss; double m_dailyLoss; ENUM_DAY_STATUS m_status;
public:
   CRiskManager() : m_riskPct(1), m_maxPerSymbol(1), m_maxTotal(3),
      m_maxConsecLoss(3), m_maxDailyDD(3), m_maxAccountDD(15),
      m_magic(EA_MAGIC), m_dailyBal(0), m_dailyDate(0),
      m_consecLoss(0), m_dailyLoss(0), m_status(DAY_ACTIVE) {}
   void Init(double r, int ps, int t, int cl, double dd, double ad, int m)
   { m_riskPct=r; m_maxPerSymbol=ps; m_maxTotal=t;
     m_maxConsecLoss=cl; m_maxDailyDD=dd; m_maxAccountDD=ad; m_magic=m; }
   void ResetDaily()
   { MqlDateTime dt; TimeCurrent(dt); int d=dt.day_of_year;
     if(m_dailyDate!=d) { m_dailyDate=d;
       m_dailyBal=AccountInfoDouble(ACCOUNT_BALANCE);
       m_consecLoss=0; m_dailyLoss=0; m_status=DAY_ACTIVE; } }


   double CalculateLotSize(string symbol, double slDist)
   { if(slDist<=0) return SymbolInfoDouble(symbol,SYMBOL_VOLUME_MIN);
     double bal=AccountInfoDouble(ACCOUNT_BALANCE);
     double risk=bal*(m_riskPct/100.0);
     double tv=SymbolInfoDouble(symbol,SYMBOL_TRADE_TICK_VALUE);
     double ts=SymbolInfoDouble(symbol,SYMBOL_TRADE_TICK_SIZE);
     double vmin=SymbolInfoDouble(symbol,SYMBOL_VOLUME_MIN);
     double vmax=SymbolInfoDouble(symbol,SYMBOL_VOLUME_MAX);
     double vstep=SymbolInfoDouble(symbol,SYMBOL_VOLUME_STEP);
     if(tv<=0||ts<=0) return vmin;
     double lots=risk/(slDist*(tv/ts));
     lots=MathFloor(lots/vstep)*vstep;
     return NormalizeDouble(MathMax(vmin,MathMin(vmax,lots)),2); }
   bool CanOpenTrade(string symbol)
   { if(m_status!=DAY_ACTIVE) return false;
     double bal=AccountInfoDouble(ACCOUNT_BALANCE);
     double eq=AccountInfoDouble(ACCOUNT_EQUITY);
     if(bal>0 && ((bal-eq)/bal)*100>=m_maxAccountDD){m_status=DAY_STOPPED_MAX; return false;}
     if(m_dailyBal>0 && ((m_dailyBal-bal)/m_dailyBal)*100>=m_maxDailyDD){m_status=DAY_STOPPED_DD; return false;}
     if(m_consecLoss>=m_maxConsecLoss){m_status=DAY_STOPPED_LOSS; return false;}
     if(CountPos(symbol)>=m_maxPerSymbol) return false;
     if(CountPos("")>=m_maxTotal) return false;
     return true; }
   void RecordTradeResult(double p)
   { if(p<0){m_consecLoss++;m_dailyLoss+=MathAbs(p);} else m_consecLoss=0; }
   double GetAccountDrawdown()
   { double b=AccountInfoDouble(ACCOUNT_BALANCE);
     double e=AccountInfoDouble(ACCOUNT_EQUITY);
     if(b<=0) return 100; return ((b-e)/b)*100; }
   bool IsTradingAllowed() { return m_status==DAY_ACTIVE; }
private:
   int CountPos(string s)
   { int c=0; for(int i=PositionsTotal()-1;i>=0;i--)
     { ulong t=PositionGetTicket(i); if(t<=0) continue;
       if(PositionGetInteger(POSITION_MAGIC)!=m_magic) continue;
       if(s==""||PositionGetString(POSITION_SYMBOL)==s) c++; }
     return c; }
};
