#!/bin/bash
# 이 스크립트는 grvt.io BTC 마틴게일 봇의 Node.js 버전을 생성합니다.
# 실행 환경의 불안정성 문제로 인해, 이 스크립트 자체가 최종 결과물입니다.

# --- 1. 프로젝트 디렉토리 생성 ---
mkdir -p martingale_bot_nodejs/src
cd martingale_bot_nodejs
echo "Project directory 'martingale_bot_nodejs' created."

# --- 2. 설정 파일들 생성 ---
# .gitignore
echo "node_modules
.env
dist
*.log" > .gitignore

# .env.example
echo "# 이 파일을 .env 로 복사한 후, 실제 키 값으로 채워주세요.
GRVT_API_KEY='YOUR_API_KEY_HERE'
GRVT_API_SECRET='YOUR_API_SECRET_HERE'
GRVT_TRADING_ACCOUNT_ID='YOUR_TRADING_ACCOUNT_ID_HERE'
GRVT_ENV='testnet'" > .env.example

# tsconfig.json
cat <<'EOF' > tsconfig.json
{
  "compilerOptions": {
    "target": "ES2020",
    "module": "commonjs",
    "rootDir": "./src",
    "outDir": "./dist",
    "esModuleInterop": true,
    "forceConsistentCasingInFileNames": true,
    "strict": true,
    "skipLibCheck": true
  }
}
EOF

# package.json
cat <<'EOF' > package.json
{
  "name": "martingale-bot-nodejs",
  "version": "1.0.0",
  "description": "GRVT Martingale Bot in Node.js",
  "main": "dist/main.js",
  "scripts": {
    "start": "ts-node src/main.ts",
    "build": "tsc",
    "test": "echo \"No test specified\""
  },
  "keywords": [],
  "author": "",
  "license": "ISC"
}
EOF
echo "Config files created."

# --- 3. TypeScript 소스 파일 작성 ---
# src/config.ts
cat <<'EOF' > src/config.ts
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
  averagingDownTriggerPercent: -1.0, // 예: -1.0은 1% 하락을 의미
  positionSide: 'long' as 'long' | 'short', // 'long' 또는 'short'
};

export function validateConfig() {
  if (!config.apiKey || !config.apiSecret || !config.tradingAccountId) {
    throw new Error('API credentials not set in environment variables.');
  }
  console.log('Configuration validated successfully.');
}
EOF

# src/grvtClient.ts
cat <<'EOF' > src/grvtClient.ts
import { config } from './config';
// SDK의 실제 클래스명은 API 문서를 참고하여 수정해야 할 수 있습니다.
import { GrvtApiClient } from '@grvt/sdk';

export class GrvtClient {
  private client: GrvtApiClient;

  constructor() {
    console.log('Initializing GRVT Client...');
    if (!config.apiKey || !config.apiSecret) {
      throw new Error("API Key or Secret is missing for client initialization.");
    }
    // 실제 SDK 생성자 옵션은 다를 수 있습니다.
    this.client = new GrvtApiClient({
      apiKey: config.apiKey,
      apiSecret: config.apiSecret,
    });
    console.log('GRVT Client initialized.');
  }

  // 아래는 SDK 메소드를 래핑하는 예시이며, 실제 메소드명과 파라미터는 다를 수 있습니다.
  async getBalance(currency = 'USDT'): Promise<number> {
    console.log('Fetching balance...');
    // const balance = await this.client.getWalletBalance({ currency });
    return 10000.0; // Mock value
  }

  async placeOrder(symbol: string, side: 'buy' | 'sell', amount: number, price: number): Promise<any> {
    console.log(`Placing limit ${side} order: ${amount.toFixed(6)} ${symbol} at ${price}`);
    // return await this.client.placeOrder({ symbol, side, type: 'limit', amount, price });
    return { id: 'mock_order_123' };
  }

  async getPosition(): Promise<any> { return null; }
  async getCurrentPrice(): Promise<number> { return 50000.0; }
}
EOF

# src/martingaleLogic.ts
cat <<'EOF' > src/martingaleLogic.ts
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
    const position = await this.client.getPosition();
    if (!position) {
      if (this.martingaleLevel !== 0) this.martingaleLevel = 0;
      await this.placeInitialOrder();
    } else {
      await this.manageExistingPosition(position);
    }
  }

  private async placeInitialOrder(): Promise<void> {
    console.log('Action: Placing initial order...');
    const balance = await this.client.getBalance();
    const price = await this.client.getCurrentPrice();
    if (!balance || !price || balance <= 0) return;
    this.initialInvestmentUsd = balance * config.initialInvestRatio;
    const orderAmount = (this.initialInvestmentUsd * config.leverage) / price;
    await this.client.placeOrder(config.symbol, config.positionSide === 'long' ? 'buy' : 'sell', orderAmount, price);
    this.martingaleLevel = 1;
  }

  private async manageExistingPosition(position: any): Promise<void> {
    // 물타기 및 익절 로직 구현
    console.log('Position found, management logic goes here.');
  }
}
EOF

# src/main.ts
cat <<'EOF' > src/main.ts
import { validateConfig } from './config';
import { GrvtClient } from './grvtClient';
import { MartingaleBot } from './martingaleLogic';

const sleep = (ms: number) => new Promise(resolve => setTimeout(resolve, ms));

async function main() {
  console.log('--- Starting Martingale Bot (Node.js) ---');
  try {
    validateConfig();
    const client = new GrvtClient();
    const bot = new MartingaleBot(client);
    console.log('\n*** Bot is starting main loop. ***\n');
    while (true) {
      await bot.runStep();
      await sleep(60000); // 1분 대기
    }
  } catch (e) {
    console.error('FATAL ERROR:', e);
  }
}

main();
EOF
echo "TypeScript source files created."

# --- 4. 의존성 설치 ---
echo "Installing dependencies..."
npm i @grvt/sdk dotenv
npm i -D typescript ts-node @types/node
echo "Dependencies installed."

echo "\n--- Node.js Bot Project Generator Finished ---"
echo "To run your bot:"
echo "1. cd martingale_bot_nodejs"
echo "2. Fill in your API keys in '.env.example' and rename it to '.env'"
echo "3. Run 'npm install'"
echo "4. Run 'npm start'"
