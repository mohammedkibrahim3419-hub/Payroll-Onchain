require("dotenv").config();
const {ethers} = require("ethers");
const compiled = require("./compiled.json");
const CONTRACT = "0xf6258A418E4b41c843C74830224Ac929676481f1";
async function main(){
  const p = new ethers.JsonRpcProvider(process.env.RPC_URL);
  const w = new ethers.Wallet(process.env.PRIVATE_KEY, p);
  const payroll = new ethers.Contract(CONTRACT, compiled.abi, w);
  console.log("Employer:", w.address);
  const bal = await payroll.getBalance();
  console.log("Contract balance:", ethers.formatUnits(bal, 6), "USDC");
  console.log("Adding employee 1...");
  const tx1 = await payroll.addEmployee(w.address, ethers.parseUnits("2", 6));
  await tx1.wait();
  console.log("Adding employee 2...");
  const tx2 = await payroll.addEmployee(w.address, ethers.parseUnits("3", 6));
  await tx2.wait();
  console.log("Employee count:", (await payroll.employeeCount()).toString());
  console.log("Paying all employees...");
  const tx3 = await payroll.payAll();
  const r = await tx3.wait();
  console.log("Payroll done! TX:", r.hash);
  const bal2 = await payroll.getBalance();
  console.log("Remaining balance:", ethers.formatUnits(bal2, 6), "USDC");
}
main().catch(console.error);