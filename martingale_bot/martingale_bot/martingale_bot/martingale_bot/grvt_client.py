import config
from pysdk.grvt_ccxt import GrvtCcxt

class GrvtClient:
    def __init__(self):
        print("(REAL) Initializing GRVT Client...")
        self.client = GrvtCcxt({
            'apiKey': config.API_KEY,
            'privateKey': config.PRIVATE_KEY,
            'grvt_account_id': config.TRADING_ACCOUNT_ID,
            'grvt_env': config.GRVT_ENV,
        })
        print("(REAL) GRVT Client initialized.")

    def get_balance(self):
        print("(REAL) Fetching balance...")
        balance = self.client.fetch_balance()
        return balance['USDT']['free']

    def place_order(self, symbol, side, amount, price):
        print(f"(REAL) Placing limit {side} order: {amount:.6f} {symbol} at {price}")
        order = self.client.create_order(symbol, 'limit', side, amount, price)
        return order

    def get_position(self):
        print(f"(REAL) Fetching position for {config.SYMBOL}...")
        positions = self.client.fetch_positions([config.SYMBOL])
        if positions:
            return positions[0]
        return None

    def get_current_price(self):
        print(f"(REAL) Fetching price for {config.SYMBOL}...")
        ticker = self.client.fetch_ticker(config.SYMBOL)
        return ticker['last']
