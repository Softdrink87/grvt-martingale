import sys
print("--- Attempting to import GrvtCcxt ---")
try:
    from pysdk.grvt_ccxt import GrvtCcxt
    print("Import successful!")
    print(GrvtCcxt)
except Exception as e:
    print(f"IMPORT FAILED: {e}", file=sys.stderr)
print("--- Script finished ---")
