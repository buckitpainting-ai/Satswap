#!/usr/bin/env node

/**
 * CLI demo for cross-chain fee optimization
 * This is a simulated CLI tool demonstrating how to use the Polyglot.fi
 * cross-chain fee optimization API
 */

const API_BASE = 'https://api.polyglot.fi';

// Dependencies
const fetch = require('node-fetch');
const chalk = require('chalk');
const figlet = require('figlet');
const inquirer = require('inquirer');
const ora = require('ora');
const Table = require('cli-table');

// Helper to format numbers
function formatUSD(value) {
    return `$${parseFloat(value).toFixed(2)}`;
}

function formatPercent(value) {
    return `${parseFloat(value).toFixed(1)}%`;
}

// Helper to format time
function formatTime(seconds) {
    if (seconds < 60) {
        return `${seconds} seconds`;
    } else if (seconds < 3600) {
        return `${Math.floor(seconds / 60)} minutes ${seconds % 60} seconds`;
    } else {
        const hours = Math.floor(seconds / 3600);
        const mins = Math.floor((seconds % 3600) / 60);
        return `${hours} hours ${mins} minutes`;
    }
}

// Show welcome banner
console.log(chalk.blue(figlet.textSync('Polyglot.fi', { horizontalLayout: 'full' })));
console.log(chalk.green('Cross-Chain Fee Optimizer CLI Demo'));
console.log('');

// Main menu
async function mainMenu() {
    const { action } = await inquirer.prompt([
        {
            type: 'list',
            name: 'action',
            message: 'What would you like to do?',
            choices: [
                { name: 'Optimize fees for cross-chain transaction', value: 'optimize' },
                { name: 'Get quick fee recommendation for a single chain', value: 'quickfee' },
                { name: 'Check MEV protection recommendation', value: 'mev' },
                { name: 'View chain fee summary', value: 'summary' },
                { name: 'Check optimal transaction timing', value: 'timing' },
                { name: 'Exit', value: 'exit' }
            ]
        }
    ]);

    switch (action) {
        case 'optimize':
            await optimizeFees();
            break;
        case 'quickfee':
            await quickFeeRecommendation();
            break;
        case 'mev':
            await mevProtection();
            break;
        case 'summary':
            await chainFeeSummary();
            break;
        case 'timing':
            await optimalTiming();
            break;
        case 'exit':
            console.log(chalk.blue('Thank you for using Polyglot.fi Cross-Chain Fee Optimizer!'));
            process.exit(0);
    }

    // Return to main menu
    await mainMenu();
}

