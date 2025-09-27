# Deployment Checklist
**September 21, 2025**

## Wallet Connection System

- [ ] Add `wallet-notification-system.js` to all HTML pages
- [ ] Add `connection-required-component.js` to feature-specific pages
- [ ] Update wallet modal template to include better guidance
- [ ] Test wallet connection flow on all main features

## Feature-Specific Fixes

### Universal Domain Marketplace

- [ ] Update `domainRegistryService.js` to connect to backend canister
- [ ] Add proper loading states to domain marketplace pages
- [ ] Add wallet connection check before domain registration
- [ ] Test domain registration and management functionality

### AI Voice Deploy

- [ ] Fix microphone access and permissions handling
- [ ] Ensure proper connection to AI canister
- [ ] Add clear feedback during voice processing
- [ ] Test voice command recognition and deployment

### Launchpad

- [ ] Update `launchpadService.js` to use real canister calls
- [ ] Improve error handling for deployment failures
- [ ] Add transaction status tracking
- [ ] Test token creation and launch functionality

### Gaming Page

- [ ] Deploy latest UI version of gaming interface
- [ ] Ensure proper connection to gaming canister
- [ ] Fix layout and control issues
- [ ] Test game functionality and rewards

## ZenSwap Integration

- [ ] Update supported DEX and blockchain information
- [ ] Prepare for Mega DEX integration
- [ ] Test existing swap functionality

## Backend Connections

- [ ] Verify all canister actor references
- [ ] Test error handling for network issues
- [ ] Validate data consistency

## File Updates

- [ ] Run `scripts/integrate_wallet_notifications.sh`
- [ ] Update the `productionCanisterService.js` file
- [ ] Update the frontend canister declarations
- [ ] Update any mock data flags

## Post-Deployment

- [ ] Run smoke tests on all features
- [ ] Monitor error logs
- [ ] Test on different devices and browsers
