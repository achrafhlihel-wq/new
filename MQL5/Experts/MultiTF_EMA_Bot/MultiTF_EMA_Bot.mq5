//+------------------------------------------------------------------+
//|                                            MultiTF_EMA_Bot.mq5   |
//|         Multi-Timeframe EMA Crossover Expert Advisor              |
//+------------------------------------------------------------------+
#property copyright "MT5 Trading Bot"
#property version   "1.00"
#property strict
#property description "Multi-TF EMA Crossover with Risk Management"

#include <Trade\Trade.mqh>
#include "..\..\Include\MultiTF_EMA_Bot\Defines.mqh"
#include "..\..\Include\MultiTF_EMA_Bot\CSignalEngine.mqh"
#include "..\..\Include\MultiTF_EMA_Bot\CRiskManager.mqh"
#include "..\..\Include\MultiTF_EMA_Bot\CTradeManager.mqh"
#include "..\..\Include\MultiTF_EMA_Bot\CNewsFilter.mqh"

input group "=== TRADING ==="
input string         InpSymbols           = "EURUSD,GBPUSD,XAUUSD";
input ENUM_TIMEFRAMES InpTrendTF          = PERIOD_H4;
input ENUM_TIMEFRAMES InpEntryTF          = PERIOD_M15;
input int            InpMagicNumber       = 123456;
input group "=== INDICATORS ==="
input int            InpEMA_Trend         = 200;
input int            InpEMA_Fast          = 20;
input int            InpEMA_Slow          = 50;
input int            InpRSI_Period        = 14;
input int            InpATR_Period        = 14;
input double         InpRSI_Buy           = 55.0;
input double         InpRSI_Sell          = 45.0;
input group "=== RISK ==="
input double         InpRiskPct           = 1.0;
input int            InpMaxPerSymbol      = 1;
input int            InpMaxTotal          = 3;
input int            InpMaxConsecLoss     = 3;
input double         InpMaxDailyDD        = 3.0;
input double         InpMaxAccountDD      = 15.0;
input double         InpATR_SL            = 2.0;
input double         InpRR                = 2.0;
input group "=== TRADE MGMT ==="
input double         InpBE_R              = 1.0;
input double         InpTrailR            = 1.5;
input double         InpTrailATR          = 1.5;
input group "=== NEWS ==="
input bool           InpNews              = true;
input int            InpNewsBef           = 30;
input int            InpNewsAft           = 30;
input int            InpStartH            = 1;
input int            InpEndH              = 22;
input group "=== NOTIFY ==="
input bool           InpPush              = true;
input bool           InpAlert             = true;


CSignalEngine g_sig[];
CRiskManager  g_risk;
CTradeManager g_trade;
CNewsFilter   g_news;
string        g_sym[];
int           g_cnt=0;

int OnInit()
{ g_cnt=StringSplit(InpSymbols,',',g_sym);
  if(g_cnt<=0){Print("[ERR] No symbols");return INIT_FAILED;}
  for(int i=0;i<g_cnt;i++){StringTrimLeft(g_sym[i]);StringTrimRight(g_sym[i]);}
  ArrayResize(g_sig,g_cnt);
  for(int i=0;i<g_cnt;i++)
  { if(!g_sig[i].Init(g_sym[i],InpTrendTF,InpEntryTF,InpEMA_Trend,
      InpEMA_Fast,InpEMA_Slow,InpRSI_Period,InpATR_Period,
      InpRSI_Buy,InpRSI_Sell,InpATR_SL,InpRR))
    {PrintFormat("[ERR] %s init fail",g_sym[i]);return INIT_FAILED;} }
  g_risk.Init(InpRiskPct,InpMaxPerSymbol,InpMaxTotal,InpMaxConsecLoss,
              InpMaxDailyDD,InpMaxAccountDD,InpMagicNumber);
  g_trade.Init(InpMagicNumber,InpBE_R,InpTrailR,InpTrailATR);
  g_news.Init(InpNews,InpNewsBef,InpNewsAft,InpStartH,InpEndH);
  g_risk.ResetDaily();
  Print("[INIT] ",EA_NAME," v",EA_VERSION," on ",InpSymbols);
  if(InpPush) SendNotification(EA_NAME+" started");
  return INIT_SUCCEEDED; }

void OnDeinit(const int r)
{ Print("[DEINIT] reason=",r);
  if(InpPush) SendNotification(EA_NAME+" stopped"); }

void OnTick()
{ static datetime lb=0; datetime cb=iTime(_Symbol,InpEntryTF,0);
  if(cb==lb) return; lb=cb;
  g_risk.ResetDaily(); CheckDeals();
  double a[]; g_trade.ManagePositions(a);
  if(g_risk.GetAccountDrawdown()>=InpMaxAccountDD) return;
  for(int i=0;i<g_cnt;i++) Process(i); }

void Process(int i)
{ string s=g_sym[i];
  if(!g_news.CanTradeNow(s)) return;
  if(!g_risk.CanOpenTrade(s)) return;
  ENUM_SIGNAL_TYPE sig=g_sig[i].CheckSignal();
  if(sig==SIGNAL_NONE) return;
  double e=(sig==SIGNAL_BUY)?SymbolInfoDouble(s,SYMBOL_ASK):SymbolInfoDouble(s,SYMBOL_BID);
  double sl=g_sig[i].GetStopLoss(sig,e);
  double tp=g_sig[i].GetTakeProfit(sig,e,sl);
  if(sl<=0||tp<=0) return;
  double lots=g_risk.CalculateLotSize(s,MathAbs(e-sl));
  string cm=StringFormat("%s_%s",EA_NAME,(sig==SIGNAL_BUY)?"BUY":"SELL");
  if(g_trade.OpenPosition(s,sig,lots,sl,tp,cm))
  { string msg=StringFormat("%s %s %.2f SL=%.5f TP=%.5f",
      (sig==SIGNAL_BUY)?"BUY":"SELL",s,lots,sl,tp);
    Print("[TRADE] ",msg);
    if(InpPush) SendNotification(msg);
    if(InpAlert) Alert(msg); } }

