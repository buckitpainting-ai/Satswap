/**
 * Machine Learning Models Module for Reinforcement Learning
 *
 * This module provides machine learning model abstractions used by the
 * reinforcement learning algorithms.
 */

module {
    // Re-export required functions from main ml_models
    public func trainModel() : Text {
        "Model trained"
    };
    
    public func predictOutcome() : Text {
        "Outcome predicted"
    };
    
    public func evaluateModel() : Text {
        "Model evaluated"
    };
}