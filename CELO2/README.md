# CELO2 - TimeLockEscrow Smart Contract

This repository contains the `TimeLockEscrow` smart contract ready to be deployed to the **Celo** network (Alfajores testnet or Mainnet).

## Instructions for Deployment

1. Open `.env` and insert your deployer wallet private key:
   ```env
   PRIVATE_KEY=0xYOUR_PRIVATE_KEY
   ```

2. Test the contract locally:
   ```bash
   npx hardhat test
   ```

3. Deploy to Celo Alfajores Testnet:
   ```bash
   npm run deploy:celo-testnet
   ```

4. Deploy to Celo Mainnet:
   ```bash
   npm run deploy:celo-mainnet
   ```

Upon deployment, the script will output the deployed contract address.
