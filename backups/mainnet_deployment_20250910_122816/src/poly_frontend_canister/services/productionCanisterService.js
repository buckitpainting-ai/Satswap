// UBER OF CRYPTO PAYMENTS - PRODUCTION CANISTER INTEGRATION
// Real canister connections for the P2P payment network

import { Actor, HttpAgent } from '@dfinity/agent';
import { Principal } from '@dfinity/principal';

class ProductionCanisterService {
    constructor() {
        this.agent = null;
        this.walletActor = null; // Using existing wallet canister for P2P
        
        // Use EXISTING canister IDs (no new canisters needed!)
        this.canisterIds = {
            wallet: 'bkyz2-fmaaa-aaaah-qaaaq-cai', // Existing poly_wallet_canister
            tokenCanister: process.env.POLY_TOKEN_CANISTER_ID || 'rdmx6-jaaaa-aaaah-qdrha-cai'
        };
    }

    async initialize() {
        try {
            // Initialize HTTP agent for IC communication
            this.agent = new HttpAgent({
                host: window.location.origin.includes('localhost') 
                    ? 'http://localhost:4943' 
                    : 'https://ic0.app'
            });

            // In development, fetch root key
            if (window.location.origin.includes('localhost')) {
                await this.agent.fetchRootKey();
            }

            // Initialize all canister actors
            await this.initializeActors();
            
            console.log('✅ Production canisters initialized');
            return true;
        } catch (error) {
            console.error('❌ Failed to initialize canisters:', error);
            return false;
        }
    }

    async initializeActors() {
        // Wallet canister IDL (includes P2P functions)
        const walletIdl = ({ IDL }) => {
            const PaymentMethod = IDL.Variant({
                'Venmo': IDL.Null,
                'CashApp': IDL.Null,
                'Zelle': IDL.Null,
                'SEPA': IDL.Null,
                'Revolut': IDL.Null,
                'Wise': IDL.Null,
                'Alipay': IDL.Null,
                'WeChatPay': IDL.Null,
                'UPI': IDL.Null,
                'PIX': IDL.Null,
                'MercadoPago': IDL.Null,
                'MPesa': IDL.Null,
                'Flutterwave': IDL.Null,
                'Other': IDL.Text
            });

            const Location = IDL.Record({
                'country': IDL.Text,
                'region': IDL.Text,
                'city': IDL.Text,
                'latitude': IDL.Opt(IDL.Float64),
                'longitude': IDL.Opt(IDL.Float64)
            });

            const RequestStatus = IDL.Variant({
                'Open': IDL.Null,
                'Accepted': IDL.Null,
                'PaymentSent': IDL.Null,
                'Confirmed': IDL.Null,
                'Disputed': IDL.Null,
                'Completed': IDL.Null,
                'Cancelled': IDL.Null,
                'Refunded': IDL.Null
            });

            const PaymentRequest = IDL.Record({
                'id': IDL.Nat,
                'buyer': IDL.Principal,
                'amount': IDL.Nat,
                'fiatAmount': IDL.Nat,
                'currency': IDL.Text,
                'paymentMethods': IDL.Vec(PaymentMethod),
                'location': Location,
                'maxFeePercent': IDL.Nat,
                'timeoutMinutes': IDL.Nat,
                'createdAt': IDL.Int,
                'status': RequestStatus,
                'acceptedBy': IDL.Opt(IDL.Principal),
                'completedAt': IDL.Opt(IDL.Int),
                'metadata': IDL.Vec(IDL.Tuple(IDL.Text, IDL.Text))
            });

            const ApiError = IDL.Variant({
                'NotFound': IDL.Text,
                'Unauthorized': IDL.Null,
                'InsufficientStake': IDL.Null,
                'InvalidAmount': IDL.Null,
                'RequestExpired': IDL.Null,
                'ValidatorUnavailable': IDL.Null,
                'EscrowNotFound': IDL.Null,
                'DisputeNotFound': IDL.Null,
                'InvalidSignature': IDL.Null,
                'InternalError': IDL.Text
            });

            const RequestResult = IDL.Variant({
                'ok': PaymentRequest,
                'err': ApiError
            });

            return IDL.Service({
                // Existing wallet functions
                'getBalance': IDL.Func([IDL.Principal, IDL.Text], [IDL.Nat], ['query']),
                'cashOut': IDL.Func([IDL.Principal, IDL.Nat, IDL.Text, IDL.Text], 
                                   [IDL.Variant({'ok': IDL.Text, 'err': IDL.Text})], []),
                'getPrice': IDL.Func([IDL.Principal], [IDL.Nat], ['query']),
                
                // P2P Payment functions (NEW!)
                'postBuyRequest': IDL.Func([IDL.Nat, IDL.Nat, IDL.Text, IDL.Vec(PaymentMethod), 
                                          Location, IDL.Nat, IDL.Nat, IDL.Vec(IDL.Tuple(IDL.Text, IDL.Text))], 
                                          [RequestResult], []),
                'getOpenRequests': IDL.Func([], [IDL.Vec(PaymentRequest)], ['query']),
                'getRequest': IDL.Func([IDL.Nat], [RequestResult], ['query']),
                'acceptRequest': IDL.Func([IDL.Nat], [RequestResult], []),
                'confirmPaymentReceived': IDL.Func([IDL.Nat], [IDL.Variant({'ok': IDL.Bool, 'err': ApiError})], []),
                'registerValidator': IDL.Func([], [IDL.Variant({'ok': IDL.Bool, 'err': ApiError})], []),
                'isValidatorEligible': IDL.Func([IDL.Principal], [IDL.Bool], ['query']),
                'getP2PStats': IDL.Func([], [IDL.Record({
                    'totalVolume': IDL.Nat,
                    'totalTrades': IDL.Nat,
                    'activeRequests': IDL.Nat,
                    'totalValidators': IDL.Nat
                })], ['query'])
            });
        };

        // Create wallet actor (contains all P2P functionality)
        this.walletActor = Actor.createActor(walletIdl, {
            agent: this.agent,
            canisterId: this.canisterIds.wallet
        });
    }