// Optimize fees for cross-chain transaction
async function optimizeFees() {
    console.log(chalk.blue('\n=== Cross-Chain Fee Optimizer ===\n'));

    // Get transaction details from user
    const answers = await inquirer.prompt([
        {
            type: 'list',
            name: 'sourceChain',
            message: 'Select source chain:',
            choices: ['ETH', 'BSC', 'AVAX', 'MATIC', 'SOL', 'ICP']
        },
        {
            type: 'list',
            name: 'destChain',
            message: 'Select destination chain:',
            choices: ['ETH', 'BSC', 'AVAX', 'MATIC', 'SOL', 'ICP']
        },
        {
            type: 'list',
            name: 'sourceToken',
            message: 'Select token to transfer:',
            choices: ['ETH', 'BTC', 'USDC', 'USDT', 'AVAX', 'MATIC', 'SOL', 'ICP']
        },
        {
            type: 'number',
            name: 'amount',
            message: 'Enter amount to transfer:',
            default: 100
        },
        {
            type: 'list',
            name: 'transactionType',
            message: 'Select transaction type:',
            choices: ['Transfer', 'Swap', 'Bridge', 'Lend', 'Borrow', 'Stake']
        },
        {
            type: 'list',
            name: 'urgency',
            message: 'How urgent is this transaction?',
            choices: ['High', 'Medium', 'Low']
        }
    ]);

    // Additional options
    const { useAdvancedOptions } = await inquirer.prompt([
        {
            type: 'confirm',
            name: 'useAdvancedOptions',
            message: 'Do you want to specify advanced options?',
            default: false
        }
    ]);

    let userPreferences = null;
    let riskProfile = null;

    if (useAdvancedOptions) {
        const advOptions = await inquirer.prompt([
            {
                type: 'number',
                name: 'costSensitivity',
                message: 'Cost sensitivity (0.0-1.0, higher means more cost-sensitive):',
                default: 0.5
            },
            {
                type: 'number',
                name: 'timePreference',
                message: 'Time preference (0.0-1.0, higher means faster execution preferred):',
                default: 0.5
            },
            {
                type: 'number',
                name: 'mevProtectionLevel',
                message: 'MEV protection level (0.0-1.0, higher means more protection):',
                default: 0.5
            },
            {
                type: 'number',
                name: 'riskTolerance',
                message: 'Risk tolerance (0.0-1.0, higher means more risk-tolerant):',
                default: 0.5
            }
        ]);

        userPreferences = {
            costSensitivity: advOptions.costSensitivity,
            timePreference: advOptions.timePreference,
            mevProtectionLevel: advOptions.mevProtectionLevel
        };

        riskProfile = {
            riskTolerance: advOptions.riskTolerance,
            valueAtRisk: answers.amount * 10, // Simplified calculation
            securityPreference: 1.0 - advOptions.riskTolerance
        };
    }

    // Prepare API request
    const apiRequest = {
        sourceChain: answers.sourceChain,
        destChain: answers.destChain,
        sourceToken: answers.sourceToken,
        destToken: answers.sourceToken, // Using same token for simplicity
        amount: answers.amount,
        userPreferences,
        riskProfile,
        transactionType: answers.transactionType,
        urgency: answers.urgency
    };

    // Show spinner during API call
    const spinner = ora('Optimizing fees...').start();

    // Simulate API call
    await new Promise(resolve => setTimeout(resolve, 2000));
    
    spinner.succeed('Optimization complete!');

    // MOCK API RESPONSE
    // In a real implementation, we would make an actual API call:
    // const response = await fetch(`${API_BASE}/api/v1/fee/optimize`, {
    //     method: 'POST',
    //     headers: { 'Content-Type': 'application/json' },
    //     body: JSON.stringify(apiRequest)
    // });
    // const result = await response.json();

    // Mock response based on user inputs
    const mockResponse = getMockOptimizationResponse(apiRequest);

    // Display results
    console.log('\n' + chalk.green('=== Fee Optimization Results ===') + '\n');
    
    // Summary box
    const table = new Table({
        head: [chalk.cyan('Metric'), chalk.cyan('Value')],
        colWidths: [30, 50]
    });

    const result = mockResponse.optimizationResult;

    table.push(
        ['Total Cost', chalk.yellow(formatUSD(result.totalCost))],
        ['Savings vs Default', chalk.green(formatUSD(result.savingsVsDefault) + ` (${formatPercent((result.savingsVsDefault/result.totalCost)*100)})`)],
        ['MEV Protection', result.mevProtectionEnabled ? chalk.green('Enabled') : chalk.red('Disabled')],
        ['Timing Recommendation', formatTimingRecommendation(result.timingRecommendation)]
    );

    console.log(table.toString());

    // Chain-specific recommendations
    console.log('\n' + chalk.blue('Chain-Specific Fee Recommendations:'));
    
    const recTable = new Table({
        head: [chalk.cyan('Chain'), chalk.cyan('Gas Price'), chalk.cyan('Priority Fee'), chalk.cyan('USD Cost'), chalk.cyan('Next Block Probability')],
        colWidths: [10, 15, 15, 15, 25]
    });

    for (const rec of result.recommendations) {
        recTable.push([
            rec.chainId,
            rec.recommendedGasPrice.toFixed(2),
            rec.priorityFee.toFixed(2),
            formatUSD(rec.usdCost),
            `${(rec.nextBlockProbability * 100).toFixed(1)}%`
        ]);
    }

    console.log(recTable.toString());

    // Path information
    if (result.operation.path.length > 0) {
        console.log('\n' + chalk.blue('Transaction Path:'));
        
        const pathTable = new Table({
            head: [chalk.cyan('#'), chalk.cyan('From'), chalk.cyan('To'), chalk.cyan('Protocol')],
            colWidths: [5, 20, 20, 20]
        });

        result.operation.path.forEach((hop, index) => {
            pathTable.push([
                index + 1,
                `${hop.fromChain} (${hop.fromToken})`,
                `${hop.toChain} (${hop.toToken})`,
                hop.protocol
            ]);
        });

        console.log(pathTable.toString());
    }

    // Explanation
    console.log('\n' + chalk.blue('Explanation:'));
    console.log(mockResponse.explanation);
    
    console.log('\n');
}

