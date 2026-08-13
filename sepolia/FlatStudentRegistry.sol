// Sources flattened with hardhat v2.29.0 https://hardhat.org

// SPDX-License-Identifier: MIT

// File contracts/StudentRegistry.sol

// Original license: SPDX_License_Identifier: MIT
pragma solidity ^0.8.17;

contract StudentRegistry {
    address public owner;
    uint256 private nextId = 1;

    struct Student {
        uint256 id;
        string name;
        uint8 age;
        string email;
        address wallet;
        bool exists;
    }

    mapping(uint256 => Student) private studentsById;
    mapping(address => uint256) private idByWallet;

    event StudentRegistered(uint256 indexed id, address indexed wallet, string name);
    event StudentUpdated(uint256 indexed id, address indexed wallet);
    event StudentRemoved(uint256 indexed id, address indexed wallet);

    modifier onlyOwner() {
        require(msg.sender == owner, "only owner");
        _;
    }

    modifier onlyStudentOrOwner(uint256 id) {
        require(studentsById[id].exists, "student not found");
        require(
            msg.sender == studentsById[id].wallet || msg.sender == owner,
            "not authorized"
        );
        _;
    }

    constructor() {
        owner = msg.sender;
    }

    function registerStudent(string calldata name, uint8 age, string calldata email) external returns (uint256) {
        require(idByWallet[msg.sender] == 0, "already registered");

        uint256 id = nextId++;
        studentsById[id] = Student({
            id: id,
            name: name,
            age: age,
            email: email,
            wallet: msg.sender,
            exists: true
        });
        idByWallet[msg.sender] = id;

        emit StudentRegistered(id, msg.sender, name);
        return id;
    }

    function updateStudent(uint256 id, string calldata name, uint8 age, string calldata email) external onlyStudentOrOwner(id) {
        Student storage s = studentsById[id];
        s.name = name;
        s.age = age;
        s.email = email;
        emit StudentUpdated(id, s.wallet);
    }

    function removeStudent(uint256 id) external onlyOwner {
        Student storage s = studentsById[id];
        require(s.exists, "student not found");
        address wallet = s.wallet;
        delete idByWallet[wallet];
        delete studentsById[id];
        emit StudentRemoved(id, wallet);
    }

    function getStudentById(uint256 id) external view returns (uint256, string memory, uint8, string memory, address) {
        Student storage s = studentsById[id];
        require(s.exists, "student not found");
        return (s.id, s.name, s.age, s.email, s.wallet);
    }

    function getMyStudent() external view returns (uint256, string memory, uint8, string memory, address) {
        uint256 id = idByWallet[msg.sender];
        require(id != 0, "not registered");
        Student storage s = studentsById[id];
        return (s.id, s.name, s.age, s.email, s.wallet);
    }
}
