// SPDX-License-Identifier: BUSL-1.1
pragma solidity 0.8.19;

import "forge-std/Script.sol";
import "../contracts/Aero.sol";
import "../contracts/Pool.sol";
import "../contracts/Router.sol";
import "../contracts/VeArtProxy.sol";
import "../contracts/VotingEscrow.sol";
import "../contracts/Voter.sol";
import "../contracts/Minter.sol";
import "../contracts/RewardsDistributor.sol";
import "../contracts/factories/PoolFactory.sol";
import "../contracts/factories/GaugeFactory.sol";
import "../contracts/factories/VotingRewardsFactory.sol";
import "../contracts/factories/ManagedRewardsFactory.sol";
import "../contracts/factories/FactoryRegistry.sol";
import "../contracts/interfaces/IWETH.sol";

/// @title Deploy LiquidClaw Core to BSC Mainnet
contract DeployBSC is Script {
    address constant WBNB = 0xbb4CdB9CBd36B01bD1cBaEBF2De08d9173bc095c;
    address constant USDC = 0x8AC76a51cc950d9822D68b83fE1Ad97B32Cd580d;
    address constant USDT = 0x55d398326f99059fF775485246999027B3197955;

    function run() external {
        uint256 deployerPK = vm.envUint("PRIVATE_KEY");
        address deployer = vm.addr(deployerPK);
        console.log("Deployer:", deployer);

        vm.startBroadcast(deployerPK);

        // 1. LCLAW Token
        Aero lclaw = new Aero();
        console.log("LCLAW:", address(lclaw));

        // 2. Pool implementation (clone template)
        Pool poolImpl = new Pool();
        console.log("Pool Implementation:", address(poolImpl));

        // 3. Factories
        PoolFactory poolFactory = new PoolFactory(address(poolImpl));
        VotingRewardsFactory votingRewardsFactory = new VotingRewardsFactory();
        GaugeFactory gaugeFactory = new GaugeFactory();
        ManagedRewardsFactory managedRewardsFactory = new ManagedRewardsFactory();
        console.log("PoolFactory:", address(poolFactory));

        // 4. Factory Registry
        FactoryRegistry factoryRegistry = new FactoryRegistry(
            address(poolFactory),
            address(votingRewardsFactory),
            address(gaugeFactory),
            address(managedRewardsFactory)
        );
        console.log("FactoryRegistry:", address(factoryRegistry));

        // 5. VotingEscrow (forwarder = address(0) to use direct msg.sender)
        VotingEscrow escrow = new VotingEscrow(address(0), address(lclaw), address(factoryRegistry));
        console.log("VotingEscrow:", address(escrow));

        // 6. VeArtProxy
        VeArtProxy artProxy = new VeArtProxy(address(escrow));
        escrow.setArtProxy(address(artProxy));
        console.log("VeArtProxy:", address(artProxy));

        // 7. Voter
        Voter voter = new Voter(address(0), address(escrow), address(factoryRegistry));
        console.log("Voter:", address(voter));

        // 8. RewardsDistributor
        RewardsDistributor rewardsDistributor = new RewardsDistributor(address(escrow));
        console.log("RewardsDistributor:", address(rewardsDistributor));

        // 9. Router (forwarder, factoryRegistry, factory, voter, weth)
        Router router = new Router(
            address(0),
            address(factoryRegistry),
            address(poolFactory),
            address(voter),
            WBNB
        );
        console.log("Router:", address(router));

        // 10. Minter
        Minter minter = new Minter(address(voter), address(escrow), address(rewardsDistributor));
        console.log("Minter:", address(minter));

        // ── Configure ──

        lclaw.setMinter(address(minter));
        escrow.setVoterAndDistributor(address(voter), address(rewardsDistributor));
        escrow.setTeam(deployer);

        voter.initialize(new address[](0), address(minter));
        voter.setEmergencyCouncil(deployer);
        voter.setEpochGovernor(deployer);

        // Whitelist tokens
        voter.whitelistToken(address(lclaw), true);
        voter.whitelistToken(WBNB, true);
        voter.whitelistToken(USDC, true);
        voter.whitelistToken(USDT, true);

        // Pool fees
        poolFactory.setFee(true, 1);   // stable: 0.01%
        poolFactory.setFee(false, 30);  // volatile: 0.30%

        vm.stopBroadcast();

        console.log("\n========================================");
        console.log("  LiquidClaw BSC Deploy Complete");
        console.log("========================================");
        console.log("LCLAW:              ", address(lclaw));
        console.log("Router:             ", address(router));
        console.log("PoolFactory:        ", address(poolFactory));
        console.log("VotingEscrow:       ", address(escrow));
        console.log("Voter:              ", address(voter));
        console.log("Minter:             ", address(minter));
        console.log("RewardsDistributor: ", address(rewardsDistributor));
        console.log("FactoryRegistry:    ", address(factoryRegistry));
        console.log("========================================\n");
    }
}
