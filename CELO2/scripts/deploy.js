const hre = require("hardhat");

async function main() {
  const networkName = hre.network.name;
  console.log(`Starting deployment to network: ${networkName}...`);

  const [deployer] = await hre.ethers.getSigners();
  console.log(`Deploying contract with account: ${deployer.address}`);

  const balance = await hre.ethers.provider.getBalance(deployer.address);
  console.log(`Account balance: ${hre.ethers.formatEther(balance)} CELO`);

  // Fetch the latest pending nonce from the network to avoid "nonce too low" errors
  const nonce = await hre.ethers.provider.getTransactionCount(deployer.address, "pending");
  console.log(`Using fresh transaction nonce: ${nonce}`);

  const TimeLockEscrow = await hre.ethers.getContractFactory("TimeLockEscrow");
  const escrow = await TimeLockEscrow.deploy({ nonce });

  await escrow.waitForDeployment();
  const contractAddress = await escrow.getAddress();

  console.log("----------------------------------------------------");
  console.log(`🎉 TimeLockEscrow successfully deployed to (${networkName})!`);
  console.log(`📍 Contract Address: ${contractAddress}`);
  console.log("----------------------------------------------------");
}

main().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
