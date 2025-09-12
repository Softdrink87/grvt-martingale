#!/bin/bash
# 이 스크립트는 grvt.io BTC 마틴게일 봇 프로젝트 전체를 생성합니다.

# 1. 프로젝트 구조 생성
mkdir -p martingale_bot
echo "Project directory 'martingale_bot' created."

# .gitignore 파일 생성
echo ".venv
__pycache__/
.env" > martingale_bot/.gitignore

# 사용자를 위한 .env.example 파일 생성
echo "# 이 파일을 .env 로 복사한 후, 실제 키 값으로 채워주세요.
GRVT_API_KEY='YOUR_API_KEY_HERE'
GRVT_PRIVATE_KEY='YOUR_PRIVATE_KEY_HERE'
GRVT_TRADING_ACCOUNT_ID='YOUR_TRADING_ACCOUNT_ID_HERE'
# 실서버에서 실행 시 'prod'로 변경하세요.
GRVT_ENV='testnet'" > martingale_bot/.env.example

# 2. 파이썬 소스 파일 작성
echo "Writing Python source files..."

# config.py
cat <<'EOF' > martingale_bot/config.py
import os
from dotenv import load_dotenv

# .env 파일로부터 환경 변수를 불러옵니다.
load_dotenv()

# --- API 설정 ---
API_KEY = os.getenv("GRVT_API_KEY")
PRIVATE_KEY = os.getenv("GRVT_PRIVATE_KEY")
TRADING_ACCOUNT_ID = os.getenv("GRVT_TRADING_ACCOUNT_ID")

# --- 봇 거래 설정 ---
SYMBOL = "BTC-PERP"  # GRVT의 BTC 무기한 선물 심볼 (API 문서 확인 후 필요시 수정)
LEVERAGE = 20
INITIAL_INVEST_RATIO = 0.01  # 시드의 1%
MAX_MARTINGALE_COUNT = 5

# --- 사용자 정의 전략 설정 (★★★★★ 직접 수정이 필요한 부분) ---
# 아래 값들은 사용자님의 전략에 맞게 직접 수정해야 합니다.

# 물타기 트리거 (예: -1.0 이면 1% 하락 시 추가 진입)
AVERAGING_DOWN_TRIGGER_PERCENT = -1.0 # <<-- 이 값을 원하는 수치로 변경하세요.

# 포지션 방향 ('long' 또는 'short')
POSITION_SIDE = 'long' # <<-- 이 값을 'long' 또는 'short'으로 변경하세요.

# --- 시스템 설정 ---
GRVT_ENV = os.getenv("GRVT_ENV", "testnet")

def validate_config():
    """필수 설정값이 모두 세팅되었는지 확인합니다."""
    if not all([API_KEY, PRIVATE_KEY, TRADING_ACCOUNT_ID]):
        raise ValueError("API 자격 증명이 설정되지 않았습니다. .env 파일을 확인하세요.")
    if AVERAGING_DOWN_TRIGGER_PERCENT is None or POSITION_SIDE not in ['long', 'short']:
        raise ValueError("전략 설정(AVERAGING_DOWN_TRIGGER_PERCENT, POSITION_SIDE)을 config.py 파일에서 올바르게 설정해야 합니다.")
    print("Configuration validated successfully.")
EOF

# grvt_client.py
cat <<'EOF' > martingale_bot/grvt_client.py
import config
from pysdk.grvt_ccxt import GrvtCcxt

class GrvtClient:
    def __init__(self):
        print("Initializing GRVT Client...")
        self.client = GrvtCcxt({
            'apiKey': config.API_KEY,
            'privateKey': config.PRIVATE_KEY,
            'grvt_account_id': config.TRADING_ACCOUNT_ID,
            'grvt_env': config.GRVT_ENV,
        })
        # 레버리지 설정 (API 지원 여부 및 정확한 메소드 확인 필요)
        # self.client.set_leverage(config.LEVERAGE, config.SYMBOL)
        print("GRVT Client initialized.")

    def get_balance(self, currency='USDT'):
        try:
            balance = self.client.fetch_balance()
            return balance.get(currency, {}).get('free', 0)
        except Exception as e:
            print(f"Error fetching balance: {e}")
            return 0

    def place_order(self, symbol, side, amount, price):
        try:
            print(f"Placing limit {side} order: {amount:.6f} {symbol} at {price}")
            order = self.client.create_order(symbol, 'limit', side, amount, price)
            print(f"Order placed successfully: {order}")
            return order
        except Exception as e:
            print(f"Error placing order: {e}")
            return None

    def get_position(self):
        try:
            positions = self.client.fetch_positions([config.SYMBOL])
            # API가 포지션이 없을 때 빈 리스트를 반환한다고 가정
            if positions:
                return positions[0]
            return None
        except Exception as e:
            print(f"Error fetching position: {e}")
            return None

    def get_current_price(self):
        try:
            ticker = self.client.fetch_ticker(config.SYMBOL)
            return ticker['last']
        except Exception as e:
            print(f"Error fetching price: {e}")
            return None
