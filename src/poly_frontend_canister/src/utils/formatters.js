/**
 * Formats a numerical amount with appropriate commas and decimal places
 * @param {number} amount - The amount to format
 * @param {number} decimals - Number of decimal places to show (default 2)
 * @returns {string} Formatted amount
 */
export const formatAmount = (amount, decimals = 2) => {
  if (amount === undefined || amount === null) return '0';
  
  // Handle extremely large numbers
  if (amount >= 1e9) {
    return `${(amount / 1e9).toFixed(decimals)}B`;
  }
  
  // Handle millions
  if (amount >= 1e6) {
    return `${(amount / 1e6).toFixed(decimals)}M`;
  }
  
  // Handle thousands
  if (amount >= 1e3) {
    return `${(amount / 1e3).toFixed(decimals)}K`;
  }
  
  // Format with commas for thousands
  return amount.toLocaleString(undefined, {
    minimumFractionDigits: decimals,
    maximumFractionDigits: decimals
  });
};

/**
 * Formats a percentage value
 * @param {number} value - The percentage value to format
 * @param {number} decimals - Number of decimal places to show (default 1)
 * @returns {string} Formatted percentage
 */
export const formatPercentage = (value, decimals = 1) => {
  if (value === undefined || value === null) return '0';
  
  return parseFloat(value).toFixed(decimals);
};

/**
 * Shortens an address for display purposes
 * @param {string} address - The blockchain address to shorten
 * @returns {string} Shortened address (e.g., "0x1234...5678")
 */
export const shortenAddress = (address) => {
  if (!address) return '';
  if (address.length < 10) return address;
  
  return `${address.substring(0, 6)}...${address.substring(address.length - 4)}`;
};

/**
 * Converts a timestamp to a human-readable date format
 * @param {number} timestamp - The timestamp to convert (in milliseconds)
 * @returns {string} Formatted date string
 */
export const formatTimestamp = (timestamp) => {
  if (!timestamp) return '';
  
  // ICP and many blockchains use nanoseconds, convert to milliseconds
  const milliseconds = timestamp > 1e12 ? Math.floor(timestamp / 1e6) : timestamp;
  
  return new Date(milliseconds).toLocaleString();
};

/**
 * Calculates percentage change between two values
 * @param {number} currentValue - Current value
 * @param {number} previousValue - Previous value
 * @returns {number} Percentage change
 */
export const calculatePercentageChange = (currentValue, previousValue) => {
  if (!previousValue) return 0;
  return ((currentValue - previousValue) / previousValue) * 100;
};

export default {
  formatAmount,
  formatPercentage,
  shortenAddress,
  formatTimestamp,
  calculatePercentageChange
};
