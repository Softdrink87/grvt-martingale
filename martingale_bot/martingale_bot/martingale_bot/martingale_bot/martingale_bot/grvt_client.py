import config
import time

class GrvtClient:
    def __init__(self):
        print("Initializing MOCK GRVT Client...")
        self.client = None
        print("MOCK GRVT Client initialized.")

    def get_balance(self):
        print("Fetching mock balance: 10000.0 USDT")
        return 10000.0

    def place_order(self, symbol, side, amount, price):
        print(f"Placing MOCK limit {side} order: {amount:.6f} {symbol} at {price}")
        return {'id': 'mock_order_123', 'status': 'open'}

    def get_position(self):
        # Alternate between having a position and not to test both logic paths
        if int(time.time()) % 20 < 10:
            print("MOCK: No position found.")
            return None
        else:
            print("MOCK: Active position found.")
            return {'symbol': config.SYMBOL, 'contracts': 0.1, 'entryPrice': 50500.0, 'side': 'long'}

    def get_current_price(self):
        print("MOCK: Current price is 50000.0 USDT.")
        return 50000.0