EOF

# martingale_logic.py
cat <<'EOF' > martingale_bot/martingale_logic.py
import config
from grvt_client import GrvtClient

class MartingaleBot:
    def __init__(self, client: GrvtClient):
        self.client = client
        self.martingale_level = 0
        self.initial_investment_usd = 0
        print("Martingale Bot logic initialized.")

    def run_step(self):
        print(f"\n--- Bot Step | Martingale Level: {self.martingale_level} ---")
        try:
            position = self.client.get_position()

            if position is None or position.get('contracts', 0) == 0:
                if self.martingale_level != 0:
                    print("Position seems to be closed. Resetting martingale level.")
                    self.martingale_level = 0
                self.place_initial_order()
            else:
                self.manage_existing_position(position)
        except Exception as e:
            print(f"Error in bot logic step: {e}")

    def place_initial_order(self):
        if self.martingale_level != 0: return
        print("Action: Placing initial order...")
        balance = self.client.get_balance()
        price = self.client.get_current_price()
        if not all([balance, price]) or balance <= 0:
            print("Could not get balance or price. Skipping.")
            return

        self.initial_investment_usd = balance * config.INITIAL_INVEST_RATIO
        order_amount_btc = (self.initial_investment_usd * config.LEVERAGE) / price

        self.client.place_order(config.SYMBOL, config.POSITION_SIDE, order_amount_btc, price)
        self.martingale_level = 1
        print(f"Initial order placed for {self.initial_investment_usd}$ ({order_amount_btc:.6f} BTC). New level: 1")

    def manage_existing_position(self, position):
        entry_price = float(position.get('entryPrice', 0))
        current_price = self.client.get_current_price()
        if current_price is None: return

        pnl = ((current_price - entry_price) / entry_price) * 100
        if config.POSITION_SIDE == 'short': pnl = -pnl
        print(f"Analysis: Entry={entry_price}, Current={current_price}, PnL={pnl:.2f}%")

        if pnl >= 0:
            print("Action: Position is at or above breakeven. A separate process should handle closing.")
            self.martingale_level = 0 # Reset for next cycle after position is closed.
            return

        if pnl < config.AVERAGING_DOWN_TRIGGER_PERCENT:
            if self.martingale_level >= config.MAX_MARTINGALE_COUNT:
                print(f"Holding: Max martingale level ({config.MAX_MARTINGALE_COUNT}) reached.")
                return

            self.martingale_level += 1
            print(f"Action: Loss trigger hit. Averaging down to level {self.martingale_level}.")

            # 물타기 주문량 = 초기 투자금 * (2^(레벨-1))
            next_investment_usd = self.initial_investment_usd * (2**(self.martingale_level - 1))
            order_amount_btc = (next_investment_usd * config.LEVERAGE) / current_price

            self.client.place_order(config.SYMBOL, config.POSITION_SIDE, order_amount_btc, current_price)
EOF

# main.py
cat <<'EOF' > martingale_bot/main.py
import time, sys
import config
from grvt_client import GrvtClient
from martingale_logic import MartingaleBot

def main():
    print("--- Starting Martingale Bot ---")
    try:
        config.validate_config()
    except Exception as e:
        print(f"FATAL: {e}", file=sys.stderr)
        return

    try:
        client = GrvtClient()
        bot = MartingaleBot(client)
    except Exception as e:
        print(f"FATAL: Error initializing client or bot: {e}", file=sys.stderr)
        return

    print("\n*** Bot is starting main loop. Press Ctrl+C to stop. ***\n")
    while True:
        try:
            bot.run_step()
        except KeyboardInterrupt:
            print("\nBot stopped by user.")
            break
        except Exception as e:
            print(f"An unexpected error occurred in the main loop: {e}", file=sys.stderr)

        sleep_duration = 60 # 1분마다 로직 실행
        print(f"--- Loop finished, sleeping for {sleep_duration} seconds ---")
        time.sleep(sleep_duration)

if __name__ == "__main__":
    main()
EOF

# 3. 파이썬 가상 환경 설정 및 라이브러리 설치
echo "Setting up Python virtual environment and installing dependencies..."
python3 -m venv martingale_bot/.venv
./martingale_bot/.venv/bin/pip install -q grvt-pysdk python-dotenv

echo "\n--- Project 'martingale_bot' created successfully! ---"
echo "To run your bot:"
echo "1. Fill in your API keys in 'martingale_bot/.env.example' and rename it to '.env'"
echo "2. (Optional) Adjust strategy settings in 'martingale_bot/config.py'"
echo "3. cd martingale_bot"
echo "4. source .venv/bin/activate"
echo "5. python -m main"
