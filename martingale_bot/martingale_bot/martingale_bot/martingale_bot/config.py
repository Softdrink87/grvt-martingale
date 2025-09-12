import os
from dotenv import load_dotenv

load_dotenv()

API_KEY = os.getenv("GRVT_API_KEY")
PRIVATE_KEY = os.getenv("GRVT_PRIVATE_KEY")
TRADING_ACCOUNT_ID = os.getenv("GRVT_TRADING_ACCOUNT_ID")

SYMBOL = "BTC-PERP"
LEVERAGE = 20
INITIAL_INVEST_RATIO = 0.01
MAX_MARTINGALE_COUNT = 5

AVERAGING_DOWN_TRIGGER_PERCENT = -1.0
POSITION_SIDE = 'long'

GRVT_ENV = os.getenv("GRVT_ENV", "testnet")

def validate_config():
    if not all([API_KEY, PRIVATE_KEY, TRADING_ACCOUNT_ID]):
        raise ValueError("API credentials not set in environment.")
    print("Configuration validated successfully.")
