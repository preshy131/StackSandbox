# StackSandbox

> A browser-based Clarity playground and experiment registry built on the Stacks blockchain.

StackSandbox lets developers write, test, and share Clarity smart contract snippets — entirely on-chain. Think of it as CodePen for Stacks: fork experiments, star your favorites, and explore what others are building on Bitcoin.

---

## Features

- **On-chain sandbox registry** — Create and publish Clarity experiments stored directly on Stacks testnet
- **Public & private sandboxes** — Keep drafts private or open them for the community to explore
- **Star system** — Highlight the most useful or creative snippets in the ecosystem
- **Tag-based organization** — Label your sandboxes (`defi`, `nft`, `dao`, `token`, etc.) for easy discovery
- **Per-user sandbox index** — Fetch all sandboxes by a specific principal

---

## Smart Contract

The core logic lives in `contracts/stack-sandbox.clar`, written in [Clarity](https://docs.stacks.co/clarity).

### Key Functions

| Function | Type | Description |
|---|---|---|
| `create-sandbox` | Public | Register a new sandbox with title, description, tags, visibility |
| `update-sandbox` | Public | Edit your own sandbox's metadata |
| `delete-sandbox` | Public | Remove a sandbox (owner or contract owner only) |
| `star-sandbox` | Public | Star a public sandbox |
| `unstar-sandbox` | Public | Remove your star from a sandbox |
| `get-sandbox` | Read-only | Fetch a sandbox by ID (respects visibility) |
| `get-user-sandbox-at` | Read-only | Get a sandbox ID by user + index |
| `get-sandbox-count-for` | Read-only | Count total sandboxes for a principal |
| `get-total-sandboxes` | Read-only | Count all sandboxes ever created |
| `has-starred` | Read-only | Check if a user starred a specific sandbox |

### Error Codes

| Code | Constant | Meaning |
|---|---|---|
| `u100` | `ERR-NOT-AUTHORIZED` | Caller is not the owner |
| `u101` | `ERR-SANDBOX-NOT-FOUND` | Sandbox ID does not exist |
| `u102` | `ERR-SANDBOX-EXISTS` | Duplicate creation attempt |
| `u103` | `ERR-INVALID-INPUT` | Empty title or bad input |
| `u104` | `ERR-MAX-SANDBOXES-REACHED` | User hit the 10 sandbox limit |
| `u105` | `ERR-ALREADY-STARRED` | User already starred this sandbox |
| `u106` | `ERR-NOT-STARRED` | Can't unstar what wasn't starred |

---

## Getting Started

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) — Stacks smart contract development tool
- Node.js 18+
- A [Hiro Wallet](https://wallet.hiro.so/) for testnet interaction

### Installation
```bash
# Clone the repo
git clone https://github.com/preshy131/StackSandbox.git
cd stacksandbox

# Install Clarinet (macOS/Linux)
brew install clarinet

# Check your setup
clarinet check
```

### Example Console Usage
```clarity
;; Create a sandbox
(contract-call? .stack-sandbox create-sandbox
  u"My First Sandbox"
  u"Testing STX token transfer patterns"
  (list "token" "transfer")
  true
)

;; Fetch it back
(contract-call? .stack-sandbox get-sandbox u1)

;; Star it from another account
(contract-call? .stack-sandbox star-sandbox u1)
```

---

## Project Structure
```
stacksandbox/
├── contracts/
│   └── stack-sandbox.clar      # Core contract
├── tests/
│   └── stack-sandbox_test.ts   # Clarinet test suite
├── Clarinet.toml               # Project config
└── README.md
```

---

## Roadmap

- [ ] Frontend playground UI (Monaco editor + Stacks.js)
- [ ] Fork a sandbox feature
- [ ] On-chain comments / feedback thread per sandbox
- [ ] Tag-based browsing API
- [ ] Mainnet deployment with sBTC tipping for top sandboxes
- [ ] Embeddable sandbox widget for blogs and docs