    // ============================================================================
    // PRODUCTION P2P PAYMENT METHODS (Using Wallet Canister)
    // ============================================================================

    async postBuyRequest(details) {
        try {
            console.log('📤 Posting buy request to wallet canister:', details);
            
            const result = await this.walletActor.postBuyRequest(
                BigInt(details.amount),
                BigInt(details.fiatAmount),
                details.currency,
                details.paymentMethods.map(method => ({ [method]: null })),
                {
                    country: details.location.country,
                    region: details.location.region,
                    city: details.location.city,
                    latitude: details.location.latitude ? [details.location.latitude] : [],
                    longitude: details.location.longitude ? [details.location.longitude] : []
                },
                BigInt(details.maxFeePercent),
                BigInt(details.timeoutMinutes),
                details.metadata || []
            );

            if ('ok' in result) {
                console.log('✅ Buy request posted successfully:', result.ok);
                return this.formatPaymentRequest(result.ok);
            } else {
                console.error('❌ Failed to post buy request:', result.err);
                throw new Error(this.formatError(result.err));
            }
        } catch (error) {
            console.error('❌ Error posting buy request:', error);
            throw error;
        }
    }

    async getOpenRequests() {
        try {
            console.log('📥 Fetching open requests from wallet canister...');
            const requests = await this.walletActor.getOpenRequests();
            console.log('✅ Retrieved open requests:', requests.length);
            return requests.map(req => this.formatPaymentRequest(req));
        } catch (error) {
            console.error('❌ Error fetching open requests:', error);
            throw error;
        }
    }

    async acceptRequest(requestId) {
        try {
            console.log('🤝 Accepting request:', requestId);
            const result = await this.walletActor.acceptRequest(BigInt(requestId));
            
            if ('ok' in result) {
                console.log('✅ Request accepted successfully:', result.ok);
                return this.formatPaymentRequest(result.ok);
            } else {
                console.error('❌ Failed to accept request:', result.err);
                throw new Error(this.formatError(result.err));
            }
        } catch (error) {
            console.error('❌ Error accepting request:', error);
            throw error;
        }
    }

    async confirmPaymentReceived(requestId) {
        try {
            console.log('✅ Confirming payment received for request:', requestId);
            const result = await this.walletActor.confirmPaymentReceived(BigInt(requestId));
            
            if ('ok' in result) {
                console.log('✅ Payment confirmed successfully');
                return result.ok;
            } else {
                console.error('❌ Failed to confirm payment:', result.err);
                throw new Error(this.formatError(result.err));
            }
        } catch (error) {
            console.error('❌ Error confirming payment:', error);
            throw error;
        }
    }

    // ============================================================================
    // VALIDATOR METHODS (Using Wallet Canister)
    // ============================================================================

    async registerValidator() {
        try {
            console.log('💎 Registering as validator...');
            const result = await this.walletActor.registerValidator();
            
            if ('ok' in result) {
                console.log('✅ Successfully registered as validator');
                return result.ok;
            } else {
                console.error('❌ Failed to register as validator:', result.err);
                throw new Error(this.formatError(result.err));
            }
        } catch (error) {
            console.error('❌ Error registering as validator:', error);
            throw error;
        }
    }