// Get quick fee recommendation for a single chain
async function quickFeeRecommendation() {
    console.log(chalk.blue('\n=== Quick Fee Recommendation ===\n'));

    const { chainId, urgency } = await inquirer.prompt([
        {
            type: 'list',
            name: 'chainId',
            message: 'Select chain:',
            choices: ['ETH', 'BSC', 'AVAX', 'MATIC', 'SOL', 'ICP']
        },
        {
            type: 'list',
            name: 'urgency',
            message: 'How urgent is this transaction?',
            choices: ['High', 'Medium', 'Low']
        }
    ]);

    const spinner = ora('Getting fee recommendation...').start();
    await new Promise(resolve => setTimeout(resolve, 1000));
    spinner.succeed('Fee recommendation retrieved!');

    // Mock response
    const mockResponse = getMockQuickFeeRecommendation(chainId, urgency);

    // Display results
    console.log('\n' + chalk.green('=== Fee Recommendation ===') + '\n');
    
    const table = new Table({
        head: [chalk.cyan('Metric'), chalk.cyan('Value')],
        colWidths: [30, 30]
    });

    table.push(
        ['Base Fee', `${mockResponse.baseFee.toFixed(2)} ${mockResponse.gasUnit}`],
        ['Priority Fee', `${mockResponse.priorityFee.toFixed(2)} ${mockResponse.gasUnit}`],
        ['Estimated Confirmation Time', formatTime(mockResponse.estimatedConfirmationSeconds)],
        ['Cost (standard transfer)', formatUSD(mockResponse.usdCostForStandardTx)]
    );

    console.log(table.toString());
    console.log('\n');
}

// Check MEV protection recommendation
async function mevProtection() {
    console.log(chalk.blue('\n=== MEV Protection Recommendation ===\n'));

    const { chainId, token, amount } = await inquirer.prompt([
        {
            type: 'list',
            name: 'chainId',
            message: 'Select chain:',
            choices: ['ETH', 'BSC', 'AVAX', 'MATIC', 'SOL', 'ICP']
        },
        {
            type: 'list',
            name: 'token',
            message: 'Select token:',
            choices: ['ETH', 'BTC', 'USDC', 'USDT', 'AVAX', 'MATIC', 'SOL', 'ICP']
        },
        {
            type: 'number',
            name: 'amount',
            message: 'Enter amount:',
            default: 1.0
        }
    ]);

    const spinner = ora('Analyzing MEV protection needs...').start();
    await new Promise(resolve => setTimeout(resolve, 1500));
    spinner.succeed('Analysis complete!');

    // Mock response
    const mockResponse = getMockMevProtection(chainId, token, amount);

    // Display results
    console.log('\n' + chalk.green('=== MEV Protection Analysis ===') + '\n');
    
    const table = new Table({
        head: [chalk.cyan('Metric'), chalk.cyan('Value')],
        colWidths: [30, 50]
    });

    table.push(
        ['Recommendation', mockResponse.recommendedProtection ? chalk.green('Protection Recommended') : chalk.yellow('Protection Optional')],
        ['Protection Level', getProtectionLevelText(mockResponse.protectionLevel)],
        ['Cost Increase', `${formatPercent(mockResponse.costIncreasePercentage)} (${formatUSD(mockResponse.costIncreaseUsd)})`]
    );

    console.log(table.toString());
    
    // Add explanation based on chain and amount
    console.log('\n' + chalk.blue('Explanation:'));
    
    if (chainId === 'ETH' && amount > 5) {
        console.log('Your transaction involves a significant amount of ETH on Ethereum mainnet,');
        console.log('which makes it a potential target for MEV bots. We strongly recommend');
        console.log('using MEV protection for this transaction to prevent frontrunning and sandwich attacks.');
    } else if (['ETH', 'BSC', 'AVAX', 'MATIC'].includes(chainId)) {
        console.log('This transaction is on an EVM chain where MEV activity is present.');
        console.log('The recommended protection level will help ensure fair transaction execution.');
    } else {
        console.log('This chain has minimal MEV activity, so protection is less critical.');
        console.log('However, using standard protection is still recommended for high-value transactions.');
    }
    
    console.log('\n');
}

