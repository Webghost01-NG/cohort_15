const hre = require('hardhat');
require('dotenv').config();

async function main() {
  const [deployer] = await hre.ethers.getSigners();
  console.log('Deploying with', deployer.address);

  const StudentRegistry = await hre.ethers.getContractFactory('StudentRegistry');
  const registry = await StudentRegistry.deploy();
  await registry.waitForDeployment();
  const address = await registry.getAddress();
  console.log('StudentRegistry deployed to:', address);

  // Attempt automatic verification if ETHERSCAN_API_KEY is provided
  try {
    if (process.env.ETHERSCAN_API_KEY) {
      console.log('Verifying contract on Etherscan...');
      await hre.run('verify:verify', {
        address: address,
        constructorArguments: []
      });
      console.log('Verification submitted.');
    } else {
      console.log('No ETHERSCAN_API_KEY set; skipping verification.');
    }
  } catch (err) {
    console.warn('Verification failed or pending:', err.message || err);
  }
}

main().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
