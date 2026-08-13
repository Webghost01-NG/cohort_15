const { expect } = require('chai');
const { ethers } = require('hardhat');

describe('StudentRegistry', function () {
  let registry, deployer, alice;

  beforeEach(async function () {
    [deployer, alice] = await ethers.getSigners();
    const Factory = await ethers.getContractFactory('StudentRegistry');
    registry = await Factory.deploy();
    await registry.waitForDeployment();
  });

  it('registers a student and retrieves by id and address', async function () {
    await registry.connect(alice).registerStudent('Alice', 21, 'alice@example.com');
    const my = await registry.connect(alice).getMyStudent();
    const id = my[0];

    const studentById = await registry.getStudentById(id);
    expect(studentById[1]).to.equal('Alice');

    const studentByAddr = await registry.connect(alice).getMyStudent();
    expect(studentByAddr[1]).to.equal('Alice');
  });

  it('allows student to update their record', async function () {
    await registry.connect(alice).registerStudent('Alice', 21, 'alice@example.com');
    const my = await registry.connect(alice).getMyStudent();
    const id = my[0];

    await registry.connect(alice).updateStudent(id, 'Alice A.', 22, 'alice.a@example.com');
    const updated = await registry.getStudentById(id);
    expect(updated[1]).to.equal('Alice A.');
    expect(updated[2]).to.equal(22);
  });
});
