require("dotenv").config();

module.exports = {
  networks: {
    shasta: {
      privateKey: process.env.DEPLOYER_PRIVATE_KEY,
      consume_user_resource_percent: 30,
      feeLimit: 1_000_000_000,
      fullHost: "https://api.shasta.trongrid.io",
      network_id: "2",
    },
    nile: {
      privateKey: process.env.DEPLOYER_PRIVATE_KEY,
      consume_user_resource_percent: 30,
      feeLimit: 1_000_000_000,
      fullHost: "https://nile.trongrid.io",
      network_id: "3",
    },
    mainnet: {
      privateKey: process.env.DEPLOYER_PRIVATE_KEY,
      consume_user_resource_percent: 30,
      feeLimit: 1_000_000_000,
      fullHost: "https://api.trongrid.io",
      network_id: "1",
    },
  },
  compilers: {
    solc: {
      version: "0.8.25",
    },
  },
};
