// SPDX-License-Identifier: BUSL-1.1
pragma solidity 0.8.19;

import {IVeArtProxy} from "./interfaces/IVeArtProxy.sol";
import {IVotingEscrow} from "./interfaces/IVotingEscrow.sol";
import {Base64} from "@openzeppelin/contracts/utils/Base64.sol";
import {Strings} from "@openzeppelin/contracts/utils/Strings.sol";

/// @title LiquidClaw ArtProxy (Simplified for BSC launch)
contract VeArtProxy is IVeArtProxy {
    using Strings for uint256;

    IVotingEscrow public immutable ve;

    constructor(address _ve) {
        ve = IVotingEscrow(_ve);
    }

    function tokenURI(uint256 _tokenId) external view returns (string memory) {
        IVotingEscrow.LockedBalance memory locked = ve.locked(_tokenId);
        uint256 amount = uint256(int256(locked.amount));
        string memory json = string(
            abi.encodePacked(
                '{"name":"veLCLAW #', _tokenId.toString(),
                '","description":"LiquidClaw Voting Escrow NFT on BNB Chain",',
                '"attributes":[{"trait_type":"Locked","value":"', (amount / 1e18).toString(), ' LCLAW"}]}'
            )
        );
        return string(abi.encodePacked("data:application/json;base64,", Base64.encode(bytes(json))));
    }

    // Art stubs — full generative art to be added in v2
    function lineArtPathsOnly(uint256) external pure returns (bytes memory) { return ""; }
    function generateConfig(uint256) external pure returns (Config memory cfg) { return cfg; }
    function twoStripes(Config memory, int256) external pure returns (Point[100] memory) {}
    function circles(Config memory, int256) external pure returns (Point[100] memory) {}
    function interlockingCircles(Config memory, int256) external pure returns (Point[100] memory) {}
    function corners(Config memory, int256) external pure returns (Point[100] memory) {}
    function curves(Config memory, int256) external pure returns (Point[100] memory) {}
    function spiral(Config memory, int256) external pure returns (Point[100] memory) {}
    function explosion(Config memory, int256) external pure returns (Point[100] memory) {}
    function wormhole(Config memory, int256) external pure returns (Point[100] memory) {}
}
