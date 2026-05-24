// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;
contract Payroll {
  address payable public employer;
  struct Employee {
    address payable wallet;
    uint256 salary;
    uint256 totalPaid;
    bool active;
  }
  mapping(uint256 => Employee) public employees;
  mapping(address => uint256) public employeeId;
  uint256 public employeeCount;
  event Deposited(uint256 amount);
  event EmployeeAdded(uint256 id, address wallet, uint256 salary);
  event EmployeeRemoved(uint256 id);
  event PaymentSent(uint256 id, address wallet, uint256 amount);
  event AllPaid(uint256 total);
  modifier onlyEmployer() {
    require(msg.sender == employer, "Not employer");
    _;
  }
  constructor() payable {
    employer = payable(msg.sender);
    if(msg.value > 0) emit Deposited(msg.value);
  }
  receive() external payable {
    emit Deposited(msg.value);
  }
  function deposit() external payable onlyEmployer {
    emit Deposited(msg.value);
  }
  function addEmployee(address payable wallet, uint256 salary) external onlyEmployer returns (uint256) {
    require(salary > 0, "Salary must be > 0");
    require(wallet != address(0), "Invalid address");
    employees[employeeCount] = Employee(wallet, salary, 0, true);
    employeeId[wallet] = employeeCount;
    emit EmployeeAdded(employeeCount, wallet, salary);
    return employeeCount++;
  }
  function removeEmployee(uint256 id) external onlyEmployer {
    require(employees[id].active, "Not active");
    employees[id].active = false;
    emit EmployeeRemoved(id);
  }
  function updateSalary(uint256 id, uint256 newSalary) external onlyEmployer {
    require(employees[id].active, "Not active");
    require(newSalary > 0, "Salary must be > 0");
    employees[id].salary = newSalary;
  }
  function payEmployee(uint256 id) external onlyEmployer {
    Employee storage e = employees[id];
    require(e.active, "Not active");
    require(address(this).balance >= e.salary, "Insufficient funds");
    e.totalPaid += e.salary;
    e.wallet.transfer(e.salary);
    emit PaymentSent(id, e.wallet, e.salary);
  }
  function payAll() external onlyEmployer {
    uint256 total = 0;
    for(uint256 i = 0; i < employeeCount; i++) {
      if(employees[i].active) total += employees[i].salary;
    }
    require(address(this).balance >= total, "Insufficient funds");
    for(uint256 i = 0; i < employeeCount; i++) {
      if(employees[i].active) {
        employees[i].totalPaid += employees[i].salary;
        employees[i].wallet.transfer(employees[i].salary);
        emit PaymentSent(i, employees[i].wallet, employees[i].salary);
      }
    }
    emit AllPaid(total);
  }
  function getBalance() external view returns (uint256) {
    return address(this).balance;
  }
  function withdraw(uint256 amount) external onlyEmployer {
    require(address(this).balance >= amount, "Insufficient funds");
    employer.transfer(amount);
  }
}