    async isValidatorEligible(principal) {
        try {
            const principalObj = typeof principal === 'string' ? Principal.fromText(principal) : principal;
            const isEligible = await this.walletActor.isValidatorEligible(principalObj);
            console.log('🔍 Validator eligibility check:', isEligible);
            return isEligible;
        } catch (error) {
            console.error('❌ Error checking validator eligibility:', error);
            return false;
        }
    }

    async getP2PStats() {
        try {
            const stats = await this.walletActor.getP2PStats();
            console.log('📊 P2P Network Stats:', stats);
            return {
                totalVolume: Number(stats.totalVolume),
                totalTrades: Number(stats.totalTrades),
                activeRequests: Number(stats.activeRequests),
                totalValidators: Number(stats.totalValidators)
            };
        } catch (error) {
            console.error('❌ Error getting P2P stats:', error);
            return { totalVolume: 0, totalTrades: 0, activeRequests: 0, totalValidators: 0 };
        }
    }

    // ============================================================================
    // UTILITY METHODS
    // ============================================================================

    formatPaymentRequest(request) {
        return {
            id: Number(request.id),
            buyer: request.buyer.toString(),
            amount: Number(request.amount),
            fiatAmount: Number(request.fiatAmount),
            currency: request.currency,
            paymentMethods: request.paymentMethods.map(method => Object.keys(method)[0]),
            location: {
                country: request.location.country,
                region: request.location.region,
                city: request.location.city,
                latitude: request.location.latitude.length > 0 ? request.location.latitude[0] : null,
                longitude: request.location.longitude.length > 0 ? request.location.longitude[0] : null
            },
            maxFeePercent: Number(request.maxFeePercent),
            timeoutMinutes: Number(request.timeoutMinutes),
            createdAt: Number(request.createdAt),
            status: Object.keys(request.status)[0],
            acceptedBy: request.acceptedBy.length > 0 ? request.acceptedBy[0].toString() : null,
            completedAt: request.completedAt.length > 0 ? Number(request.completedAt[0]) : null,
            metadata: request.metadata
        };
    }

    formatStakeRecord(stake) {
        return {
            validator: stake.validator.toString(),
            amount: Number(stake.amount) / 1_000_000, // Convert from e6s
            stakedAt: Number(stake.stakedAt),
            lockedUntil: stake.lockedUntil.length > 0 ? Number(stake.lockedUntil[0]) : null,
            totalRewards: Number(stake.totalRewards) / 1_000_000,
            claimedRewards: Number(stake.claimedRewards) / 1_000_000
        };
    }

    formatEscrowContract(escrow) {
        return {
            id: Number(escrow.id),
            requestId: Number(escrow.requestId),
            buyer: escrow.buyer.toString(),
            validator: escrow.validator.toString(),
            amount: Number(escrow.amount),
            fee: Number(escrow.fee),
            state: Object.keys(escrow.state)[0],
            createdAt: Number(escrow.createdAt),
            expiresAt: Number(escrow.expiresAt)
        };
    }

    formatError(error) {
        if (typeof error === 'object') {
            const errorType = Object.keys(error)[0];
            const errorValue = error[errorType];
            
            switch (errorType) {
                case 'NotFound':
                    return `Not found: ${errorValue}`;
                case 'Unauthorized':
                    return 'Unauthorized access';
                case 'InsufficientStake':
                    return 'Insufficient stake amount';
                case 'InvalidAmount':
                    return 'Invalid amount specified';
                case 'RequestExpired':
                    return 'Request has expired';
                case 'ValidatorUnavailable':
                    return 'Validator is not available';
                case 'EscrowNotFound':
                    return 'Escrow contract not found';
                case 'InternalError':
                    return `Internal error: ${errorValue}`;
                default:
                    return `Unknown error: ${errorType}`;
            }
        }
        return error.toString();
    }

    // ============================================================================
    // CONNECTION STATUS
    // ============================================================================

    async healthCheck() {
        try {
            // Try to call a simple query method to test connection
            await this.walletActor.getOpenRequests();
            console.log('✅ Wallet canister connection healthy');
            return true;
        } catch (error) {
            console.error('❌ Wallet canister connection failed:', error);
            return false;
        }
    }

    getConnectionStatus() {
        return {
            agent: !!this.agent,
            walletCanister: !!this.walletActor,
            canisterIds: this.canisterIds
        };
    }
}

// Export for use in P2P integration
export { ProductionCanisterService };
