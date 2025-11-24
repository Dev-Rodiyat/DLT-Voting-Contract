// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;

contract DLTVotingContract {

    enum Phases {None, Created, Rejected, Accepted, Executed}

    struct Proposal {
        string title;
        string description;
        address creator;
        address[] voters;
        uint8 votes;
        Phases _phase;
        uint256 deadline;
    }

    uint8 quorum = 6;

    uint256 proposalId;

    mapping (uint256 id => Proposal) private proposals;
    mapping (uint256 id => mapping(address user => bool)) private hasVoted;

    event ProposalCreated(address owner, uint proposal_id, uint time);
    event Voted(address voter, uint proposal_id, uint time);
    event ProposalAccepted(uint votes, uint time);
    event ProposalExecuted(uint votes, uint time);

    function createProposal (string calldata _title, string calldata _desc, uint _deadline) external {
        require(msg.sender != address(0), "Invalid caller");
        require(_deadline > 0, "Deadline should be in the future");

        Proposal memory _proposal;

        _proposal.title = _title;
        _proposal.description = _desc;
        _proposal.creator = msg.sender;
        _proposal._phase = Phases.Created;
        _proposal.deadline = block.timestamp + _deadline;

        proposalId += 1;
        proposals[proposalId] = _proposal;

        emit ProposalCreated(msg.sender, proposalId, block.timestamp);
    }

    function voteOnProposal (uint256 _id) external  {
        require(msg.sender != address(0), "Invalid caller");
        require(proposalId >= _id, "Wrong ID");
        require(!hasVoted[_id][msg.sender], "Vote only once per proposal");

        Proposal storage _proposal = proposals[_id];
        if(block.timestamp >= _proposal.deadline) {
            _proposal._phase = Phases.Rejected;
            revert("Deadline has reached");
        }

        require(_proposal.votes < quorum, "Quorum reached");

        _proposal.votes += 1;
        _proposal.voters.push(msg.sender);

        if(_proposal.votes == quorum) {
            emit ProposalAccepted(_proposal.votes, block.timestamp);
            _proposal._phase == Phases.Accepted;
        }

        hasVoted[_id][msg.sender] = true;
         emit Voted(msg.sender, _id, block.timestamp);
    }

    function getProposal (uint _id) external view returns (Proposal memory) {
        require(proposalId >= _id, "Wrong ID");
        return proposals[_id];
    } 

}