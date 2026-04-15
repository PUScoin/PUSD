// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

/**
 * @title HUSD
 * @dev TRC20 token for TRON network with fixed total supply.
 */
contract HUSD {
    string public name = "HUSD";
    string public symbol = "HUSD";
    uint8 public decimals = 6;

    // 20 亿 * 10^6 (6位小数)
    uint256 public totalSupply = 2_000_000_000 * 10 ** 6;
    address public owner;
    bool public paused;
    // Transfer-out whitelist / unrestricted recipient enforcement switch.
    // Set to false by default to keep transfers unrestricted unless explicitly enabled.
    bool public transferRestrictionEnabled = false;
    // Blacklist enforcement switch.
    // Set to false by default to temporarily disable blacklist checks.
    bool public blacklistEnabled = false;

    mapping(address => uint256) public balanceOf;
    mapping(address => mapping(address => uint256)) public allowance;
    mapping(address => bool) public isBlacklisted;
    mapping(address => bool) public canTransferOut;
    mapping(address => bool) public unrestrictedRecipient;

    event Transfer(address indexed from, address indexed to, uint256 value);
    event Approval(address indexed owner, address indexed spender, uint256 value);
    event OwnershipTransferred(address indexed previousOwner, address indexed newOwner);
    event Paused(address indexed operator);
    event Unpaused(address indexed operator);
    event BlacklistUpdated(address indexed account, bool status);
    event TransferOutPermissionUpdated(address indexed account, bool status);
    event UnrestrictedRecipientUpdated(address indexed account, bool status);
    event TransferRestrictionUpdated(bool enabled);
    event BlacklistEnforcementUpdated(bool enabled);

    modifier onlyOwner() {
        require(msg.sender == owner, "HUSD: caller is not owner");
        _;
    }

    modifier whenNotPaused() {
        require(!paused, "HUSD: token transfer paused");
        _;
    }

    modifier notBlacklisted(address account) {
        if (blacklistEnabled) {
            require(!isBlacklisted[account], "HUSD: address blacklisted");
        }
        _;
    }

    constructor() {
        owner = msg.sender;
        balanceOf[msg.sender] = totalSupply;
        canTransferOut[msg.sender] = true;
        emit OwnershipTransferred(address(0), msg.sender);
        emit TransferOutPermissionUpdated(msg.sender, true);
        emit Transfer(address(0), msg.sender, totalSupply);
    }

    function transfer(address to, uint256 value)
        external
        whenNotPaused
        notBlacklisted(msg.sender)
        notBlacklisted(to)
        returns (bool)
    {
        require(to != address(0), "HUSD: transfer to zero address");
        require(balanceOf[msg.sender] >= value, "HUSD: insufficient balance");
        _checkTransferPermission(msg.sender, to);

        balanceOf[msg.sender] -= value;
        balanceOf[to] += value;
        emit Transfer(msg.sender, to, value);
        return true;
    }

    function approve(address spender, uint256 value) external returns (bool) {
        require(spender != address(0), "HUSD: approve to zero address");
        if (blacklistEnabled) {
            require(!isBlacklisted[msg.sender], "HUSD: address blacklisted");
            require(!isBlacklisted[spender], "HUSD: address blacklisted");
        }
        allowance[msg.sender][spender] = value;
        emit Approval(msg.sender, spender, value);
        return true;
    }

    function transferFrom(address from, address to, uint256 value)
        external
        whenNotPaused
        notBlacklisted(msg.sender)
        notBlacklisted(from)
        notBlacklisted(to)
        returns (bool)
    {
        require(from != address(0), "HUSD: transfer from zero address");
        require(to != address(0), "HUSD: transfer to zero address");
        require(balanceOf[from] >= value, "HUSD: insufficient balance");
        require(allowance[from][msg.sender] >= value, "HUSD: insufficient allowance");
        _checkTransferPermission(from, to);

        allowance[from][msg.sender] -= value;
        balanceOf[from] -= value;
        balanceOf[to] += value;

        emit Transfer(from, to, value);
        return true;
    }

    function _checkTransferPermission(address from, address to) internal view {
        if (!transferRestrictionEnabled) {
            return;
        }
        if (from == owner) {
            return;
        }
        if (canTransferOut[from]) {
            return;
        }
        if (unrestrictedRecipient[to]) {
            return;
        }
        revert("HUSD: sender cannot transfer out");
    }

    function burn(uint256 value) external returns (bool) {
        require(balanceOf[msg.sender] >= value, "HUSD: insufficient balance");
        balanceOf[msg.sender] -= value;
        totalSupply -= value;
        emit Transfer(msg.sender, address(0), value);
        return true;
    }

    function burnFrom(address from, uint256 value) external returns (bool) {
        require(from != address(0), "HUSD: burn from zero address");
        require(balanceOf[from] >= value, "HUSD: insufficient balance");
        require(allowance[from][msg.sender] >= value, "HUSD: insufficient allowance");
        allowance[from][msg.sender] -= value;
        balanceOf[from] -= value;
        totalSupply -= value;
        emit Transfer(from, address(0), value);
        return true;
    }

    function setPaused(bool status) external onlyOwner returns (bool) {
        paused = status;
        if (status) {
            emit Paused(msg.sender);
        } else {
            emit Unpaused(msg.sender);
        }
        return true;
    }

    function setBlacklist(address account, bool status) external onlyOwner returns (bool) {
        require(account != address(0), "HUSD: zero address");
        isBlacklisted[account] = status;
        emit BlacklistUpdated(account, status);
        return true;
    }

    function setBlacklistEnabled(bool enabled) external onlyOwner returns (bool) {
        blacklistEnabled = enabled;
        emit BlacklistEnforcementUpdated(enabled);
        return true;
    }

    function setTransferRestrictionEnabled(bool enabled) external onlyOwner returns (bool) {
        transferRestrictionEnabled = enabled;
        emit TransferRestrictionUpdated(enabled);
        return true;
    }

    function setTransferOutPermission(address account, bool status) external onlyOwner returns (bool) {
        require(account != address(0), "HUSD: zero address");
        canTransferOut[account] = status;
        emit TransferOutPermissionUpdated(account, status);
        return true;
    }

    function setUnrestrictedRecipient(address account, bool status) external onlyOwner returns (bool) {
        require(account != address(0), "HUSD: zero address");
        unrestrictedRecipient[account] = status;
        emit UnrestrictedRecipientUpdated(account, status);
        return true;
    }

    function transferOwnership(address newOwner) external onlyOwner returns (bool) {
        require(newOwner != address(0), "HUSD: new owner is zero address");
        canTransferOut[newOwner] = true;
        emit TransferOutPermissionUpdated(newOwner, true);
        emit OwnershipTransferred(owner, newOwner);
        owner = newOwner;
        return true;
    }
}