// View chain fee summary
async function chainFeeSummary() {
    console.log(chalk.blue('\n=== Chain Fee Summary ===\n'));

    const spinner = ora('Fetching fee summary for all chains...').start();
    await new Promise(resolve => setTimeout(resolve, 2000));
    spinner.succeed('Fee summary retrieved!');

    // Mock response
    const mockResponse = getMockFeeSummary();

    // Display results
    console.log('\n' + chalk.green('=== Current Fee Summary Across Chains ===') + '\n');
    
    const table = new Table({
        head: [chalk.cyan('Chain'), chalk.cyan('Standard Cost'), chalk.cyan('Speed Ratio'), chalk.cyan('Gas Unit')],
        colWidths: [10, 20, 15, 15]
    });

    for (const chain of mockResponse.chains) {
        table.push([
            chain.chainId,
            formatUSD(chain.standardUsdCost),
            chain.speedRatio.toFixed(2) + 'x',
            chain.gasUnit
        ]);
    }

    console.log(table.toString());
    
    // Add interpretation
    console.log('\n' + chalk.blue('Interpretation:'));
    console.log('• Speed Ratio: Higher values indicate faster confirmation for premium fees');
    console.log('• Standard Cost: Estimated cost for a basic transfer transaction');
    console.log('• Ethereum currently has the highest gas prices');
    console.log('• Solana and ICP offer the lowest transaction costs');
    
    console.log('\n');
}

// Check optimal transaction timing
async function optimalTiming() {
    console.log(chalk.blue('\n=== Optimal Transaction Timing ===\n'));

    const { chainId } = await inquirer.prompt([
        {
            type: 'list',
            name: 'chainId',
            message: 'Select chain:',
            choices: ['ETH', 'BSC', 'AVAX', 'MATIC', 'SOL', 'ICP']
        }
    ]);

    const spinner = ora('Analyzing optimal timing...').start();
    await new Promise(resolve => setTimeout(resolve, 1500));
    spinner.succeed('Analysis complete!');

    // Mock response
    const mockResponse = getMockTimingAnalysis(chainId);

    // Display results
    console.log('\n' + chalk.green('=== Timing Analysis ===') + '\n');
    
    const table = new Table({
        head: [chalk.cyan('Metric'), chalk.cyan('Value')],
        colWidths: [30, 50]
    });

    table.push(
        ['Current Hour (UTC)', mockResponse.currentHour.toString()],
        ['Congestion Level', getCongestionLevelText(mockResponse.congestionLevel)],
        ['Best Time to Execute', getBestTimeText(mockResponse.bestTimeToExecute, mockResponse.currentHour)],
        ['Potential Savings', formatPercent(mockResponse.potentialSavingsPercent)]
    );

    console.log(table.toString());
    
    // Add visualization of daily gas pattern
    console.log('\n' + chalk.blue('Daily Gas Price Pattern:'));
    
    // Simple ASCII visualization of gas prices through the day
    let visualization = '';
    for (let hour = 0; hour < 24; hour++) {
        const hourText = hour.toString().padStart(2, '0') + ':00';
        let barColor = chalk.green;
        let barLength = 10;
        
        // Make the pattern follow a curve - higher during business hours
        if (hour >= 12 && hour <= 18) {
            barLength = 25; // Peak hours
            barColor = chalk.red;
        } else if ((hour >= 8 && hour < 12) || (hour > 18 && hour <= 20)) {
            barLength = 18; // Shoulder hours
            barColor = chalk.yellow;
        }
        
        // Highlight current hour
        const prefix = hour === mockResponse.currentHour ? chalk.blue('▶ ') : '  ';
        
        // Highlight best hour
        const bestHourMarker = (mockResponse.bestTimeToExecute.hour === hour) ? chalk.green(' ← Best') : '';
        
        visualization += `${prefix}${hourText} ${barColor('█'.repeat(barLength))}${bestHourMarker}\n`;
    }
    
    console.log(visualization);
    console.log('\n');
}

// Helper functions for formatting
function formatTimingRecommendation(timing) {
    if (timing.type === 'ExecuteNow') {
        return chalk.green('Execute now');
    } else if (timing.type === 'Wait') {
        return chalk.yellow(`Wait ${formatTime(timing.seconds)}`);
    } else if (timing.type === 'SpecificTime') {
        const date = new Date(timing.timestamp / 1000000);
        return chalk.yellow(`Execute at ${date.toLocaleTimeString()}`);
    }
    return '';
}

