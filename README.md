# Bkinsey PreDeposit Vault

A secure vault contract for depositing USDC.e and HONEY tokens on Berachain Bepolia testnet, with automatic BKRECEIPT token minting.

## 🚀 Deployment

**Contract Address:** `0x1dE744f949878ce4eef0A6e793e86FdEfd9b2083`  
**Network:** Berachain Bepolia Testnet  
**Chain ID:** 80084

**Block Explorer:** https://bartio.beratrail.io/address/0x1dE744f949878ce4eef0A6e793e86FdEfd9b2083

## 📋 Contract Details

### Supported Tokens
- **USDC.e:** `0x64a3f6D2BB0CEFB958b5b2F98E85C4925eD7C82A`
- **HONEY:** `0xD0dA4769e8E2D431bF1c6aC91c6e6E9061f8d2b0`

### Receipt Token
- **BKRECEIPT:** `0x96cEb314DeEFECb0F60c26963Cd84E245DAC159a`

### Features
- ✅ Deposit USDC.e or HONEY
- ✅ Instant 1:1 BKRECEIPT token minting
- ✅ 180-day lock period (resets on new deposits)
- ✅ Owner-controlled withdrawal of pooled funds
- ✅ Built with OpenZeppelin's Ownable

## 🔧 Functions

### User Functions

**`deposit(address token, uint256 amount)`**
- Deposits USDC.e or HONEY
- Mints BKRECEIPT tokens 1:1
- Resets lock timer to 180 days

**`getUserInfo(address user)`** (View)
- Returns user's deposit amount and unlock time

### Admin Functions

**`adminWithdraw(address token, uint256 amount)`**
- Owner only
- Withdraw pooled USDC.e or HONEY

## 🛠 Development

```bash
# Install dependencies
npm install

# Compile contracts
npx hardhat compile

# Deploy with thirdweb
npx thirdweb deploy
```

## 📜 License

MIT

## 🔒 Security

This contract uses OpenZeppelin's audited contracts for enhanced security.

---

**Built for Berachain** 🐻⛓️
