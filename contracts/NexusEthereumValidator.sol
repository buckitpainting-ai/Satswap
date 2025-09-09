// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import "@openzeppelin/contracts/security/ReentrancyGuard.sol";
import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/security/Pausable.sol";
import "@openzeppelin/contracts/utils/math/SafeMath.sol";

/**
 * @title NexusEthereumValidator
 * @dev Revolutionary Ethereum validation contract for NEXUS AI-optimized ecosystem
 * @notice Validates cross-chain transactions and AI prediction accuracy for NEXUS tokens
 */
contract NexusEthereumValidator is ReentrancyGuard, Ownable, Pausable {
    using SafeMath for uint256;

    // ============== CONSTANTS & STATE VARIABLES ==============
    
    uint256 public constant AI_CONFIDENCE_THRESHOLD = 950; // 95.0%
    uint256 public constant MAX_PREDICTION_AGE = 300; // 5 minutes
    uint256 public constant VALIDATOR_STAKE_REQUIRED = 1000 * 10**18; // 1000 tokens
    
    address public nexusTokenAddress;
    address public aiOracleAddress;
    uint256 public totalValidatedTransactions;
    uint256 public totalAIPredictions;
    uint256 public successfulPredictions;
    
    // ============== STRUCTS ==============
    
    struct ValidationRequest {
        bytes32 requestId;
        address requester;
        uint256 amount;
        bytes32 targetChain;
        bytes32 targetAddress;
        uint256 timestamp;
        bool validated;
        uint256 aiConfidence;
    }
    
    struct AIPrediction {
        bytes32 predictionId;
        address predictor;
        string marketPair;
        bool bullish;
        uint256 targetPrice;
        uint256 timeframe;
        uint256 confidence;
        uint256 timestamp;
        bool resolved;
        bool accurate;
    }
    
    struct ValidatorNode {
        address nodeAddress;
        uint256 stakeAmount;
        uint256 successCount;
        uint256 failureCount;
        bool active;
        uint256 lastActivity;
    }
    
    // ============== MAPPINGS ==============
    
    mapping(bytes32 => ValidationRequest) public validationRequests;
    mapping(bytes32 => AIPrediction) public aiPredictions;
    mapping(address => ValidatorNode) public validators;
    mapping(address => bool) public authorizedPredicators;
    mapping(bytes32 => bool) public processedTransactions;
    
    // ============== EVENTS ==============
    
    event ValidationRequested(
        bytes32 indexed requestId,
        address indexed requester,
        uint256 amount,
        bytes32 targetChain
    );
    
    event ValidationCompleted(
        bytes32 indexed requestId,
        bool success,
        uint256 aiConfidence
    );
    
    event AIPredictionSubmitted(
        bytes32 indexed predictionId,
        address indexed predictor,
        string marketPair,
        uint256 confidence
    );
    
    event PredictionResolved(
        bytes32 indexed predictionId,
        bool accurate,
        uint256 actualPrice
    );
    
    event ValidatorRegistered(address indexed validator, uint256 stakeAmount);
    event ValidatorSlashed(address indexed validator, uint256 amount);
    
    // ============== MODIFIERS ==============
    
    modifier onlyAuthorizedPredictor() {
        require(authorizedPredicators[msg.sender], "Not authorized predictor");
        _;
    }
    
    modifier onlyActiveValidator() {
        require(validators[msg.sender].active, "Validator not active");
        require(validators[msg.sender].stakeAmount >= VALIDATOR_STAKE_REQUIRED, "Insufficient stake");
        _;
    }
    
    modifier validRequest(bytes32 _requestId) {
        require(validationRequests[_requestId].timestamp > 0, "Invalid request");
        require(!validationRequests[_requestId].validated, "Already validated");
        _;
    }
    
    // ============== CONSTRUCTOR ==============
    
    constructor(
        address _nexusTokenAddress,
        address _aiOracleAddress
    ) {
        nexusTokenAddress = _nexusTokenAddress;
        aiOracleAddress = _aiOracleAddress;
        
        // Initialize contract owner as first authorized predictor
        authorizedPredicators[msg.sender] = true;
    }
    
    // ============== VALIDATION FUNCTIONS ==============
    
    /**
     * @dev Submit a cross-chain validation request
     * @param _targetChain Target blockchain identifier
     * @param _targetAddress Target address on destination chain
     * @param _amount Amount to validate
     */
    function requestValidation(
        bytes32 _targetChain,
        bytes32 _targetAddress,
        uint256 _amount
    ) external nonReentrant whenNotPaused returns (bytes32) {
        require(_amount > 0, "Amount must be greater than 0");
        
        bytes32 requestId = keccak256(abi.encodePacked(
            msg.sender,
            _targetChain,
            _targetAddress,
            _amount,
            block.timestamp,
            block.number
        ));
        
        require(validationRequests[requestId].timestamp == 0, "Duplicate request");
        
        validationRequests[requestId] = ValidationRequest({
            requestId: requestId,
            requester: msg.sender,
            amount: _amount,
            targetChain: _targetChain,
            targetAddress: _targetAddress,
            timestamp: block.timestamp,
            validated: false,
            aiConfidence: 0
        });
        
        emit ValidationRequested(requestId, msg.sender, _amount, _targetChain);
        return requestId;
    }
    
    /**
     * @dev Validate a cross-chain request with AI confidence scoring
     * @param _requestId The validation request ID
     * @param _aiConfidence AI confidence score (0-1000, representing 0-100%)
     */
    function validateRequest(
        bytes32 _requestId,
        uint256 _aiConfidence
    ) external onlyActiveValidator validRequest(_requestId) nonReentrant {
        require(_aiConfidence <= 1000, "Invalid confidence score");
        
        ValidationRequest storage request = validationRequests[_requestId];
        require(block.timestamp.sub(request.timestamp) <= MAX_PREDICTION_AGE, "Request expired");
        
        // AI confidence must meet minimum threshold for validation
        bool validationSuccess = _aiConfidence >= AI_CONFIDENCE_THRESHOLD;
        
        request.validated = true;
        request.aiConfidence = _aiConfidence;
        
        // Update validator statistics
        ValidatorNode storage validator = validators[msg.sender];
        validator.lastActivity = block.timestamp;
        
        if (validationSuccess) {
            validator.successCount = validator.successCount.add(1);
            totalValidatedTransactions = totalValidatedTransactions.add(1);
        } else {
            validator.failureCount = validator.failureCount.add(1);
        }
        
        emit ValidationCompleted(_requestId, validationSuccess, _aiConfidence);
    }
    
    // ============== AI PREDICTION FUNCTIONS ==============
    
    /**
     * @dev Submit an AI market prediction
     * @param _marketPair Trading pair (e.g., "BTC/USD")
     * @param _bullish True for bullish, false for bearish prediction
     * @param _targetPrice Predicted price target
     * @param _timeframe Prediction timeframe in seconds
     * @param _confidence AI confidence score (0-1000)
     */
    function submitAIPrediction(
        string memory _marketPair,
        bool _bullish,
        uint256 _targetPrice,
        uint256 _timeframe,
        uint256 _confidence
    ) external onlyAuthorizedPredictor nonReentrant returns (bytes32) {
        require(_confidence >= AI_CONFIDENCE_THRESHOLD, "Confidence too low");
        require(_timeframe > 0 && _timeframe <= 86400, "Invalid timeframe"); // Max 24 hours
        
        bytes32 predictionId = keccak256(abi.encodePacked(
            msg.sender,
            _marketPair,
            _bullish,
            _targetPrice,
            _timeframe,
            block.timestamp
        ));
        
        aiPredictions[predictionId] = AIPrediction({
            predictionId: predictionId,
            predictor: msg.sender,
            marketPair: _marketPair,
            bullish: _bullish,
            targetPrice: _targetPrice,
            timeframe: _timeframe,
            confidence: _confidence,
            timestamp: block.timestamp,
            resolved: false,
            accurate: false
        });
        
        totalAIPredictions = totalAIPredictions.add(1);
        
        emit AIPredictionSubmitted(predictionId, msg.sender, _marketPair, _confidence);
        return predictionId;
    }
    
    /**
     * @dev Resolve an AI prediction with actual market outcome
     * @param _predictionId The prediction ID to resolve
     * @param _actualPrice The actual market price at resolution time
     */
    function resolvePrediction(
        bytes32 _predictionId,
        uint256 _actualPrice
    ) external onlyAuthorizedPredictor nonReentrant {
        AIPrediction storage prediction = aiPredictions[_predictionId];
        require(prediction.timestamp > 0, "Prediction does not exist");
        require(!prediction.resolved, "Already resolved");
        require(
            block.timestamp >= prediction.timestamp.add(prediction.timeframe),
            "Timeframe not yet elapsed"
        );
        
        // Determine accuracy based on prediction direction and price movement
        bool accurate;
        if (prediction.bullish) {
            accurate = _actualPrice >= prediction.targetPrice;
        } else {
            accurate = _actualPrice <= prediction.targetPrice;
        }
        
        prediction.resolved = true;
        prediction.accurate = accurate;
        
        if (accurate) {
            successfulPredictions = successfulPredictions.add(1);
        }
        
        emit PredictionResolved(_predictionId, accurate, _actualPrice);
    }
    
    // ============== VALIDATOR MANAGEMENT ==============
    
    /**
     * @dev Register as a validator node
     * @param _stakeAmount Amount of NEXUS tokens to stake
     */
    function registerValidator(uint256 _stakeAmount) external nonReentrant {
        require(_stakeAmount >= VALIDATOR_STAKE_REQUIRED, "Insufficient stake amount");
        require(!validators[msg.sender].active, "Already registered");
        
        // Transfer stake tokens to contract
        IERC20(nexusTokenAddress).transferFrom(msg.sender, address(this), _stakeAmount);
        
        validators[msg.sender] = ValidatorNode({
            nodeAddress: msg.sender,
            stakeAmount: _stakeAmount,
            successCount: 0,
            failureCount: 0,
            active: true,
            lastActivity: block.timestamp
        });
        
        emit ValidatorRegistered(msg.sender, _stakeAmount);
    }
    
    /**
     * @dev Slash a validator for malicious behavior
     * @param _validator Address of validator to slash
     * @param _slashAmount Amount to slash from their stake
     */
    function slashValidator(
        address _validator,
        uint256 _slashAmount
    ) external onlyOwner {
        ValidatorNode storage validator = validators[_validator];
        require(validator.active, "Validator not active");
        require(_slashAmount <= validator.stakeAmount, "Slash exceeds stake");
        
        validator.stakeAmount = validator.stakeAmount.sub(_slashAmount);
        
        if (validator.stakeAmount < VALIDATOR_STAKE_REQUIRED) {
            validator.active = false;
        }
        
        // Transfer slashed tokens to owner (treasury)
        IERC20(nexusTokenAddress).transfer(owner(), _slashAmount);
        
        emit ValidatorSlashed(_validator, _slashAmount);
    }
    
    // ============== VIEW FUNCTIONS ==============
    
    /**
     * @dev Get current AI prediction accuracy rate
     * @return Accuracy percentage (0-1000 representing 0-100%)
     */
    function getAIAccuracyRate() external view returns (uint256) {
        if (totalAIPredictions == 0) return 0;
        return successfulPredictions.mul(1000).div(totalAIPredictions);
    }
    
    /**
     * @dev Get validator performance statistics
     * @param _validator Address of validator to query
     * @return successRate Success rate percentage (0-1000)
     * @return totalValidations Total validations performed
     * @return stakeAmount Current stake amount
     */
    function getValidatorStats(address _validator) external view returns (
        uint256 successRate,
        uint256 totalValidations,
        uint256 stakeAmount
    ) {
        ValidatorNode memory validator = validators[_validator];
        uint256 total = validator.successCount.add(validator.failureCount);
        
        successRate = total > 0 ? validator.successCount.mul(1000).div(total) : 0;
        totalValidations = total;
        stakeAmount = validator.stakeAmount;
    }
    
    /**
     * @dev Check if a transaction has been processed
     * @param _txHash Transaction hash to check
     * @return bool Whether transaction has been processed
     */
    function isTransactionProcessed(bytes32 _txHash) external view returns (bool) {
        return processedTransactions[_txHash];
    }
    
    // ============== ADMIN FUNCTIONS ==============
    
    /**
     * @dev Add authorized AI predictor
     * @param _predictor Address to authorize
     */
    function addAuthorizedPredictor(address _predictor) external onlyOwner {
        authorizedPredicators[_predictor] = true;
    }
    
    /**
     * @dev Remove authorized AI predictor
     * @param _predictor Address to remove authorization
     */
    function removeAuthorizedPredictor(address _predictor) external onlyOwner {
        authorizedPredicators[_predictor] = false;
    }
    
    /**
     * @dev Update AI oracle address
     * @param _newOracle New oracle address
     */
    function updateAIOracle(address _newOracle) external onlyOwner {
        aiOracleAddress = _newOracle;
    }
    
    /**
     * @dev Pause contract functionality
     */
    function pause() external onlyOwner {
        _pause();
    }
    
    /**
     * @dev Unpause contract functionality
     */
    function unpause() external onlyOwner {
        _unpause();
    }
    
    /**
     * @dev Emergency withdrawal function
     * @param _token Token address to withdraw
     * @param _amount Amount to withdraw
     */
    function emergencyWithdraw(
        address _token,
        uint256 _amount
    ) external onlyOwner {
        IERC20(_token).transfer(owner(), _amount);
    }
    
    // ============== CROSS-CHAIN INTEGRATION ==============
    
    /**
     * @dev Mark transaction as processed to prevent replay attacks
     * @param _txHash Transaction hash to mark
     */
    function markTransactionProcessed(bytes32 _txHash) external onlyActiveValidator {
        processedTransactions[_txHash] = true;
    }
    
    /**
     * @dev Batch validate multiple requests for efficiency
     * @param _requestIds Array of request IDs to validate
     * @param _confidenceScores Array of AI confidence scores
     */
    function batchValidate(
        bytes32[] memory _requestIds,
        uint256[] memory _confidenceScores
    ) external onlyActiveValidator nonReentrant {
        require(_requestIds.length == _confidenceScores.length, "Array length mismatch");
        require(_requestIds.length <= 50, "Batch too large"); // Prevent gas limit issues
        
        for (uint256 i = 0; i < _requestIds.length; i++) {
            if (!validationRequests[_requestIds[i]].validated) {
                validateRequest(_requestIds[i], _confidenceScores[i]);
            }
        }
    }
}
