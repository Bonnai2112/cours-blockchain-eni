import hardhatToolboxViemPlugin from "@nomicfoundation/hardhat-toolbox-viem";
import { configVariable, defineConfig } from "hardhat/config";
import path from "node:path";

// Salle derrière un proxy filtrant (binaries.soliditylang.org inaccessible) ?
// `npm i -D solc@0.8.28` puis SOLC_PATH=node_modules/solc/soljson.js npx hardhat test
const customCompiler = process.env.SOLC_PATH ? { path: path.resolve(process.env.SOLC_PATH) } : {};

export default defineConfig({
  plugins: [hardhatToolboxViemPlugin],
  solidity: {
    profiles: {
      default: {
        version: "0.8.28",
        ...customCompiler,
      },
      production: {
        version: "0.8.28",
        settings: { optimizer: { enabled: true, runs: 200 } },
        ...customCompiler,
      },
    },
  },
  paths: {
    // Les tests Solidity (*.t.sol) vivent dans test/, à côté des tests TypeScript
    tests: { solidity: "./test" },
  },
  networks: {
    // Réseau de test public : utilisé par le job `deploy` de la CI si les secrets existent
    sepolia: {
      type: "http",
      chainType: "l1",
      url: configVariable("SEPOLIA_RPC_URL"),
      accounts: [configVariable("SEPOLIA_PRIVATE_KEY")],
    },
  },
});
