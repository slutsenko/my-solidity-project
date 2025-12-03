//SPDX-License-Identifier: MIT
pragma solidity 0.8.21;
contract Granny{
    uint8 public counter; 
    uint256 public bank; 
    address public owner; 

    struct Grandchild{
        string name;
        uint256 birthday;
        bool alreadyGotMoney;
        bool exist; 
    }

address[] public arrGrandchilds;
mapping(address => Grandchild) public grandchilds;

constructor() {
    owner = msg.sender;
    counter = 0;
}

modifier onlyOwner() {
    require(msg.sender == owner, "You are not owner");
    _;
}

function addGrandChild (
    address walletAddress,
    string memory name,
    uint birthday
) public onlyOwner {
    require(birthday > 0, "Smth wrong");
    require(
        grandchilds[walletAddress].exist == false, 
        "alredy exist"
    );
grandchilds[walletAddress] = (
    Grandchild(name, birthday, false, true)
);
arrGrandchilds.push(walletAddress);
counter ++;

emit NewGrandChild(walletAddress, name, birthday);
}

function balanceOf() public view returns (uint256) {
    return address(this).balance;
}

receive() external payable {
    bank += msg.value;
 }

function readGrandChildsArray(uint cursor, uint length) public view returns (address[] memory) {
address[] memory array = new address[] (length);
uint counter2 = 0; 
for (uint i = cursor; i < cursor+length; i++) {
    array[counter2] = arrGrandchilds[i];
    counter2 ++;
}
return array;
}

function withdraw() public {
    address payable walletAddress = payable(msg.sender);

    require(
        grandchilds[walletAddress].exist == true,
        "no such GChild"
    );
    require(
        block.timestamp > grandchilds[walletAddress].birthday,
        "hasnt arrived yet"
    );
    require(
        grandchilds[walletAddress].alreadyGotMoney == false,
        "already received"
    );

    uint256 amount = bank / counter;
    grandchilds[walletAddress].alreadyGotMoney == true; 

    (bool success, ) = walletAddress.call{value: amount}("");
    require(success);

    emit GotMoney(walletAddress);

}

event NewGrandChild(address indexed walletAddress, string name, uint256 birthday);
event GotMoney(address indexed walletAddress);
}


