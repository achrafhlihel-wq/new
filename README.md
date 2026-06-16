# MT5 Trading Bot - Multi-Timeframe EMA Crossover

## Strategy
- H4 EMA200 trend filter + M15 EMA20/50 crossover + RSI confirmation
- Symbols: EURUSD, GBPUSD, XAUUSD
- ATR x2 Stop Loss, 1:2 Risk/Reward
- Breakeven at 1R, Trailing at 1.5R (ATR x1.5)

## Risk Management
- 1% risk per trade
- Max 1 position per symbol, 3 total
- Daily stop: 3 consecutive losses OR 3% daily drawdown
- Account stop: 15% max drawdown

## Installation
1. Copy `MQL5/Experts/MultiTF_EMA_Bot/` to your MT5 data folder
2. Copy `MQL5/Include/MultiTF_EMA_Bot/` to your MT5 data folder
3. Open MetaEditor (F4), compile the EA (F7)
4. Attach to chart or use Strategy Tester (Ctrl+R)

## Backtest
- Open Strategy Tester (Ctrl+R)
- Select MultiTF_EMA_Bot
- Symbol: EURUSD, Period: M15
- Model: Every tick
- Run!
