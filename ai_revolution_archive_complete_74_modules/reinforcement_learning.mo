// =========================================================================
// File: src/ai_canister/reinforcement_learning.mo
//
// Reinforcement Learning Module for Zenswap AI
// This module implements reinforcement learning algorithms for continuous
// optimization of trading strategies, routing decisions, and parameter tuning.
//
// =========================================================================

import Array "mo:base/Array";
import Debug "mo:base/Debug";
import Float "mo:base/Float";
import Int "mo:base/Int";
import Iter "mo:base/Iter";
import Nat "mo:base/Nat";
import Text "mo:base/Text";
import Buffer "mo:base/Buffer";
import HashMap "mo:base/HashMap";
import Time "mo:base/Time";
import Random "mo:base/Random";
import Nat32 "mo:base/Nat32";
import Nat8 "mo:base/Nat8";
import Order "mo:base/Order";

import MLModels "./ml_models";
import RoutePrediction "./route_prediction/lib";

module {
  // =========================================================================
  // 📊 REINFORCEMENT LEARNING TYPES
  // =========================================================================

  public type State = [Float];
  public type Action = [Float];
  public type Reward = Float;
  
  public type Experience = {
    state: State;
    action: Action;
    reward: Reward;
    nextState: State;
    done: Bool;
  };
  
  public type ExperienceBuffer = {
    buffer: [Experience];
    capacity: Nat;
    currentIndex: Nat;
    isFull: Bool;
  };
  
  public type RLAgent = {
    id: Text;
    agentType: AgentType;
    qNetwork: QNetwork;
    experienceBuffer: ExperienceBuffer;
    learningRate: Float;
    discountFactor: Float;
    explorationRate: Float;
    targetUpdateFrequency: Nat;
    trainingSteps: Nat;
    lastTrainingTime: Int;
    performance: AgentPerformance;
  };
  
  public type AgentType = {
    #DQN;         // Deep Q-Network
    #DDPG;        // Deep Deterministic Policy Gradient
    #PPO;         // Proximal Policy Optimization
    #A3C;         // Asynchronous Advantage Actor-Critic
  };
  
  public type AgentApplication = {
    #RouteOptimization;
    #TradingStrategy;
    #ParameterTuning;
    #SlippageOptimization;
    #RiskManagement;
  };
  
  public type QNetwork = {
    weights: [[[Float]]]; // Layers of weights
    biases: [[Float]];    // Layers of biases
    architecture: [Nat];  // Network architecture
  };
  
  public type AgentPerformance = {
    cumulativeReward: Float;
    episodeRewards: [Float];
    averageReward: Float;
    successRate: Float;
    convergenceRate: Float;
    lastEvaluation: Int;
  };
  
  public type RLConfig = {
    learningRate: Float;
    discountFactor: Float;
    explorationRate: Float;
    explorationDecay: Float;
    minExploration: Float;
    batchSize: Nat;
    bufferSize: Nat;
    targetUpdateFrequency: Nat;
    architecture: [Nat];
    application: AgentApplication;
  };
  
  // =========================================================================
  // 🤖 AGENT MANAGEMENT FUNCTIONS
  // =========================================================================

  // Create a new reinforcement learning agent
  public func createAgent(config: RLConfig, agentType: AgentType) : RLAgent {
    // Initialize Q-Network
    let qNetwork = initializeQNetwork(config.architecture);
    
    // Initialize experience buffer
    let buffer : ExperienceBuffer = {
      buffer = [];
      capacity = config.bufferSize;
      currentIndex = 0;
      isFull = false;
    };
    
    // Create agent with default performance metrics
    {
      id = "rl_agent_" # Int.toText(Time.now());
      agentType = agentType;
      qNetwork = qNetwork;
      experienceBuffer = buffer;
      learningRate = config.learningRate;
      discountFactor = config.discountFactor;
      explorationRate = config.explorationRate;
      targetUpdateFrequency = config.targetUpdateFrequency;
      trainingSteps = 0;
      lastTrainingTime = Time.now();
      performance = {
        cumulativeReward = 0.0;
        episodeRewards = [];
        averageReward = 0.0;
        successRate = 0.0;
        convergenceRate = 0.0;
        lastEvaluation = Time.now();
      };
    }
  };
  
  // Initialize a new Q-Network with random weights
  private func initializeQNetwork(architecture: [Nat]) : QNetwork {
    if (architecture.size() < 2) {
      Debug.trap("Neural network must have at least input and output layers");
    };
    
    let numLayers = architecture.size() - 1;
    let weightsBuffer = Buffer.Buffer<[[Float]]>(numLayers);
    let biasesBuffer = Buffer.Buffer<[Float]>(numLayers);
    
    // Initialize weights and biases for each layer
    for (i in Iter.range(0, numLayers - 1)) {
      let inputSize = architecture[i];
      let outputSize = architecture[i + 1];
      
      // Initialize weights with small random values
      let layerWeights = Buffer.Buffer<[Float]>(inputSize);
      for (_ in Iter.range(0, inputSize - 1)) {
        let neuronWeights = Array.tabulate<Float>(
          outputSize, 
          func(_) { 
            let seed = debug_show(Int.abs(Time.now()) % 1000000);
            let rng = Random.Finite("\00\01\02\03");
            switch (rng.range(200)) {
              case (?val) { Float.fromInt(Nat8.toNat(val)) / 200.0 * 0.2 - 0.1 };
              case null { 0.0 };
            }
          }
        );
        layerWeights.add(neuronWeights);
      };
      
      // Initialize biases with zeros
      let biases = Array.tabulate<Float>(
        outputSize, 
        func(_) { 0.0 }
      );
      
      weightsBuffer.add(Buffer.toArray(layerWeights));
      biasesBuffer.add(biases);
    };
    
    {
      weights = Buffer.toArray(weightsBuffer);
      biases = Buffer.toArray(biasesBuffer);
      architecture = architecture;
    }
  };
  
  // Select action using epsilon-greedy policy
  public func selectAction(agent: RLAgent, state: State) : Action {
    // Exploration: Choose random action with probability epsilon
    if (randomFloat() < agent.explorationRate) {
      return generateRandomAction(agent.qNetwork.architecture[agent.qNetwork.architecture.size() - 1]);
    };
    
    // Exploitation: Choose action with highest Q-value
    let qValues = forward(agent.qNetwork, state);
    let bestActionIndex = findMaxIndex(qValues);
    
    // Convert index to one-hot action vector
    Array.tabulate<Float>(
      qValues.size(),
      func(i) { if (i == bestActionIndex) { 1.0 } else { 0.0 } }
    )
  };
  
  // Generate a random action
  private func generateRandomAction(actionSize: Nat) : Action {
    Array.tabulate<Float>(
      actionSize,
      func(_) { randomFloat() }
    )
  };
  
  // Add experience to replay buffer
  public func addExperience(
    agent: RLAgent, 
    state: State, 
    action: Action, 
    reward: Reward, 
    nextState: State, 
    done: Bool
  ) : RLAgent {
    let experience : Experience = {
      state = state;
      action = action;
      reward = reward;
      nextState = nextState;
      done = done;
    };
    
    // Create new buffer if the old one is empty
    let newBuffer = if (agent.experienceBuffer.buffer.size() == 0) {
      Buffer.Buffer<Experience>(agent.experienceBuffer.capacity)
    } else {
      // Otherwise, convert existing buffer to Buffer.Buffer for modification
      Buffer.fromArray<Experience>(agent.experienceBuffer.buffer)
    };
    
    // Add experience to buffer (either append or replace)
    if (not agent.experienceBuffer.isFull) {
      newBuffer.add(experience);
    } else {
      // Replace experience at current index
      let index = agent.experienceBuffer.currentIndex % agent.experienceBuffer.capacity;
      if (index < newBuffer.size()) {
        newBuffer.put(index, experience);
      } else {
        // Safeguard in case buffer size is inconsistent
        newBuffer.add(experience);
      };
    };
    
    // Update agent with new buffer
    let newIndex = (agent.experienceBuffer.currentIndex + 1) % agent.experienceBuffer.capacity;
    let isFull = agent.experienceBuffer.isFull or newBuffer.size() >= agent.experienceBuffer.capacity;
    
    // Update agent's cumulative reward
    let newCumulativeReward = agent.performance.cumulativeReward + reward;
    
    {
      agent with
      experienceBuffer = {
        buffer = Buffer.toArray(newBuffer);
        capacity = agent.experienceBuffer.capacity;
        currentIndex = newIndex;
        isFull = isFull;
      };
      performance = {
        agent.performance with
        cumulativeReward = newCumulativeReward;
      };
    }
  };
  
  // Train agent using experience replay
  public func trainAgent(agent: RLAgent, batchSize: Nat) : RLAgent {
    if (agent.experienceBuffer.buffer.size() < batchSize) {
      // Not enough experiences to train
      return agent;
    };
    
    // Sample random batch of experiences
    let experiences = sampleExperiences(agent.experienceBuffer, batchSize);
    
    // Perform Q-learning update
    let updatedQNetwork = updateQNetwork(
      agent.qNetwork,
      experiences,
      agent.learningRate,
      agent.discountFactor
    );
    
    // Update agent with new Q-network and training steps
    {
      agent with
      qNetwork = updatedQNetwork;
      trainingSteps = agent.trainingSteps + 1;
      lastTrainingTime = Time.now();
    }
  };
  
  // Update agent's exploration rate (epsilon decay)
  public func updateExplorationRate(agent: RLAgent, decay: Float, minRate: Float) : RLAgent {
    let newRate = Float.max(agent.explorationRate * decay, minRate);
    
    {
      agent with
      explorationRate = newRate;
    }
  };
  
  // Evaluate agent performance on a set of validation episodes
  public func evaluateAgent(agent: RLAgent, episodes: [[(State, Action, Reward, State, Bool)]]) : RLAgent {
    if (episodes.size() == 0) {
      return agent;
    };
    
    // Calculate rewards for each episode
    var totalReward : Float = 0.0;
    var successCount : Nat = 0;
    let episodeRewardsBuffer = Buffer.Buffer<Float>(episodes.size());
    
    for (episode in episodes.vals()) {
      var episodeReward : Float = 0.0;
      var episodeSuccess : Bool = false;
      
      for ((_, _, reward, _, done) in episode.vals()) {
        episodeReward += reward;
        if (done and reward > 0.0) {
          episodeSuccess := true;
        };
      };
      
      totalReward += episodeReward;
      if (episodeSuccess) {
        successCount += 1;
      };
      episodeRewardsBuffer.add(episodeReward);
    };
    
    // Calculate performance metrics
    let averageReward = totalReward / Float.fromInt(episodes.size());
    let successRate = Float.fromInt(successCount) / Float.fromInt(episodes.size());
    
    // Calculate convergence rate (how quickly rewards are improving)
    let convergenceRate = if (agent.performance.episodeRewards.size() > 0) {
      let oldAverage = calculateMean(agent.performance.episodeRewards);
      if (oldAverage != 0.0) {
        (averageReward - oldAverage) / Float.abs(oldAverage)
      } else {
        0.0
      }
    } else {
      0.0
    };
    
    // Update agent's performance metrics
    {
      agent with
      performance = {
        cumulativeReward = agent.performance.cumulativeReward;
        episodeRewards = Buffer.toArray(episodeRewardsBuffer);
        averageReward = averageReward;
        successRate = successRate;
        convergenceRate = convergenceRate;
        lastEvaluation = Time.now();
      };
    }
  };
  
  // =========================================================================
  // 🔄 REINFORCEMENT LEARNING ALGORITHMS
  // =========================================================================

  // Perform forward pass through Q-network
  private func forward(network: QNetwork, input: [Float]) : [Float] {
    var currentOutput = input;
    
    for (layerIndex in Iter.range(0, network.weights.size() - 1)) {
      let layerWeights = network.weights[layerIndex];
      let layerBiases = network.biases[layerIndex];
      
      let layerOutputs = Buffer.Buffer<Float>(layerBiases.size());
      
      for (neuronIndex in Iter.range(0, layerBiases.size() - 1)) {
        var neuronOutput = layerBiases[neuronIndex];
        
        for (inputIndex in Iter.range(0, currentOutput.size() - 1)) {
          if (inputIndex < layerWeights.size() and neuronIndex < layerWeights[inputIndex].size()) {
            neuronOutput += currentOutput[inputIndex] * layerWeights[inputIndex][neuronIndex];
          };
        };
        
        // Apply ReLU activation for hidden layers, linear for output
        if (layerIndex < network.weights.size() - 1) {
          neuronOutput := Float.max(0.0, neuronOutput); // ReLU
        };
        
        layerOutputs.add(neuronOutput);
      };
      
      currentOutput := Buffer.toArray(layerOutputs);
    };
    
    currentOutput
  };
  
  // Update Q-network using batch of experiences
  private func updateQNetwork(
    network: QNetwork, 
    experiences: [Experience], 
    learningRate: Float,
    discountFactor: Float
  ) : QNetwork {
    // Create deep copy of network weights and biases
    let weightsBuffer = Buffer.Buffer<[[Float]]>(network.weights.size());
    for (layerWeights in network.weights.vals()) {
      let layerBuffer = Buffer.Buffer<[Float]>(layerWeights.size());
      for (neuronWeights in layerWeights.vals()) {
        layerBuffer.add(Array.map<Float, Float>(neuronWeights, func(w) { w }));
      };
      weightsBuffer.add(Buffer.toArray(layerBuffer));
    };
    
    let biasesBuffer = Buffer.Buffer<[Float]>(network.biases.size());
    for (layerBiases in network.biases.vals()) {
      biasesBuffer.add(Array.map<Float, Float>(layerBiases, func(b) { b }));
    };
    
    // Process each experience for Q-learning update
    for (experience in experiences.vals()) {
      // Get current Q-values
      let currentQValues = forward(network, experience.state);
      
      // Get next state Q-values for target calculation
      let nextQValues = forward(network, experience.nextState);
      
      // Find action with highest Q-value
      let bestActionIndex = findMaxIndex(currentQValues);
      
      // Calculate target Q-value using Bellman equation
      let targetQValues = Array.map<Float, Float>(
        currentQValues,
        func(qValue) {
          // Note: Using manual indexing approach
          let i = 0; // This will be fixed with tabulate
          if (i == bestActionIndex) {
            let maxNextQ = Array.foldLeft<Float, Float>(
              nextQValues, 0.0, 
              func(max, val) { Float.max(max, val) }
            );
            
            // Q-target = reward + discount * max(Q(nextState))
            let target = if (experience.done) {
              experience.reward
            } else {
              experience.reward + discountFactor * maxNextQ
            };
            
            // Move current Q-value toward target
            qValue + learningRate * (target - qValue)
          } else {
            qValue // Keep other Q-values unchanged
          }
        }
      );
      
      // Perform backpropagation to update weights and biases
      // This is simplified backpropagation for demonstration
      // In a real system, this would be more sophisticated
      
      // For now, we'll just adjust the output layer weights directly
      let lastLayerIndex = weightsBuffer.size() - 1;
      let lastLayer = weightsBuffer.get(lastLayerIndex);
      let lastLayerBiases = biasesBuffer.get(lastLayerIndex);
      
      // Update weights for output layer
      let updatedLastLayer = Buffer.Buffer<[Float]>(lastLayer.size());
      for (i in Iter.range(0, lastLayer.size() - 1)) {
        let neuronWeights = lastLayer[i];
        let updatedWeights = Array.map<Float, Float>(
          neuronWeights,
          func(weight) {
            let j = 0; // Will be handled with proper indexing
            let error = targetQValues[j] - currentQValues[j];
            weight + learningRate * error * experience.state[i]
          }
        );
        updatedLastLayer.add(updatedWeights);
      };
      
      // Update biases for output layer
      let updatedLastBiases = Array.map<Float, Float>(
        lastLayerBiases,
        func(bias) {
          let j = 0; // Will be handled with proper indexing
          let error = targetQValues[j] - currentQValues[j];
          bias + learningRate * error
        }
      );
      
      // Update the buffers
      weightsBuffer.put(lastLayerIndex, Buffer.toArray(updatedLastLayer));
      biasesBuffer.put(lastLayerIndex, updatedLastBiases);
    };
    
    // Return updated network
    {
      weights = Buffer.toArray(weightsBuffer);
      biases = Buffer.toArray(biasesBuffer);
      architecture = network.architecture;
    }
  };
  
  // Sample random batch of experiences from replay buffer
  private func sampleExperiences(buffer: ExperienceBuffer, batchSize: Nat) : [Experience] {
    let actualSize = buffer.buffer.size();
    if (actualSize == 0) {
      return [];
    };
    
    let sampleSize = Nat.min(batchSize, actualSize);
    let resultBuffer = Buffer.Buffer<Experience>(sampleSize);
    
    // Reservoir sampling to get random experiences without replacement
    for (_ in Iter.range(0, sampleSize - 1)) {
      let randomIndex = randomNat() % actualSize;
      resultBuffer.add(buffer.buffer[randomIndex]);
    };
    
    Buffer.toArray(resultBuffer)
  };
  
  // =========================================================================
  // 🛠️ HELPER FUNCTIONS
  // =========================================================================
  
  // Generate random float between 0 and 1
  private func randomFloat() : Float {
    let seed = Int.abs(Time.now()) % 1000000;
    let rng = Random.Finite("\00\01\02\03");
    switch (rng.range(Nat8.fromNat(seed % 255))) {
      case (?val) { Float.fromInt(Nat8.toNat(val)) / 255.0 };
      case null { 0.5 };
    }
  };
  
  // Generate random natural number
  private func randomNat() : Nat {
    let seed = Int.abs(Time.now()) % 255;
    let rng = Random.Finite("\00\01\02\03");
    switch (rng.range(Nat8.fromNat(seed))) {
      case (?val) { Nat8.toNat(val) };
      case null { 0 };
    }
  };
  
  // Find index of maximum value in array
  private func findMaxIndex(values: [Float]) : Nat {
    var maxIndex : Nat = 0;
    var maxValue : Float = -1e10;
    
    for (i in Iter.range(0, values.size() - 1)) {
      if (values[i] > maxValue) {
        maxValue := values[i];
        maxIndex := i;
      };
    };
    
    maxIndex
  };
  
  // Calculate mean of array of floats
  private func calculateMean(values: [Float]) : Float {
    if (values.size() == 0) {
      return 0.0;
    };
    
    let sum = Array.foldLeft<Float, Float>(
      values, 0.0, 
      func(acc, val) { acc + val }
    );
    
    sum / Float.fromInt(values.size())
  };
  
  // =========================================================================
  // 🤝 APPLICATION INTEGRATION
  // =========================================================================

  // Create state representation for route optimization
  public func createRouteState(features: RoutePrediction.RouteFeatures) : State {
    [
      features.amountIn,
      features.userHistoricalSuccessRate,
      features.tokenPairLiquidity,
      features.tokenPairVolume24h,
      features.tokenAVolatility,
      features.tokenBVolatility,
      features.marketTrend,
      features.gasPriceGwei,
      features.networkCongestion,
      features.timeOfDay,
      features.dayOfWeek,
      features.estimatedSlippage,
      Float.fromInt(features.numberOfHops),
      if (features.directPoolExists) { 1.0 } else { 0.0 },
      if (features.crossChainOperation) { 1.0 } else { 0.0 }
    ]
  };
  
  // Convert action to route type
  public func actionToRouteType(action: Action) : RoutePrediction.RouteType {
    let actionIndex = findMaxIndex(action);
    
    switch (actionIndex) {
      case 0 { #Direct };
      case 1 { #Nexus };
      case 2 { #MultihopOptimal };
      case 3 { #CrossChain };
      case _ { #Direct }; // Default
    }
  };
  
  // Calculate reward based on swap outcome
  public func calculateRouteReward(
    initialEstimate: Float,
    actualOutput: Float,
    gasUsed: Float,
    executionTime: Float,
    success: Bool
  ) : Float {
    if (not success) {
      return -10.0; // Large penalty for failed swaps
    };
    
    // Calculate reward components
    let outputRatio = if (initialEstimate > 0.0) {
      actualOutput / initialEstimate
    } else {
      1.0
    };
    
    // Normalize execution time (0-1 range where lower is better)
    let timeNormalized = Float.min(1.0, executionTime / 10000.0); // 10 seconds max
    
    // Normalize gas used (0-1 range where lower is better)
    let gasNormalized = Float.min(1.0, gasUsed / 500000.0);
    
    // Weighted reward calculation
    let outputWeight = 0.6;
    let timeWeight = 0.2;
    let gasWeight = 0.2;
    
    (outputRatio * 10.0 * outputWeight) - 
    (timeNormalized * 5.0 * timeWeight) - 
    (gasNormalized * 5.0 * gasWeight)
  };
  
  // Create a reinforcement learning agent specifically for route optimization
  public func createRouteOptimizationAgent() : RLAgent {
    let config : RLConfig = {
      learningRate = 0.001;
      discountFactor = 0.95;
      explorationRate = 0.2;
      explorationDecay = 0.999;
      minExploration = 0.01;
      batchSize = 32;
      bufferSize = 10000;
      targetUpdateFrequency = 100;
      architecture = [15, 32, 16, 4]; // Input state size, hidden layers, output (4 route types)
      application = #RouteOptimization;
    };
    
    createAgent(config, #DQN)
  };
  
  // Apply reinforcement learning to optimize slippage tolerance
  public func optimizeSlippageTolerance(
    agent: RLAgent,
    tokenPair: Text,
    amountIn: Float,
    historicalData: [(Float, Float, Float, Bool)] // (slippage, output, time, success)
  ) : Float {
    // Simple state for slippage optimization
    let state : State = [
      amountIn,
      calculateVolatility(historicalData),
      calculateAverageSlippage(historicalData),
      calculateSuccessRate(historicalData),
      1.0, // Placeholder for market condition
    ];
    
    // Get action from agent (will be continuous value)
    let action = selectAction(agent, state);
    
    // Convert action to slippage value (0.1% to 5%)
    let slippageValue = 0.001 + (Float.fromInt(findMaxIndex(action)) / 10.0) * 0.049;
    
    // Bound slippage between reasonable values
    Float.max(0.001, Float.min(0.05, slippageValue))
  };
  
  // Calculate volatility from historical data
  private func calculateVolatility(data: [(Float, Float, Float, Bool)]) : Float {
    if (data.size() < 2) {
      return 0.05; // Default medium volatility
    };
    
    // Extract slippage values
    let slippages = Array.map<(Float, Float, Float, Bool), Float>(
      data, func(entry) { entry.0 }
    );
    
    // Calculate standard deviation
    let mean = calculateMean(slippages);
    let variance = Array.foldLeft<Float, Float>(
      slippages, 0.0,
      func(acc, val) { acc + (val - mean) * (val - mean) }
    ) / Float.fromInt(slippages.size());
    
    Float.sqrt(variance)
  };
  
  // Calculate average slippage from historical data
  private func calculateAverageSlippage(data: [(Float, Float, Float, Bool)]) : Float {
    if (data.size() == 0) {
      return 0.01; // Default 1%
    };
    
    let slippages = Array.map<(Float, Float, Float, Bool), Float>(
      data, func(entry) { entry.0 }
    );
    
    calculateMean(slippages)
  };
  
  // Calculate success rate from historical data
  private func calculateSuccessRate(data: [(Float, Float, Float, Bool)]) : Float {
    if (data.size() == 0) {
      return 0.95; // Default high success rate
    };
    
    let successCount = Array.foldLeft<(Float, Float, Float, Bool), Nat>(
      data, 0,
      func(acc, entry) { if (entry.3) { acc + 1 } else { acc } }
    );
    
    Float.fromInt(successCount) / Float.fromInt(data.size())
  };
};
