//+------------------------------------------------------------------+
//|                                                  CNewsFilter.mqh |
//+------------------------------------------------------------------+
#property copyright "MT5 Trading Bot"
#property strict
#include "Defines.mqh"

class CNewsFilter
{
private:
   bool m_enabled; int m_minutesBefore; int m_minutesAfter;
   int m_tradingStartHour; int m_tradingEndHour;
public:
   CNewsFilter() : m_enabled(true), m_minutesBefore(30),
      m_minutesAfter(30), m_tradingStartHour(1), m_tradingEndHour(22) {}
   void Init(bool en, int bef, int aft, int sh, int eh)
   { m_enabled=en; m_minutesBefore=bef; m_minutesAfter=aft;
     m_tradingStartHour=sh; m_tradingEndHour=eh; }
   bool IsNewsTime(string symbol)
   {
      if(!m_enabled) return false;
      string b=SymbolInfoString(symbol,SYMBOL_CURRENCY_BASE);
      string q=SymbolInfoString(symbol,SYMBOL_CURRENCY_PROFIT);
      datetime now=TimeCurrent();
      datetime from=now-m_minutesAfter*60, to=now+m_minutesBefore*60;
      MqlCalendarValue v[]; int t=CalendarValueHistory(v,from,to);
      if(t<=0) return false;
      for(int i=0;i<t;i++)
      { MqlCalendarEvent ev; if(!CalendarEventById(v[i].event_id,ev)) continue;
        MqlCalendarCountry co; if(!CalendarCountryById(ev.country_id,co)) continue;
        if(ev.importance!=CALENDAR_IMPORTANCE_HIGH) continue;
        string cc=co.currency; if(cc!=b&&cc!=q) continue; return true; }
      return false;
   }
   bool IsTradingHours()
   { MqlDateTime dt; TimeCurrent(dt);
     return (dt.hour>=m_tradingStartHour && dt.hour<m_tradingEndHour); }
   bool IsWeekend()
   { MqlDateTime dt; TimeCurrent(dt);
     return (dt.day_of_week==0||dt.day_of_week==6); }
   bool CanTradeNow(string symbol)
   { if(IsWeekend()) return false;
     if(!IsTradingHours()) return false;
     if(IsNewsTime(symbol)) return false; return true; }
};
