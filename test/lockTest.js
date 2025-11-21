const { expect } = require("chai");
const { ethers } = require("hardhat");

describe("Lock Contract", function () {
    let usdt, lock;
    let deployer, user;

    before(async function () {
        [deployer, user] = await ethers.getSigners();

        // Deploy USDT contract (as deployer)
        const USDT = await ethers.getContractFactory("MockUSDT");
        usdt = await USDT.connect(deployer).deploy();
        await usdt.deployed();

        // Deploy Lock contract (as deployer)
        const Lock = await ethers.getContractFactory("Lock");
        lock = await Lock.connect(deployer).deploy(usdt.address);
        await lock.deployed();

        // Mint 1000 USDT to user (as deployer)
        await usdt.connect(deployer).mint(user.address, ethers.utils.parseUnits("1000", 18));
    });

    it("Should handle complete deposit/withdraw flow", async function () {
        const depositAmount = ethers.utils.parseUnits("100", 18);

        // 1. User approves Lock to spend USDT
        await usdt.connect(user).approve(lock.address, depositAmount);
        expect(await usdt.allowance(user.address, lock.address)).to.equal(depositAmount);

        // 2. User deposits USDT
        await expect(() => lock.connect(user).deposit(depositAmount))
            .to.changeTokenBalance(usdt, lock.address, depositAmount);
        
        expect(await lock.pendingBalance(user.address)).to.equal(depositAmount);

        // 3. User withdraws USDT
        await expect(() => lock.connect(user).withdraw())
            .to.changeTokenBalance(usdt, user.address, depositAmount);
        
        expect(await lock.pendingBalance(user.address)).to.equal(0);
    });
});