//+------------------------------------------------------------------+
//|                                                      Defines.mqh |
//|                        Multi-Timeframe EMA Crossover Bot          |
//+------------------------------------------------------------------+
#property copyright "MT5 Trading Bot"
#property strict

#define EA_MAGIC        123456
#define EA_NAME         "MultiTF_EMA_Bot"
#define EA_VERSION      "1.0"

enum ENUM_SIGNAL_TYPE
{
   SIGNAL_NONE = 0,
   SIGNAL_BUY  = 1,
   SIGNAL_SELL = -1
};

enum ENUM_TREND_DIR
{
   TREND_NONE    = 0,
   TREND_BULLISH = 1,
   TREND_BEARISH = -1
};

enum ENUM_TRADE_STATE
{
   STATE_OPEN       = 0,
   STATE_BREAKEVEN  = 1,
   STATE_TRAILING   = 2
};

enum ENUM_DAY_STATUS
{
   DAY_ACTIVE       = 0,
   DAY_STOPPED_LOSS = 1,
   DAY_STOPPED_DD   = 2,
   DAY_STOPPED_MAX  = 3
};
