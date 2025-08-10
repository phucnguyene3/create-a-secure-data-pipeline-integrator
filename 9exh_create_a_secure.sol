pragma solidity ^0.8.0;

contract SecureDataPipelineIntegrator {
    address private owner;
    mapping (address => bool) public authorizedSenders;

    struct DataPacket {
        bytes data;
        address sender;
        uint256 timestamp;
    }

    DataPacket[] public dataPackets;

    constructor() {
        owner = msg.sender;
        authorizedSenders[owner] = true;
    }

    modifier onlyOwner() {
        require(msg.sender == owner, "Only owner can perform this action");
        _;
    }

    modifier onlyAuthorizedSender() {
        require(authorizedSenders[msg.sender], "Only authorized sender can perform this action");
        _;
    }

    function addAuthorizedSender(address sender) public onlyOwner {
        authorizedSenders[sender] = true;
    }

    function removeAuthorizedSender(address sender) public onlyOwner {
        authorizedSenders[sender] = false;
    }

    function sendData(bytes memory data) public onlyAuthorizedSender {
        DataPacket memory packet = DataPacket(data, msg.sender, block.timestamp);
        dataPackets.push(packet);
    }

    function retrieveData(uint256 packetIndex) public view returns (bytes memory) {
        require(packetIndex < dataPackets.length, "Packet index out of range");
        return dataPackets[packetIndex].data;
    }

    function testSendAndRetrieveData() public {
        // Authorized sender sends data
        sendData("Hello, world!");

        // Retrieve and verify data
        bytes memory receivedData = retrieveData(0);
        require(keccak256(receivedData) == keccak256("Hello, world!"), "Data corruption detected");
    }
}