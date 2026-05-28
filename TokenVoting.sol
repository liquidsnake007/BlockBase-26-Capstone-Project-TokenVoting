// SPDX-License-Identifier: MIT
pragma solidity ^0.8.10;

import "@openzeppelin/contracts/token/ERC20/IERC20.sol";

contract TokenVoting {

    // ─────────────────────────────────────────────────────────────
    //  Storage
    // ─────────────────────────────────────────────────────────────

    address public owner;
    IERC20  public voteToken;
    bool    private _votingOpen;

    struct Candidate {
        string  name;
        string  description;
        uint256 totalVotes;
    }

    Candidate[] private candidates;

    mapping(address => bool) private _hasVoted;

    // ─────────────────────────────────────────────────────────────
    //  Events
    // ─────────────────────────────────────────────────────────────

    event CandidateAdded(
        uint256 indexed candidateId,
        string  name,
        string  description
    );

    event VoteCast(
        address indexed voter,
        uint256 indexed candidateId,
        uint256 weight
    );

    event VotingClosed(
        uint256 indexed winnerId,
        string  winnerName,
        uint256 winnerVotes
    );

    // ─────────────────────────────────────────────────────────────
    //  Modifiers
    // ─────────────────────────────────────────────────────────────

    modifier onlyOwner() {
        require(msg.sender == owner, "TokenVoting: caller is not the owner");
        _;
    }

    modifier whileOpen() {
        require(_votingOpen, "TokenVoting: voting is not open");
        _;
    }

    // ─────────────────────────────────────────────────────────────
    //  Constructor
    // ─────────────────────────────────────────────────────────────

    constructor(address tokenAddress) {
        require(tokenAddress != address(0), "TokenVoting: zero token address");
        owner      = msg.sender;
        voteToken  = IERC20(tokenAddress);
        _votingOpen = true;
    }

    // ─────────────────────────────────────────────────────────────
    //  Owner actions
    // ─────────────────────────────────────────────────────────────

    function addCandidate(string calldata name, string calldata description)
        external
        onlyOwner
        whileOpen
    {
        require(bytes(name).length > 0, "TokenVoting: name cannot be empty");
        uint256 id = candidates.length;
        candidates.push(Candidate({ name: name, description: description, totalVotes: 0 }));
        emit CandidateAdded(id, name, description);
    }

    function closeVoting() external onlyOwner whileOpen {
        _votingOpen = false;
        uint256 winnerId = _getWinnerId();
        emit VotingClosed(
            winnerId,
            candidates[winnerId].name,
            candidates[winnerId].totalVotes
        );
    }

    // ─────────────────────────────────────────────────────────────
    //  Voter actions
    // ─────────────────────────────────────────────────────────────

    function vote(uint256 candidateId, uint256 amount) external whileOpen {
        require(!_hasVoted[msg.sender],           "TokenVoting: address has already voted");
        require(candidateId < candidates.length,  "TokenVoting: invalid candidate id");
        require(amount > 0,                        "TokenVoting: amount must be greater than zero");

        // Pull tokens from voter into this contract.
        bool ok = voteToken.transferFrom(msg.sender, address(this), amount);
        require(ok, "TokenVoting: token transfer failed");

        _hasVoted[msg.sender]               = true;
        candidates[candidateId].totalVotes += amount;

        emit VoteCast(msg.sender, candidateId, amount);
    }

    // ─────────────────────────────────────────────────────────────
    //  View functions
    // ─────────────────────────────────────────────────────────────

    function votingOpen() external view returns (bool) {
        return _votingOpen;
    }

    function getCandidateCount() external view returns (uint256) {
        return candidates.length;
    }

    function getCandidate(uint256 id)
        external
        view
        returns (string memory name, string memory description, uint256 totalVotes)
    {
        require(id < candidates.length, "TokenVoting: invalid candidate id");
        Candidate storage c = candidates[id];
        return (c.name, c.description, c.totalVotes);
    }

    ///         Reverts if no candidates have been added.
    ///         Ties are broken in favour of the lower index (first added).
    function getWinnerId() external view returns (uint256) {
        return _getWinnerId();
    }

    function hasVoted(address voter) external view returns (bool) {
        return _hasVoted[voter];
    }

    // ─────────────────────────────────────────────────────────────
    //  Internal helpers
    // ─────────────────────────────────────────────────────────────

    function _getWinnerId() internal view returns (uint256 winnerId) {
        require(candidates.length > 0, "TokenVoting: no candidates registered");
        uint256 maxVotes = 0;
        winnerId = 0;
        for (uint256 i = 0; i < candidates.length; i++) {
            if (candidates[i].totalVotes > maxVotes) {
                maxVotes = candidates[i].totalVotes;
                winnerId = i;
            }
        }
    }
}