void CheckDeals()
{ static datetime lc=0; datetime now=TimeCurrent();
  if(now-lc<60) return; lc=now;
  if(!HistorySelect(now-120,now)) return;
  for(int i=HistoryDealsTotal()-1;i>=0;i--)
  { ulong t=HistoryDealGetTicket(i); if(t<=0) continue;
    if(HistoryDealGetInteger(t,DEAL_MAGIC)!=InpMagicNumber) continue;
    if(HistoryDealGetInteger(t,DEAL_ENTRY)!=DEAL_ENTRY_OUT) continue;
    double p=HistoryDealGetDouble(t,DEAL_PROFIT)+HistoryDealGetDouble(t,DEAL_SWAP)+HistoryDealGetDouble(t,DEAL_COMMISSION);
    g_risk.RecordTradeResult(p);
    if(InpPush) SendNotification(StringFormat("Close %s: %.2f",
      HistoryDealGetString(t,DEAL_SYMBOL),p)); } }



CSignalEngine g_sig[];
CRiskManager  g_risk;
CTradeManager g_trade;
CNewsFilter   g_news;
string        g_sym[];
int           g_cnt=0;

int OnInit()
{ g_cnt=StringSplit(InpSymbols,',',g_sym);
  if(g_cnt<=0){Print("[ERR] No symbols");return INIT_FAILED;}
  for(int i=0;i<g_cnt;i++){StringTrimLeft(g_sym[i]);StringTrimRight(g_sym[i]);}
  ArrayResize(g_sig,g_cnt);
  for(int i=0;i<g_cnt;i++)
  { if(!g_sig[i].Init(g_sym[i],InpTrendTF,InpEntryTF,InpEMA_Trend,
      InpEMA_Fast,InpEMA_Slow,InpRSI_Period,InpATR_Period,
      InpRSI_Buy,InpRSI_Sell,InpATR_SL,InpRR))
    {PrintFormat("[ERR] %s",g_sym[i]);return INIT_FAILED;} }
  g_risk.Init(InpRiskPct,InpMaxPerSymbol,InpMaxTotal,InpMaxConsecLoss,
              InpMaxDailyDD,InpMaxAccountDD,InpMagicNumber);
  g_trade.Init(InpMagicNumber,InpBE_R,InpTrailR,InpTrailATR);
  g_news.Init(InpNews,InpNewsBef,InpNewsAft,InpStartH,InpEndH);
  g_risk.ResetDaily();
  Print("[INIT] ",EA_NAME," started on ",InpSymbols);
  if(InpPush) SendNotification(EA_NAME+" started");
  return INIT_SUCCEEDED; }

void OnDeinit(const int r){ if(InpPush) SendNotification(EA_NAME+" stopped"); }

void OnTick()
{ static datetime lb=0; datetime cb=iTime(_Symbol,InpEntryTF,0);
  if(cb==lb) return; lb=cb;
  g_risk.ResetDaily(); CheckDeals();
  double a[]; g_trade.ManagePositions(a);
  if(g_risk.GetAccountDrawdown()>=InpMaxAccountDD) return;
  for(int i=0;i<g_cnt;i++) Process(i); }

void Process(int i)
{ string s=g_sym[i];
  if(!g_news.CanTradeNow(s)) return;
  if(!g_risk.CanOpenTrade(s)) return;
  ENUM_SIGNAL_TYPE sig=g_sig[i].CheckSignal();
  if(sig==SIGNAL_NONE) return;
  double e=(sig==SIGNAL_BUY)?SymbolInfoDouble(s,SYMBOL_ASK):SymbolInfoDouble(s,SYMBOL_BID);
  double sl=g_sig[i].GetStopLoss(sig,e);
  double tp=g_sig[i].GetTakeProfit(sig,e,sl);
  if(sl<=0||tp<=0) return;
  double lots=g_risk.CalculateLotSize(s,MathAbs(e-sl));
  string cm=StringFormat("%s_%s",EA_NAME,(sig==SIGNAL_BUY)?"BUY":"SELL");
  if(g_trade.OpenPosition(s,sig,lots,sl,tp,cm))
  { string msg=StringFormat("%s %s %.2f SL=%.5f TP=%.5f",(sig==SIGNAL_BUY)?"BUY":"SELL",s,lots,sl,tp);
    if(InpPush) SendNotification(msg); if(InpAlert) Alert(msg); } }

void CheckDeals()
{ static datetime lc=0; datetime now=TimeCurrent();
  if(now-lc<60) return; lc=now;
  if(!HistorySelect(now-120,now)) return;
  for(int i=HistoryDealsTotal()-1;i>=0;i--)
  { ulong t=HistoryDealGetTicket(i); if(t<=0) continue;
    if(HistoryDealGetInteger(t,DEAL_MAGIC)!=InpMagicNumber) continue;
    if(HistoryDealGetInteger(t,DEAL_ENTRY)!=DEAL_ENTRY_OUT) continue;
    double p=HistoryDealGetDouble(t,DEAL_PROFIT)+HistoryDealGetDouble(t,DEAL_SWAP)+HistoryDealGetDouble(t,DEAL_COMMISSION);
    g_risk.RecordTradeResult(p); } }
