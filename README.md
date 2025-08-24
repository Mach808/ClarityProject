# MyToken - Clarity Smart Contract

A simple fungible token implementation built with Clarity for the Stacks blockchain. This contract provides basic token functionality including minting, transferring, and allowance management.

## Features

- **Fungible Token**: Standard ERC-20-like token implementation
- **Minting**: Contract owner can mint new tokens
- **Transfer**: Direct token transfers between principals
- **Allowances**: Delegated spending with approval mechanism
- **Burning**: Token holders can burn their own tokens
- **Query Functions**: Balance and allowance checking

## Contract Details

- **Token Name**: MyToken
- **Token Symbol**: MTK
- **Decimals**: 8
- **Owner**: Contract deployer (tx-sender)
- **Contract Identifier: STQPVK356Y5N3ZDWVXJKFSZ77ET1TSQ620A4FAA5.token**

### Contract ScreenShot: <img width="1920" height="1200" alt="Screenshot (2)" src="https://github.com/user-attachments/assets/8a966907-eb54-43fe-92d9-a52a5f2a08cf" />


## Contract Functions

### Read Functions

#### `get-name`
Returns the token name.
```clarity
(get-name) -> (ok "MyToken")
```

#### `get-symbol`
Returns the token symbol.
```clarity
(get-symbol) -> (ok "MTK")
```

#### `get-decimals`
Returns the token decimals.
```clarity
(get-decimals) -> (ok u8)
```

#### `get-total-supply`
Returns the total supply of tokens.
```clarity
(get-total-supply) -> (ok uint)
```

#### `get-balance`
Returns the balance of a specific principal.
```clarity
(get-balance owner:principal) -> (ok uint)
```

#### `get-allowance`
Returns the allowance granted by owner to spender.
```clarity
(get-allowance owner:principal spender:principal) -> (ok uint)
```

### Write Functions

#### `transfer`
Transfers tokens from sender to recipient.
```clarity
(transfer amount:uint sender:principal recipient:principal memo:(optional (buff 34))) -> (ok bool)
```

**Requirements:**
- `amount` must be greater than 0
- `sender` must be the transaction sender
- `sender` cannot be the same as `recipient`
- `sender` must have sufficient balance

#### `approve`
Approves a spender to spend tokens on behalf of the transaction sender.
```clarity
(approve spender:principal amount:uint) -> (ok bool)
```

**Requirements:**
- `amount` must be greater than 0

#### `transfer-from`
Transfers tokens using allowance mechanism.
```clarity
(transfer-from amount:uint sender:principal recipient:principal memo:(optional (buff 34))) -> (ok bool)
```

**Requirements:**
- `amount` must be greater than 0
- `sender` cannot be the same as `recipient`
- `sender` must have sufficient balance
- Transaction sender must have sufficient allowance

#### `mint`
Mints new tokens to a recipient (contract owner only).
```clarity
(mint amount:uint recipient:principal) -> (ok bool)
```

**Requirements:**
- Transaction sender must be the contract owner
- `amount` must be greater than 0

#### `burn`
Burns tokens from the transaction sender's balance.
```clarity
(burn amount:uint) -> (ok bool)
```

**Requirements:**
- `amount` must be greater than 0
- Transaction sender must have sufficient balance

## Error Codes

| Code | Error | Description |
|------|-------|-------------|
| 1001 | ERR_INSUFFICIENT_BALANCE | Sender doesn't have enough tokens |
| 1002 | ERR_INSUFFICIENT_ALLOWANCE | Spender doesn't have enough allowance |
| 1003 | ERR_UNAUTHORIZED | Unauthorized operation |
| 1004 | ERR_ZERO_AMOUNT | Amount must be greater than 0 |
| 1005 | ERR_SELF_TRANSFER | Cannot transfer to self |

## Usage Examples

### Deploying the Contract

1. Make sure you have Clarinet installed
2. Navigate to your project directory
3. Deploy the contract:
```bash
clarinet contract deploy token
```

### Minting Tokens

```clarity
;; Mint 1000 tokens to a recipient
(mint u1000 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM.recipient)
```

### Transferring Tokens

```clarity
;; Direct transfer
(transfer u100 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM.sender 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM.recipient none)

;; Transfer with memo
(transfer u100 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM.sender 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM.recipient (some 0x68656c6c6f))
```

### Using Allowances

```clarity
;; Approve spender
(approve 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM.spender u500)

;; Transfer using allowance
(transfer-from u200 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM.owner 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM.recipient none)
```

### Burning Tokens

```clarity
;; Burn 50 tokens
(burn u50)
```

## Testing

Run the test suite using:

```bash
npm test
```

Or run tests with coverage:

```bash
npm run test:report
```

## Development

### Prerequisites

- [Clarinet](https://docs.hiro.so/clarinet/getting-started/installing-clarinet)
- Node.js and npm

### Setup

1. Clone the repository
2. Install dependencies:
```bash
npm install
```

3. Start the local development environment:
```bash
clarinet console
```

### Contract Configuration

The contract is configured in `Clarinet.toml`. To enable the contract, uncomment the following lines:

```toml
[contracts.token]
path = "contracts/token.clar"
epoch = "latest"
```

## Security Considerations

- The contract owner has minting privileges
- All transfers require proper authorization
- Allowances are managed securely with proper checks
- Self-transfers are prevented
- Zero amount transfers are rejected

## License

This project is licensed under the ISC License.

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests for new functionality
5. Submit a pull request

## Support

For questions and support, please refer to the [Clarity documentation](https://docs.stacks.co/write-smart-contracts/overview) or the [Hiro documentation](https://docs.hiro.so/).
