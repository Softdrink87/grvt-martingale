import { config } from './config';

export class GrvtClient {
  constructor() {
    console.log('Initializing MOCK GRVT Client...');
    console.log('MOCK GRVT Client initialized.');
  }

  async getBalance(currency = 'USDT'): Promise<number> {
    console.log(`Fetching mock balance for ${currency}: 10000.0`);
    return 10000.0;
  }

  async placeOrder(symbol: string, side: 'long' | 'short', amount: number, price: number): Promise<any> {
    console.log(`Placing MOCK limit ${side} order: ${amount.toFixed(6)} ${symbol} at ${price}`);
    return { id: 'mock_order_nodejs_123', status: 'open' };
  }

  async getPosition(): Promise<any> {
    console.log('MOCK: Checking for active position...');
    if (Math.floor(Date.now() / 1000) % 20 < 10) {
      console.log('MOCK: No position found.');
      return null;
    } else {
      console.log('MOCK: Active position found.');
      return { symbol: config.symbol, contracts: 0.1, entryPrice: 50500.0, side: 'long' };
    }
  }

  async getCurrentPrice(): Promise<number> {
    console.log('MOCK: Current price is 50000.0 USDT.');
    return 50000.0;
  }
}
