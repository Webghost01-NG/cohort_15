require("@nomicfoundation/hardhat-toolbox");
require("dotenv").config();

const rawPrivateKey = process.env.PRIVATE_KEY || "";

const isValidKey =
  /^0x[0-9a-fA-F]{64}$/.test(rawPrivateKey) ||
  /^[0-9a-fA-F]{64}$/.test(rawPrivateKey);

const PRIVATE_KEY = isValidKey
  ? rawPrivateKey.startsWith("0x")
    ? rawPrivateKey
    : `0x${rawPrivateKey}`
  : "0xac0974bec39a17e36ba4a6b4d238ff944bacb478cbed5efcae784d7bf4f2ff80";

const CELO_SEPOLIA_RPC_URL =
  process.env.CELO_RPC_URL ||
  "https://forno.celo-sepolia.celo-testnet.org/";

const CELO_MAINNET_RPC_URL =
  process.env.CELO_MAINNET_RPC_URL ||
  "https://forno.celo.org";

module.exports = {
  solidity: "0.8.20",

  networks: {
    hardhat: {},

    celo: {
      url: CELO_MAINNET_RPC_URL,
      accounts: [PRIVATE_KEY],
      chainId: 42220,
    },

    celoSepolia: {
      url: CELO_SEPOLIA_RPC_URL,
      accounts: [PRIVATE_KEY],
      chainId: 11142220,
    },
  },

  etherscan: {
    apiKey: process.env.ETHERSCAN_API_KEY,

    customChains: [
      {
        network: "celoSepolia",
        chainId: 11142220,
        urls: {
          apiURL: "https://api.etherscan.io/v2/api",
          browserURL: "https://sepolia.celoscan.io",
        },
      },

      {
        network: "celo",
        chainId: 42220,
        urls: {
          apiURL: "https://api.etherscan.io/v2/api",
          browserURL: "https://celoscan.io",
        },
      },
    ],
  },
};