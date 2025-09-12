import { validateConfig } from './config';
import { GrvtClient } from './grvtClient';
import { MartingaleBot } from './martingaleLogic';

const sleep = (ms: number) => new Promise(resolve => setTimeout(resolve, ms));

async function main() {
  console.log('--- Starting Martingale Bot (Node.js) ---');
  try {
    validateConfig();
  } catch (e) {
    console.error('FATAL:', e);
    return;
  }

  const client = new GrvtClient();
  const bot = new MartingaleBot(client);

  console.log('\n*** Bot is starting main loop. ***\n');
  // eslint-disable-next-line no-constant-condition
  while (true) {
    await bot.runStep();
    const sleepDuration = 5000; // 5 seconds
    console.log(`--- Loop finished, sleeping for ${sleepDuration / 1000} seconds ---`);
    await sleep(sleepDuration);
  }
}

main().catch(e => {
  console.error('An unexpected error occurred at the top level:', e);
  process.exit(1);
});