function getProtectionLevelText(level) {
    switch (level) {
        case 'None':
            return chalk.gray('None');
        case 'Standard':
            return chalk.green('Standard');
        case 'Strong':
            return chalk.blue('Strong');
        case 'Maximum':
            return chalk.magenta('Maximum');
        default:
            return level;
    }
}

function getCongestionLevelText(level) {
    if (level.includes('High')) {
        return chalk.red(level);
    } else if (level.includes('Normal')) {
        return chalk.green(level);
    } else {
        return chalk.yellow(level);
    }
}

function getBestTimeText(bestTime, currentHour) {
    if (bestTime === 'now') {
        return chalk.green('Now (current conditions optimal)');
    } else {
        const hourText = bestTime.hour.toString().padStart(2, '0') + ':00 UTC';
        if (bestTime.hour === currentHour) {
            return chalk.green(`Now (${hourText})`);
        } else {
            return chalk.yellow(hourText);
        }
    }
}

// Mock API responses
function getMockOptimizationResponse(request) {
    // Base cost depends on chains and token
    const baseTotal = (request.sourceChain === 'ETH' || request.destChain === 'ETH') ? 25.0 : 10.0;
    const urgencyMultiplier = request.urgency === 'High' ? 1.2 : (request.urgency === 'Low' ? 0.8 : 1.0);
    const amountMultiplier = Math.min(1 + (Math.log10(request.amount) / 10), 1.5);
    
    const totalCost = baseTotal * urgencyMultiplier * amountMultiplier;
    const savings = totalCost * 0.15; // 15% savings from optimization
    
    // Path depends on whether same chain or cross-chain
    const path = [];
    if (request.sourceChain !== request.destChain) {
        // Simple bridge hop
        path.push({
            fromChain: request.sourceChain,
            toChain: request.destChain,
            fromToken: request.sourceToken,
            toToken: request.destToken,
            protocol: 'Polyglot Bridge',
            estimatedGasUsed: 250000
        });
    }
    
    // Generate recommendations based on chains
    const recommendations = [];
    
    // Source chain recommendation
    recommendations.push({
        chainId: request.sourceChain,
        recommendedGasPrice: getChainGasPrice(request.sourceChain) * urgencyMultiplier,
        priorityFee: getChainPriorityFee(request.sourceChain) * urgencyMultiplier,
        gasLimit: 150000,
        usdCost: totalCost * 0.4, // 40% of cost on source chain
        nextBlockProbability: request.urgency === 'High' ? 0.95 : (request.urgency === 'Low' ? 0.7 : 0.85)
    });
    
    // If cross-chain, add destination chain
    if (request.sourceChain !== request.destChain) {
        recommendations.push({
            chainId: request.destChain,
            recommendedGasPrice: getChainGasPrice(request.destChain) * urgencyMultiplier,
            priorityFee: getChainPriorityFee(request.destChain) * urgencyMultiplier,
            gasLimit: 100000,
            usdCost: totalCost * 0.6, // 60% of cost on destination chain
            nextBlockProbability: request.urgency === 'High' ? 0.92 : (request.urgency === 'Low' ? 0.65 : 0.8)
        });
    }
    
    // Generate timing recommendation
    const timing = request.urgency === 'High' ? 
        { type: 'ExecuteNow' } : 
        (Math.random() > 0.5 ? { type: 'ExecuteNow' } : { type: 'Wait', seconds: 1800 });
    
    // Generate MEV protection setting
    const mevProtection = request.sourceChain === 'ETH' || 
        (request.userPreferences && request.userPreferences.mevProtectionLevel > 0.5);
    
    // Generate explanation
    let explanation = `Polyglot AI has optimized your ${request.transactionType.toLowerCase()} from ${request.sourceChain} to ${request.destChain}.\n`;
    explanation += `Total estimated cost: $${totalCost.toFixed(2)} (saving $${savings.toFixed(2)}, or ${(savings/totalCost*100).toFixed(1)}%).\n`;
    
    if (timing.type === 'ExecuteNow') {
        explanation += 'Timing recommendation: Execute now for optimal fees.\n';
    } else {
        explanation += `Timing recommendation: Wait ${formatTime(timing.seconds)} for better fees.\n`;
    }
    
    explanation += mevProtection ? 'MEV protection is enabled to safeguard your transaction.\n' : 'MEV protection is not needed for this transaction.\n';
    
    if (path.length > 0) {
        explanation += `This transaction will use ${path.length} hop(s) across different protocols:\n`;
        for (let i = 0; i < path.length; i++) {
            const hop = path[i];
            explanation += `- Hop ${i+1}: ${hop.fromChain} (${hop.fromToken}) → ${hop.toChain} (${hop.toToken}) via ${hop.protocol}\n`;
        }
    } else {
        explanation += `This is a direct transaction on ${request.sourceChain}.\n`;
    }
    
    explanation += 'This optimization will remain valid for 60 seconds.';
    
    // Final response object
    return {
        optimizationResult: {
            totalCost: totalCost,
            savingsVsDefault: savings,
            mevProtectionEnabled: mevProtection,
            timingRecommendation: timing,
            validityPeriodSeconds: 60,
            timestamp: Date.now() * 1000000,
            recommendations: recommendations,
            operation: {
                sourceChain: request.sourceChain,
                destinationChain: request.destChain,
                sourceToken: request.sourceToken,
                destinationToken: request.destToken,
                amount: request.amount,
                estimatedUsdValue: request.amount * getTokenUsdPrice(request.sourceToken),
                path: path
            }
        },
        explanation: explanation,
        alternativeRoutes: null,
        historicalComparison: {
            averageFee: totalCost * 1.15,
            percentileFee: 25.0,
            recommendation: totalCost < (totalCost * 1.15 * 0.9) ? 
                'Current fees are lower than average. Good time to transact.' : 
                'Current fees are close to average.'
        }
    };
}

