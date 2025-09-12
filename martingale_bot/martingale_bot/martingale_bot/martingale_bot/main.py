import time, sys
import config
from grvt_client import GrvtClient
from martingale_logic import MartingaleBot

def main():
    print("--- Starting Martingale Bot ---")
    try:
        config.validate_config()
    except Exception as e:
        print(f"Error: {e}", file=sys.stderr)
        return

    try:
        client = GrvtClient()
        bot = MartingaleBot(client)
    except Exception as e:
        print(f"Error initializing client or bot: {e}", file=sys.stderr)
        return

    print("\n*** Bot is starting main loop. ***\n")
    while True:
        bot.run_step()
        sleep_duration = 10
        print(f"--- Loop finished, sleeping for {sleep_duration} seconds ---")
        time.sleep(sleep_duration)

if __name__ == "__main__":
    main()
