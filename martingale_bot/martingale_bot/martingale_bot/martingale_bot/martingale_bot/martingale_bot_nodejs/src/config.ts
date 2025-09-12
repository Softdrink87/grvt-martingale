import dotenv from 'dotenv';

dotenv.config();

export const config = {
  apiKey: process.env.GRVT_API_KEY,
  apiSecret: process.env.GRVT_API_SECRET,
  tradingAccountId: process.env.GRVT_TRADING_ACCOUNT_ID,
  env: process.env.GRVT_ENV || 'testnet',

  symbol: 'BTC-PERP',
  leverage: 20,
  initialInvestRatio: 0.01,
  maxMartingaleCount: 5,

  averagingDownTriggerPercent: -1.0,
  positionSide: 'long' as 'long' | 'short',
};

export function validateConfig() {
  if (!config.apiKey || !config.apiSecret || !config.tradingAccountId) {
    throw new Error('API credentials not set in environment variables.');
  }
  console.log('Configuration validated successfully.');
}
