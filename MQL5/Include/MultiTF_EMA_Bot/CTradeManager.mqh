//+------------------------------------------------------------------+
//|                                               CTradeManager.mqh  |
//+------------------------------------------------------------------+
#property copyright "MT5 Trading Bot"
#property strict
#include <Trade\Trade.mqh>
#include "Defines.mqh"

class CTradeManager
{
private:
   CTrade m_trade; int m_magic;
   double m_beR, m_trailR, m_trailATR;
public:
   CTradeManager() : m_magic(EA_MAGIC), m_beR(1.0),
      m_trailR(1.5), m_trailATR(1.5) {}
   void Init(int mg, double be, double tr, double ta)
   { m_magic=mg; m_beR=be; m_trailR=tr; m_trailATR=ta;
     m_trade.SetExpertMagicNumber(mg); }
   bool OpenPosition(string sym, ENUM_SIGNAL_TYPE sig,
                     double lots, double sl, double tp, string cm)
   { m_trade.SetDeviationInPoints(20); bool r=false;
     if(sig==SIGNAL_BUY) r=m_trade.Buy(lots,sym,0,sl,tp,cm);
     else if(sig==SIGNAL_SELL) r=m_trade.Sell(lots,sym,0,sl,tp,cm);
     return r; }


   void ManagePositions(double &atr[])
   { for(int i=PositionsTotal()-1;i>=0;i--)
     { ulong tk=PositionGetTicket(i); if(tk<=0) continue;
       if(PositionGetInteger(POSITION_MAGIC)!=m_magic) continue;
       string sym=PositionGetString(POSITION_SYMBOL);
       double op=PositionGetDouble(POSITION_PRICE_OPEN);
       double csl=PositionGetDouble(POSITION_SL);
       double ctp=PositionGetDouble(POSITION_TP);
       long pt=PositionGetInteger(POSITION_TYPE);
       int dg=(int)SymbolInfoInteger(sym,SYMBOL_DIGITS);
       double point=SymbolInfoDouble(sym,SYMBOL_POINT);
       double slD=MathAbs(op-csl); if(slD<=0) continue;
       double a=GetATR(sym); if(a<=0) continue;
       double pr=(pt==POSITION_TYPE_BUY)?SymbolInfoDouble(sym,SYMBOL_BID):SymbolInfoDouble(sym,SYMBOL_ASK);
       double pD=(pt==POSITION_TYPE_BUY)?(pr-op):(op-pr);
       double rM=pD/slD;
       if(rM>=m_trailR)
       { double td=a*m_trailATR;
         if(pt==POSITION_TYPE_BUY){double ns=NormalizeDouble(pr-td,dg); if(ns>csl) m_trade.PositionModify(tk,ns,ctp);}
         else{double ns=NormalizeDouble(pr+td,dg); if(ns<csl) m_trade.PositionModify(tk,ns,ctp);} }
       else if(rM>=m_beR)
       { if(pt==POSITION_TYPE_BUY&&csl<op) m_trade.PositionModify(tk,NormalizeDouble(op+2*point,dg),ctp);
         else if(pt==POSITION_TYPE_SELL&&csl>op) m_trade.PositionModify(tk,NormalizeDouble(op-2*point,dg),ctp); }
     } }
   ulong GetLastTicket() { return m_trade.ResultOrder(); }
private:
   double GetATR(string sym)
   { int h=iATR(sym,PERIOD_M15,14); if(h==INVALID_HANDLE) return 0;
     double b[]; ArraySetAsSeries(b,true);
     if(CopyBuffer(h,0,1,1,b)<1){IndicatorRelease(h);return 0;}
     double v=b[0]; IndicatorRelease(h); return v; }
};


   void ManagePositions(double &atr[])
   { for(int i=PositionsTotal()-1;i>=0;i--)
     { ulong tk=PositionGetTicket(i); if(tk<=0) continue;
       if(PositionGetInteger(POSITION_MAGIC)!=m_magic) continue;
       string sym=PositionGetString(POSITION_SYMBOL);
       double op=PositionGetDouble(POSITION_PRICE_OPEN);
       double csl=PositionGetDouble(POSITION_SL);
       double ctp=PositionGetDouble(POSITION_TP);
       long pt=PositionGetInteger(POSITION_TYPE);
       int dg=(int)SymbolInfoInteger(sym,SYMBOL_DIGITS);
       double point=SymbolInfoDouble(sym,SYMBOL_POINT);
       double slD=MathAbs(op-csl); if(slD<=0) continue;
       double a=GetATR(sym); if(a<=0) continue;
       double pr=(pt==POSITION_TYPE_BUY)?SymbolInfoDouble(sym,SYMBOL_BID):SymbolInfoDouble(sym,SYMBOL_ASK);
       double pD=(pt==POSITION_TYPE_BUY)?(pr-op):(op-pr);
       double rM=pD/slD;
       if(rM>=m_trailR)
       { double td=a*m_trailATR;
         if(pt==POSITION_TYPE_BUY){double ns=NormalizeDouble(pr-td,dg); if(ns>csl) m_trade.PositionModify(tk,ns,ctp);}
         else{double ns=NormalizeDouble(pr+td,dg); if(ns<csl) m_trade.PositionModify(tk,ns,ctp);} }
       else if(rM>=m_beR)
       { if(pt==POSITION_TYPE_BUY&&csl<op) m_trade.PositionModify(tk,NormalizeDouble(op+2*point,dg),ctp);
         else if(pt==POSITION_TYPE_SELL&&csl>op) m_trade.PositionModify(tk,NormalizeDouble(op-2*point,dg),ctp); }
     } }
   ulong GetLastTicket() { return m_trade.ResultOrder(); }
private:
   double GetATR(string sym)
   { int h=iATR(sym,PERIOD_M15,14); if(h==INVALID_HANDLE) return 0;
     double b[]; ArraySetAsSeries(b,true);
     if(CopyBuffer(h,0,1,1,b)<1){IndicatorRelease(h);return 0;}
     double v=b[0]; IndicatorRelease(h); return v; }
};
