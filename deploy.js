require("dotenv").config();
const {ethers,ContractFactory} = require("ethers");
const compiled = require("./compiled.json");
async function main(){
const p = new ethers.JsonRpcProvider(process.env.RPC_URL);
const w = new ethers.Wallet(process.env.PRIVATE_KEY, p);
console.log("From:", w.address);
const f = new ContractFactory(compiled.abi, compiled.bytecode, w);
console.log("Deploying...");
const deposit = ethers.parseUnits("10", 6);
const c = await f.deploy({value: deposit});
console.log("TX:", c.deploymentTransaction().hash);
await c.waitForDeployment();
console.log("Deployed at:", await c.getAddress());
console.log("Deposited 10 USDC into contract");
}
main().catch(console.error);