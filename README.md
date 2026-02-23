
# Platform Licensing System

**A production-ready smart contract to manage software and platform licenses on the Stacks blockchain.**

This contract allows developers or platform providers to sell, manage, and enforce software licenses with tiered pricing, renewal, revocation, and ownership transfer functionality.

---

## Features

* **Tiered Licensing:** Supports Starter, Professional, and Enterprise tiers with configurable pricing and duration.
* **License Purchase:** Users can purchase a license for any tier.
* **License Renewal:** Extend existing licenses for the same tier.
* **License Validation:** Check whether a license is still valid.
* **License Revocation:** Contract owner can revoke licenses if needed.
* **Ownership Management:** Transfer contract ownership securely.
* **License Information:** Retrieve license details for auditing and tracking.

---

## License Tiers and Pricing

| Tier         | ID | Price (STX) | Duration (Blocks) |
| ------------ | -- | ----------- | ----------------- |
| Starter      | 1  | 50,000,000  | 26,280            |
| Professional | 2  | 200,000,000 | 52,560            |
| Enterprise   | 3  | 500,000,000 | 105,120           |

> Duration is expressed in Stacks block height (approximate 1-year increments depending on tier).

---

## Error Codes

| Code                  | Description                      |
| --------------------- | -------------------------------- |
| `ERR-UNAUTHORIZED`    | Action attempted by non-owner    |
| `ERR-INVALID-LICENSE` | License tier or duration invalid |
| `ERR-EXPIRED-LICENSE` | License has expired              |
| `ERR-TRANSFER-FAILED` | License transfer failed          |
| `ERR-NO-LICENSE`      | License not found                |

---

## Contract Variables

* `contract-owner` – Stores the current owner of the contract.
* `license-counter` – Tracks the next license ID.
* `licenses` – Map of license IDs to license details.
* `user-licenses` – Map of user addresses to a list of license IDs they own.

---

## Functions

### Public Functions

#### `purchase-license(tier uint) → uint`

Buy a new license of a specific tier. Returns the license ID.

**Parameters:**

* `tier` – License tier (1: Starter, 2: Professional, 3: Enterprise)

---

#### `renew-license(license-id uint) → bool`

Renew an existing license. Only the license owner can renew.

**Parameters:**

* `license-id` – ID of the license to renew

---

#### `revoke-license(license-id uint) → bool`

Revoke a license. Only the contract owner can perform this action.

**Parameters:**

* `license-id` – ID of the license to revoke

---

#### `transfer-ownership(new-owner principal) → bool`

Transfer contract ownership to another principal. Only the current owner can perform this action.

**Parameters:**

* `new-owner` – Address of the new contract owner

---

### Read-Only Functions

#### `is-license-valid(license-id uint) → bool`

Check whether a license is still valid.

**Parameters:**

* `license-id` – License ID to validate

---

#### `get-license(license-id uint) → {owner, tier, expiration, created-at, price-paid}`

Retrieve full license details.

**Parameters:**

* `license-id` – License ID to query

---

#### `get-owner() → principal`

Get the current contract owner.

---

## License Data Structure

```lisp
{
  owner: principal,
  tier: uint,
  expiration: uint,
  created-at: uint,
  price-paid: uint
}
```

---

## Deployment Notes

* Ensure the contract owner has sufficient STX to handle license payments.
* Block heights are used to determine license expiration.
* Prices are denominated in micro-STX (1 STX = 1,000,000 micro-STX).

---

## Security Considerations

* Only the contract owner can revoke licenses or transfer ownership.
* Users must ensure they send sufficient STX for purchases or renewals.
* License validity checks rely on Stacks blockchain block height.

---

This contract provides a complete solution for SaaS providers, enterprise software vendors, or any platform requiring secure license management on-chain.

