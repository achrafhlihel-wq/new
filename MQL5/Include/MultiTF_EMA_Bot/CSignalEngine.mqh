//+------------------------------------------------------------------+
//|                                                CSignalEngine.mqh |
//+------------------------------------------------------------------+
#property copyright "MT5 Trading Bot"
#property strict
#include "Defines.mqh"

class CSignalEngine
{
private:
   int m_hEMA200, m_hEMA20, m_hEMA50, m_hRSI, m_hATR;
   string m_sym; double m_rsiBuy, m_rsiSell, m_atrMult, m_rr;
   ENUM_TIMEFRAMES m_tfTrend, m_tfEntry;
   double m_e200[], m_ef[], m_es[], m_rsi[], m_atr[];
public:
   CSignalEngine() : m_hEMA200(INVALID_HANDLE), m_hEMA20(INVALID_HANDLE),
      m_hEMA50(INVALID_HANDLE), m_hRSI(INVALID_HANDLE), m_hATR(INVALID_HANDLE) {}
   ~CSignalEngine() { Release(); }
   bool Init(string sym, ENUM_TIMEFRAMES tfT, ENUM_TIMEFRAMES tfE,
             int emaT, int emaF, int emaS, int rsiP, int atrP,
             double rsiB, double rsiS, double atrM, double rr)
   { m_sym=sym; m_tfTrend=tfT; m_tfEntry=tfE;
     m_rsiBuy=rsiB; m_rsiSell=rsiS; m_atrMult=atrM; m_rr=rr;
     m_hEMA200=iMA(sym,tfT,emaT,0,MODE_EMA,PRICE_CLOSE);
     m_hEMA20=iMA(sym,tfE,emaF,0,MODE_EMA,PRICE_CLOSE);
     m_hEMA50=iMA(sym,tfE,emaS,0,MODE_EMA,PRICE_CLOSE);
     m_hRSI=iRSI(sym,tfE,rsiP,PRICE_CLOSE);
     m_hATR=iATR(sym,tfE,atrP);
     if(m_hEMA200==INVALID_HANDLE||m_hEMA20==INVALID_HANDLE||
        m_hEMA50==INVALID_HANDLE||m_hRSI==INVALID_HANDLE||
        m_hATR==INVALID_HANDLE) return false;
     ArraySetAsSeries(m_e200,true); ArraySetAsSeries(m_ef,true);
     ArraySetAsSeries(m_es,true); ArraySetAsSeries(m_rsi,true);
     ArraySetAsSeries(m_atr,true); return true; }


