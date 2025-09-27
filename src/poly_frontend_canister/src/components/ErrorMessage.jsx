import React from 'react';
import { Box, Alert, AlertTitle, Button } from '@mui/material';
import { Refresh as RefreshIcon } from '@mui/icons-material';

/**
 * Error message component for displaying API errors
 * 
 * @param {Object} props - Component props
 * @param {Error} props.error - Error object
 * @param {Function} props.onRetry - Optional callback function for retry action
 * @returns {React.ReactElement} Error message component
 */
const ErrorMessage = ({ error, onRetry }) => {
  return (
    <Box 
      sx={{
        display: 'flex',
        flexDirection: 'column',
        alignItems: 'center',
        justifyContent: 'center',
        p: 3,
        maxWidth: 600,
        mx: 'auto',
        mt: 4
      }}
    >
      <Alert 
        severity="error"
        variant="outlined"
        sx={{ width: '100%', mb: 2 }}
      >
        <AlertTitle>Error Loading Data</AlertTitle>
        {error?.message || 'An unknown error occurred while fetching data.'}
      </Alert>
      
      {onRetry && (
        <Button
          variant="contained"
          color="primary"
          startIcon={<RefreshIcon />}
          onClick={onRetry}
          sx={{ mt: 2 }}
        >
          Try Again
        </Button>
      )}
    </Box>
  );
};

export default ErrorMessage;