function getMockQuickFeeRecommendation(chainId, urgency) {
    const baseGasPrice = getChainGasPrice(chainId);
    const priorityFee = getChainPriorityFee(chainId);
    const gasUnit = getChainGasUnit(chainId);
    
    const urgencyMultiplier = urgency === 'High' ? 1.2 : (urgency === 'Low' ? 0.8 : 1.0);
    const adjustedBasePrice = baseGasPrice * urgencyMultiplier;
    const adjustedPriorityFee = priorityFee * urgencyMultiplier;
    
    // Calculate confirmation time
    const baseConfirmationTime = getChainBaseTime(chainId);
    const adjustedConfirmationTime = Math.round(baseConfirmationTime / urgencyMultiplier);
    
    // Calculate USD cost for standard transaction (21,000 gas units)
    const gasUnitPrice = getChainGasUnitUsdPrice(chainId);
    const usdCost = (adjustedBasePrice + adjustedPriorityFee) * gasUnitPrice * 21000;
    
    return {
        baseFee: adjustedBasePrice,
        priorityFee: adjustedPriorityFee,
        gasUnit: gasUnit,
        estimatedConfirmationSeconds: adjustedConfirmationTime,
        usdCostForStandardTx: usdCost
    };
}

function getMockMevProtection(chainId, token, amount) {
    // Determine if protection is recommended based on chain, token and amount
    const tokenValue = amount * getTokenUsdPrice(token);
    const isEvmChain = ['ETH', 'BSC', 'AVAX', 'MATIC'].includes(chainId);
    
    let recommendedLevel = 'None';
    let recommendedProtection = false;
    let costIncreasePercent = 0.0;
    
    if (isEvmChain) {
        if (tokenValue > 10000) {
            recommendedLevel = 'Maximum';
            recommendedProtection = true;
            costIncreasePercent = 20.0;
        } else if (tokenValue > 1000) {
            recommendedLevel = 'Strong';
            recommendedProtection = true;
            costIncreasePercent = 10.0;
        } else if (tokenValue > 100 || chainId === 'ETH') {
            recommendedLevel = 'Standard';
            recommendedProtection = true;
            costIncreasePercent = 5.0;
        }
    }
    
    // Calculate cost increase
    const baseTransactionCost = getStandardTransactionCost(chainId);
    const costIncrease = baseTransactionCost * (costIncreasePercent / 100);
    
    return {
        recommendedProtection,
        protectionLevel: recommendedLevel,
        costIncreasePercentage: costIncreasePercent,
        costIncreaseUsd: costIncrease
    };
}

