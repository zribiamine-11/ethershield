# Journal

## 2026-11-23 — Amine
- Installed Foundry, Slither, OpenZeppelin on Kali VM
- Problem: Foundry needs recent glibc, Ubuntu 20.04 and Red Hat failed, switched to Kali
- Connected VS Code to Kali via SSH
- Created project, wrote VulnerableVault.sol (reentrancy bug)
- Slither confirmed the reentrancy vulnerability
- Pushed everything to GitHub
- Next: write exploit test, then fix the bug

## 2026-11-26 — Amine
- Wrote 5 more vulnerable contracts: AccessControl, VulnerableTxOrigin, VulnerableSignature, mev (front-running), Dos
- Ran forge build: all compiled successfully, Foundry's built-in linter correctly flagged reentrancy-eth, tx-origin, calls-loop, missing-zero-check
- Ran Slither on src/vulnerable/: confirmed reentrancy-eth, tx-origin, calls-loop, arbitrary-send-eth findings across the contracts
- Saved audit output to docs/slither-report-vulnerable.txt
- Problem: git push hung with no prompt after GitHub token expired
- Fixed: regenerated Personal Access Token, cleared old credentials, push now works
- Next: write attacker contracts and Forge tests to exploit Access Control first, then the others
## 2026-12-21 — Nermin
- Confirmed the reentrancy bug in VulnerableVault.sol: withdraw() sends ETH
  (call) before resetting balances[msg.sender] to 0, breaking
  Checks-Effects-Interactions and allowing repeated withdrawals via receive()
- Wrote AttackerVulnerableVault.sol: deposits ETH, triggers withdraw(),
  re-enters via receive() while the vault still holds funds
- Wrote VulnerableVault.t.sol with two tests:
  - test_Reentrancy_ExploitsVulnerableVault(): proves the attack drains the vault
  - test_Reentrancy_FixedVaultBlocksAttack(): proves the fix blocks it
- Wrote the fix VulnerableVaultFixed.sol: moved balances[msg.sender] = 0
  before the external call (Checks-Effects-Interactions)
- Ran Slither before/after: reentrancy-eth finding disappears after the fix
  (reports/VulnerableVault.txt vs reports/VulnerableVaultFixed.txt)
- Fixed Solidity formatting (forge fmt) across the whole project to pass CI
- All 4 tests pass (forge test)
- Next: Access Control vulnerability
## 2026-12-22 — Nermin
- Analyzed AccessControl.sol and identified 3 vulnerabilities: unauthorized ownership transfer, unauthorized pause control, and unauthorized fund withdrawal.
- Created AccessControlFixed.sol with `onlyOwner`, zero-address validation, pause protection, and reentrancy protection.
- Created AttackerAccessControl.sol to demonstrate the 3 attacks.
- Created AccessControl.t.sol with 6 tests (3 attacks + 3 security checks).
- Ran `forge build`: compilation successful.
- Ran `forge test --match-path test/AccessControl.t.sol -vv`: all 6 tests passed.
- Used `-vvvv` to observe ownership takeover and unauthorized withdrawal of 5 ETH.
- Ran Slither on AccessControl.sol: 4 findings detected (arbitrary-send-eth, missing-zero-check, solc-version, naming-convention).
- Next: audit AccessControlFixed.sol and generate audit reports.
## 2026-12-23 — Nermin
- Analyzed DelegatecallInjection.sol and identified arbitrary delegatecall as the main vulnerability.
- Created AttackerDelegatecall.sol and demonstrated storage manipulation (owner takeover and value overwrite to 1337).
- Ran Slither on the vulnerable contract: 6 findings detected.
- Created DelegatecallInjectionFixed.sol: removed delegatecall and added owner-only functions with zero-address validation.
- Updated DelegatecallInjection.t.sol with 5 tests covering the exploit and security protections.
- Ran forge build successfully and all 5 tests passed.
- Ran Slither before/after: controlled-delegatecall finding disappeared; only solc-version warning remains in the fixed contract.
- Generated Slither audit reports in TXT and JSON formats.
- Next: move to the next vulnerability module.

## 2026-12-23 — Nermin
- Analyzed Dos.sol and identified a Denial of Service vulnerability in refundAll().
- Created AttackerDos.sol to demonstrate how a malicious participant can block all refunds.
- Created Dos.t.sol and confirmed that one malicious participant causes the entire refund transaction to revert.
- Ran Slither on the vulnerable contract: 5 findings detected.
- Created DosFixed.sol using the Pull Payment pattern, allowing each participant to withdraw independently.
- Updated AttackerDos.sol and Dos.t.sol to test the fixed contract.
- Ran forge build successfully and all 3 Foundry tests passed.
- Ran Slither on DosFixed.sol: calls-loop, reentrancy-eth and cache-array-length findings disappeared; only low-level-calls and solc-version remain.
- Next: finalize audit reports and commit the DoS module to GitHub.