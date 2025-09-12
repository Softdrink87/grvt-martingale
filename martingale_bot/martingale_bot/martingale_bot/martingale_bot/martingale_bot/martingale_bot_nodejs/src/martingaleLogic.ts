import { config } from './config';
import { GrvtClient } from './grvtClient';

export class MartingaleBot {
  private martingaleLevel = 0;
  private initialInvestmentUsd = 0;

  constructor(private client: GrvtClient) {
    console.log('Martingale Bot logic initialized.');
  }

  public async runStep(): Promise<void> {
    console.log(`\n--- Bot Step | Martingale Level: ${this.martingaleLevel} ---`);
    try {
      const position = await this.client.getPosition();

      if (!position || !position.contracts || position.contracts === 0) {
        console.log('State: No active position.');
        if (this.martingaleLevel !== 0) {
          console.log('Position closed. Resetting.');
          this.martingaleLevel = 0;
        }
        await this.placeInitialOrder();
      } else {
        console.log('State: Active position found:', position);
        await this.manageExistingPosition(position);
      }
    } catch (e) {
      console.error('Error in bot step:', e);
    }
  }

  private async placeInitialOrder(): Promise<void> {
    if (this.martingaleLevel !== 0) return;
    console.log('Action: Placing initial order...');

    const balance = await this.client.getBalance();
    const price = await this.client.getCurrentPrice();

    if (!balance || !price || balance <= 0) {
      console.log('Could not get balance or price. Skipping.');
      return;
    }

    this.initialInvestmentUsd = balance * config.initialInvestRatio;
    const orderAmount = (this.initialInvestmentUsd * config.leverage) / price;

    await this.client.placeOrder(config.symbol, config.positionSide, orderAmount, price);
    this.martingaleLevel = 1;
    console.log(`Initial order placed. New level: 1`);
  }

  private async manageExistingPosition(position: any): Promise<void> {
    const entryPrice = Number(position.entryPrice);
    const currentPrice = await this.client.getCurrentPrice();
    if (!currentPrice) return;

    let pnl = ((currentPrice - entryPrice) / entryPrice) * 100;
    if (config.positionSide === 'short') pnl = -pnl;
    console.log(`Analysis: PnL=${pnl.toFixed(2)}%`);

    if (pnl >= 0) {
      console.log('Action: Breakeven. Simulating close.');
      this.martingaleLevel = 0;
      return;
    }

    if (pnl < config.averagingDownTriggerPercent) {
      if (this.martingaleLevel >= config.maxMartingaleCount) {
        console.log(`Holding: Max martingale level (${config.maxMartingaleCount}) reached.`);
        return;
      }

      this.martingaleLevel++;
      console.log(`Action: Averaging down to level ${this.martingaleLevel}.`);
      const nextInvestmentUsd = this.initialInvestmentUsd * (2 ** (this.martingaleLevel - 1));
      const orderAmount = (nextInvestmentUsd * config.leverage) / currentPrice;
      await this.client.placeOrder(config.symbol, config.positionSide, orderAmount, currentPrice);
    }
  }
}