function getMockFeeSummary() {
    return {
        chains: [
            { chainId: 'ETH', standardUsdCost: 2.12, speedRatio: 1.8, gasUnit: 'gwei' },
            { chainId: 'BSC', standardUsdCost: 0.26, speedRatio: 1.5, gasUnit: 'gwei' },
            { chainId: 'AVAX', standardUsdCost: 0.48, speedRatio: 2.0, gasUnit: 'nAVAX' },
            { chainId: 'MATIC', standardUsdCost: 0.10, speedRatio: 1.3, gasUnit: 'gwei' },
            { chainId: 'SOL', standardUsdCost: 0.002, speedRatio: 1.0, gasUnit: 'lamports' },
            { chainId: 'ICP', standardUsdCost: 0.001, speedRatio: 1.0, gasUnit: 'cycles' }
        ]
    };
}

function getMockTimingAnalysis(chainId) {
    const currentHour = new Date().getUTCHours();
    
    // Define best and worst hours for each chain
    const chainHours = {
        'ETH': { best: 4, worst: 16 },
        'BSC': { best: 22, worst: 3 },
        'AVAX': { best: 5, worst: 17 },
        'MATIC': { best: 3, worst: 15 },
        'SOL': { best: 4, worst: 16 },
        'ICP': { best: 4, worst: 16 }
    };
    
    const bestHour = chainHours[chainId].best;
    const worstHour = chainHours[chainId].worst;
    
    // Calculate congestion level
    let congestion = 'Normal - Good time for transactions';
    if (Math.abs(currentHour - worstHour) <= 2) {
        congestion = 'High - Consider delaying non-urgent transactions';
    }
    
    // Calculate savings potential
    const potentialSavings = Math.abs(currentHour - bestHour) <= 2 ? 5.0 : 15.0;
    
    return {
        currentHour,
        congestionLevel: congestion,
        bestTimeToExecute: currentHour === bestHour ? 'now' : { hour: bestHour },
        potentialSavingsPercent: potentialSavings
    };
}

// Helper function to get chain-specific gas prices
function getChainGasPrice(chainId) {
    switch (chainId) {
        case 'ETH': return 25.0;
        case 'BSC': return 5.0;
        case 'AVAX': return 35.0;
        case 'MATIC': return 50.0;
        case 'SOL': return 0.00025;
        case 'ICP': return 0.0001;
        default: return 10.0;
    }
}

function getChainPriorityFee(chainId) {
    switch (chainId) {
        case 'ETH': return 1.5;
        case 'BSC': return 0.0;
        case 'AVAX': return 2.0;
        case 'MATIC': return 5.0;
        case 'SOL': return 0.0;
        case 'ICP': return 0.0;
        default: return 1.0;
    }
}

function getChainGasUnit(chainId) {
    switch (chainId) {
        case 'ETH': return 'gwei';
        case 'BSC': return 'gwei';
        case 'AVAX': return 'nAVAX';
        case 'MATIC': return 'gwei';
        case 'SOL': return 'lamports';
        case 'ICP': return 'cycles';
        default: return 'gwei';
    }
}

function getChainBaseTime(chainId) {
    switch (chainId) {
        case 'ETH': return 15;
        case 'BSC': return 3;
        case 'AVAX': return 3;
        case 'MATIC': return 2;
        case 'SOL': return 1;
        case 'ICP': return 2;
        default: return 5;
    }
}

function getChainGasUnitUsdPrice(chainId) {
    switch (chainId) {
        case 'ETH': return 0.000000025;
        case 'BSC': return 0.000000004;
        case 'AVAX': return 0.000000035;
        case 'MATIC': return 0.000000001;
        case 'SOL': return 0.000001;
        case 'ICP': return 0.000001;
        default: return 0.00000001;
    }
}

function getStandardTransactionCost(chainId) {
    switch (chainId) {
        case 'ETH': return 2.12;
        case 'BSC': return 0.26;
        case 'AVAX': return 0.48;
        case 'MATIC': return 0.10;
        case 'SOL': return 0.002;
        case 'ICP': return 0.001;
        default: return 0.50;
    }
}

function getTokenUsdPrice(token) {
    switch (token) {
        case 'ETH': return 3400.0;
        case 'BTC': return 58000.0;
        case 'USDC': return 1.0;
        case 'USDT': return 1.0;
        case 'ICP': return 125.0;
        case 'AVAX': return 32.0;
        case 'MATIC': return 0.95;
        case 'SOL': return 72.0;
        case 'BNB': return 400.0;
        default: return 10.0;
    }
}

// Start the application
mainMenu().catch(console.error);