   ENUM_TREND_DIR GetTrend()
   { if(CopyBuffer(m_hEMA200,0,1,1,m_e200)<1) return TREND_NONE;
     double c[]; ArraySetAsSeries(c,true);
     if(CopyClose(m_sym,m_tfTrend,1,1,c)<1) return TREND_NONE;
     if(c[0]>m_e200[0]) return TREND_BULLISH;
     if(c[0]<m_e200[0]) return TREND_BEARISH;
     return TREND_NONE; }
   ENUM_SIGNAL_TYPE CheckSignal()
   { if(CopyBuffer(m_hEMA20,0,1,3,m_ef)<3) return SIGNAL_NONE;
     if(CopyBuffer(m_hEMA50,0,1,3,m_es)<3) return SIGNAL_NONE;
     if(CopyBuffer(m_hRSI,0,1,1,m_rsi)<1) return SIGNAL_NONE;
     if(CopyBuffer(m_hATR,0,1,1,m_atr)<1) return SIGNAL_NONE;
     double cl[]; ArraySetAsSeries(cl,true);
     if(CopyClose(m_sym,m_tfEntry,1,1,cl)<1) return SIGNAL_NONE;
     ENUM_TREND_DIR tr=GetTrend(); if(tr==TREND_NONE) return SIGNAL_NONE;
     bool bullX=(m_ef[1]<=m_es[1])&&(m_ef[0]>m_es[0]);
     bool bearX=(m_ef[1]>=m_es[1])&&(m_ef[0]<m_es[0]);
     if(tr==TREND_BULLISH&&bullX&&m_rsi[0]>m_rsiBuy
        &&cl[0]>m_ef[0]&&cl[0]>m_es[0]) return SIGNAL_BUY;
     if(tr==TREND_BEARISH&&bearX&&m_rsi[0]<m_rsiSell
        &&cl[0]<m_ef[0]&&cl[0]<m_es[0]) return SIGNAL_SELL;
     return SIGNAL_NONE; }
   double GetATR() { double a[]; ArraySetAsSeries(a,true);
     if(CopyBuffer(m_hATR,0,1,1,a)<1) return 0; return a[0]; }
   double GetSLDistance() { return GetATR()*m_atrMult; }
   double GetStopLoss(ENUM_SIGNAL_TYPE s, double e)
   { double d=GetSLDistance(); int dg=(int)SymbolInfoInteger(m_sym,SYMBOL_DIGITS);
     return (s==SIGNAL_BUY)?NormalizeDouble(e-d,dg):NormalizeDouble(e+d,dg); }
   double GetTakeProfit(ENUM_SIGNAL_TYPE s, double e, double sl)
   { double d=MathAbs(e-sl); int dg=(int)SymbolInfoInteger(m_sym,SYMBOL_DIGITS);
     return (s==SIGNAL_BUY)?NormalizeDouble(e+d*m_rr,dg):NormalizeDouble(e-d*m_rr,dg); }
   string GetSymbol() { return m_sym; }
private:
   void Release()
   { if(m_hEMA200!=INVALID_HANDLE) IndicatorRelease(m_hEMA200);
     if(m_hEMA20!=INVALID_HANDLE) IndicatorRelease(m_hEMA20);
     if(m_hEMA50!=INVALID_HANDLE) IndicatorRelease(m_hEMA50);
     if(m_hRSI!=INVALID_HANDLE) IndicatorRelease(m_hRSI);
     if(m_hATR!=INVALID_HANDLE) IndicatorRelease(m_hATR); }
};


   ENUM_TREND_DIR GetTrend()
   { if(CopyBuffer(m_hEMA200,0,1,1,m_e200)<1) return TREND_NONE;
     double c[]; ArraySetAsSeries(c,true);
     if(CopyClose(m_sym,m_tfTrend,1,1,c)<1) return TREND_NONE;
     if(c[0]>m_e200[0]) return TREND_BULLISH;
     if(c[0]<m_e200[0]) return TREND_BEARISH;
     return TREND_NONE; }
   ENUM_SIGNAL_TYPE CheckSignal()
   { if(CopyBuffer(m_hEMA20,0,1,3,m_ef)<3) return SIGNAL_NONE;
     if(CopyBuffer(m_hEMA50,0,1,3,m_es)<3) return SIGNAL_NONE;
     if(CopyBuffer(m_hRSI,0,1,1,m_rsi)<1) return SIGNAL_NONE;
     if(CopyBuffer(m_hATR,0,1,1,m_atr)<1) return SIGNAL_NONE;
     double cl[]; ArraySetAsSeries(cl,true);
     if(CopyClose(m_sym,m_tfEntry,1,1,cl)<1) return SIGNAL_NONE;
     ENUM_TREND_DIR tr=GetTrend(); if(tr==TREND_NONE) return SIGNAL_NONE;
     bool bullX=(m_ef[1]<=m_es[1])&&(m_ef[0]>m_es[0]);
     bool bearX=(m_ef[1]>=m_es[1])&&(m_ef[0]<m_es[0]);
     if(tr==TREND_BULLISH&&bullX&&m_rsi[0]>m_rsiBuy
        &&cl[0]>m_ef[0]&&cl[0]>m_es[0]) return SIGNAL_BUY;
     if(tr==TREND_BEARISH&&bearX&&m_rsi[0]<m_rsiSell
        &&cl[0]<m_ef[0]&&cl[0]<m_es[0]) return SIGNAL_SELL;
     return SIGNAL_NONE; }
   double GetATR() { double a[]; ArraySetAsSeries(a,true);
     if(CopyBuffer(m_hATR,0,1,1,a)<1) return 0; return a[0]; }
   double GetSLDistance() { return GetATR()*m_atrMult; }
   double GetStopLoss(ENUM_SIGNAL_TYPE s, double e)
   { double d=GetSLDistance(); int dg=(int)SymbolInfoInteger(m_sym,SYMBOL_DIGITS);
     return (s==SIGNAL_BUY)?NormalizeDouble(e-d,dg):NormalizeDouble(e+d,dg); }
   double GetTakeProfit(ENUM_SIGNAL_TYPE s, double e, double sl)
   { double d=MathAbs(e-sl); int dg=(int)SymbolInfoInteger(m_sym,SYMBOL_DIGITS);
     return (s==SIGNAL_BUY)?NormalizeDouble(e+d*m_rr,dg):NormalizeDouble(e-d*m_rr,dg); }
   string GetSymbol() { return m_sym; }
private:
   void Release()
   { if(m_hEMA200!=INVALID_HANDLE) IndicatorRelease(m_hEMA200);
     if(m_hEMA20!=INVALID_HANDLE) IndicatorRelease(m_hEMA20);
     if(m_hEMA50!=INVALID_HANDLE) IndicatorRelease(m_hEMA50);
     if(m_hRSI!=INVALID_HANDLE) IndicatorRelease(m_hRSI);
     if(m_hATR!=INVALID_HANDLE) IndicatorRelease(m_hATR); }
};
