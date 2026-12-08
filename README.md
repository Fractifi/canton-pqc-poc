# Proof of concept: a Canton network that signs only with post-quantum keys

> **This is a proof of concept.** It ran on a private test network with Canton 3.8.0's experimental ML-DSA-65 setting, with test keys only and no real funds. It did not run on Canton Network MainNet or the Global Synchronizer.

Canton already ships post-quantum signatures. The stock open-source Canton 3.8.0 release supports ML-DSA-65, the NIST-standardized post-quantum signature scheme (FIPS 204), as an experimental crypto setting that needs no alpha or dev protocol switch. With it enabled, we ran a private Canton network whose only allowed signing scheme was ML-DSA-65, and committed a Daml transaction on it. No code changes were needed.

## What we ran (8 December 2026, UTC)

- **Release:** Canton 3.8.0, open-source archive SHA-256 `31905988ae3d3470ee0412ee912a03a78c72236737f925d08c401cc342e040c7`, protocol version 38 (accepted as stable by the released binary), JCE crypto provider with `enable-experimental = true`.
- **Signing profile:** both required signing lists (key specs and algorithms) set to ML-DSA-65 only.

| Step | Evidence |
| --- | --- |
| 1. Participant, sequencer and mediator use only ML-DSA-65 keys | All nine node keys are ML-DSA-65 (1,974-byte SPKI). Each node's self-signed namespace root certificate is at serial 1 and carries a 3,309-byte ML-DSA-65 signature. The hashes are `122098e24072bb8e407b37eca6d493378c20d94f27cb7634379f380da10bed29292a`, `12208684a1809171b36df8c387f33f221480a522b9bcaedf6df18eb2d4ca4dbac93b` and `12205f1a6c77f73479d2a008972300353f099224c0876c4126991a0e0562165306ba` (11:24:09Z). |
| 2. A party under the participant's ML-DSA-65 namespace | Party `pq-demo`, PartyToParticipant serial 1, hash `12207128ac4b96da541b4ff6e55d37e0dfc5918537d5dd46659ddd2e95a90ecc64ba`, effective 11:24:10.153Z. |
| 3. A Daml transaction confirmed with ML-DSA-65 | One `Canton.Internal.Ping:Ping` create committed as update `12208c6122370a44f68f839b2518c722237f218f9a7a1c9f3ec9f3a893630a48edd2` at 11:24:12.741Z. The participant's confirmation and the mediator's verdict each carried a 3,309-byte ML-DSA-65 signature. |

Each run generates fresh keys, so your fingerprints and hashes will differ.

**Sizes.** An ML-DSA-65 public key is 1,952 bytes raw (1,974 as SPKI) and a signature is 3,309 bytes, against 32 bytes and 64 bytes for Ed25519. The network handled them without issue.

**Measured here:** node keys, namespace root certificates, the transaction confirmation and the mediator verdict. **Not measured:** encryption and TLS, which this profile does not make post-quantum.

## Road to MainNet

Canton's cryptographic agility makes the path concrete:
1. Enable ML-DSA-65 on the Global Synchronizer.
2. Accept ML-DSA-65 for externally signed (wallet) transactions. Canton 3.8.0's interactive submission and external-party allocation don't accept the ML-DSA-65 algorithm yet.
3. Offer a migration path for existing parties. A party's identity is bound to its original root key, so assets move to a new post-quantum party.
4. Add post-quantum encryption (for example ML-KEM) for transaction views and transport.

## Reproduce it

You need Linux with Java 21, Bash, GNU coreutils (`sha256sum`, `timeout`), `sed`, `grep` and `tar`.

1. Download `canton-open-source-3.8.0.tar.gz` from the [Canton 3.8.0 release](https://github.com/digital-asset/canton/releases/tag/v3.8.0).
2. Put `canton.conf`, `proof.canton` and `run.sh` from this repository in one directory.
3. Run `bash run.sh canton-open-source-3.8.0.tar.gz`. If the five default ports from 43810 are taken, pass a different first port as a second argument.

The script checks the archive's SHA-256, then starts an in-memory network bound to loopback only. It prints `POC` lines with every fingerprint, hash, serial, size and timestamp, and deletes its temporary files when it exits.

## About

[Greywick Digital](https://greywick.digital) builds tokenization engines on Canton. Its free tool at [pubkeycheck.greywick.digital](https://pubkeycheck.greywick.digital) shows whether a wallet address has exposed its public key. To talk to us, [book a call](https://cal.com/greywick.digital/30min).

Licensed under the [Apache License 2.0](LICENSE).
