require("@nomicfoundation/hardhat-toolbox");
require("dotenv").config();

const rawPrivateKey = process.env.PRIVATE_KEY || "";
const isValidKey = /^0x[0-9a-fA-F]{64}$/.test(rawPrivateKey) || /^[0-9a-fA-F]{64}$/.test(rawPrivateKey);

const PRIVATE_KEY = isValidKey 
  ? (rawPrivateKey.startsWith("0x") ? rawPrivateKey : `0x${rawPrivateKey}`)
  : "0xac0974bec39a17e36ba4a6b4d238ff944bacb478cbed5efcae784d7bf4f2ff80";

const MANTLE_RPC_URL = process.env.MANTLE_RPC_URL || "https://rpc.sepolia.mantle.xyz";

module.exports = {
  solidity: "0.8.20",
  networks: {
    hardhat: {},
    mantle: {
      url: process.env.MANTLE_MAINNET_RPC_URL || "https://rpc.mantle.xyz",
      accounts: [PRIVATE_KEY],
      chainId: 5000
    },
    mantleTestnet: {
      url: MANTLE_RPC_URL,
      accounts: [PRIVATE_KEY],
      chainId: 5003
    },
    mantleSepolia: {
      url: MANTLE_RPC_URL,
      accounts: [PRIVATE_KEY],
      chainId: 5003
    }
  }
  ,
  etherscan: {
    apiKey: process.env.ETHERSCAN_API_KEY,
    customChains: [
      {
        network: "mantleSepolia",
        chainId: 5003,
        urls: {
          apiURL: "https://explorer.testnet.mantle.xyz/api",
          browserURL: "https://explorer.testnet.mantle.xyz"
        }
      },
      {
        network: "mantle",
        chainId: 5000,
        urls: {
          apiURL: "https://explorer.mantle.xyz/api",
          browserURL: "https://explorer.mantle.xyz"
        }
      }
    ]
  }
};
