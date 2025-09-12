import config
from grvt_client import GrvtClient

class MartingaleBot:
    def __init__(self, client: GrvtClient):
        self.client = client
        self.martingale_level = 0
        self.initial_investment = 0
        print("Martingale Bot logic initialized.")

    def run_step(self):
        print(f"\n--- Bot Step | Martingale Level: {self.martingale_level} ---")
        try:
            position = self.client.get_position()

            if position is None or position.get('contracts', 0) == 0:
                print("State: No active position.")
                if self.martingale_level != 0:
                    print("Position closed. Resetting.")
                    self.martingale_level = 0
                self.place_initial_order()
            else:
                print(f"State: Active position found: {position}")
                self.manage_existing_position(position)
        except Exception as e:
            print(f"Error in bot step: {e}")

    def place_initial_order(self):
        if self.martingale_level != 0: return
        print("Action: Placing initial order...")
        balance = self.client.get_balance()
        price = self.client.get_current_price()
        if balance <= 0 or price is None: return

        self.initial_investment = balance * config.INITIAL_INVEST_RATIO
        order_amount = (self.initial_investment * config.LEVERAGE) / price

        self.client.place_order(config.SYMBOL, config.POSITION_SIDE, order_amount, price)
        self.martingale_level = 1
        print(f"Initial order placed. New level: 1")

    def manage_existing_position(self, position):
        entry_price = float(position.get('entryPrice', 0))
        current_price = self.client.get_current_price()
        if current_price is None: return

        pnl = ((current_price - entry_price) / entry_price) * 100
        if config.POSITION_SIDE == 'short': pnl = -pnl
        print(f"Analysis: PnL={pnl:.2f}%")

        if pnl >= 0:
            print("Action: Breakeven. Simulating close.")
            # In real version, would place closing order.
            self.martingale_level = 0
            return

        if pnl < config.AVERAGING_DOWN_TRIGGER_PERCENT:
            if self.martingale_level >= config.MAX_MARTINGALE_COUNT:
                print("Holding: Max martingale level reached.")
                return

            self.martingale_level += 1
            print(f"Action: Averaging down to level {self.martingale_level}.")
            order_amount = (self.initial_investment * (2**(self.martingale_level-1)) * config.LEVERAGE) / current_price
            self.client.place_order(config.SYMBOL, config.POSITION_SIDE, order_amount, current_price)
