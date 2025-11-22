## Overview
This PR introduces a decentralized oracle service that enables permissionless access and programmable workflows for bringing off-chain data onto the Stacks blockchain.

## Changes Made

### oracle-router Contract
A comprehensive routing and orchestration contract with 257 lines of Clarity code implementing:

**Provider Management**
- Provider registration system with reputation scoring
- Active/inactive status tracking
- Total fulfillment statistics per provider
- Provider earnings tracking and withdrawal functionality

**Request Lifecycle**
- Create data requests with customizable fees (minimum 1 STX)
- Request status tracking (pending, fulfilled, cancelled)
- Request expiry mechanism (~24 hours)
- Request cancellation with automatic refunds

**Response Handling**
- Data fulfillment by registered providers
- Response validation with timestamp tracking
- Automatic fee distribution with platform commission
- Provider payment upon successful fulfillment

**Platform Features**
- Configurable platform fee (default 5%, max 20%)
- Comprehensive stats and analytics
- Multiple read-only functions for data queries
- Error handling for all edge cases

## Key Features
- **Permissionless**: No authorization required for data requests
- **Decentralized**: Multiple providers can participate
- **Fee Management**: Built-in payment and earnings system
- **Reputation System**: Providers earn scores based on fulfillments
- **Time-based Expiry**: Prevents stale requests

## Technical Details
- No cross-contract calls or traits used
- Proper error constants for all failure modes
- Uses `stacks-block-height` for timestamp tracking
- STX transfers handled via `as-contract` for proper authorization
- Comprehensive data maps for providers, requests, and responses

## Testing
Contract passes `clarinet check` with only informational warnings about unchecked data (expected for user inputs).

## Impact
Enables dApps to integrate real-world data through a trustless oracle infrastructure, supporting use cases like price feeds, event results, weather data, and more.
