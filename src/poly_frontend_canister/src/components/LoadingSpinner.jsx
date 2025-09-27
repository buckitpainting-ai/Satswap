import React from 'react';
import { Box, CircularProgress, Typography } from '@mui/material';

/**
 * A simple loading spinner component with optional message
 * 
 * @param {Object} props - Component props
 * @param {string} props.message - Optional message to display below spinner
 * @returns {React.ReactElement} Loading spinner component
 */
const LoadingSpinner = ({ message = 'Loading...' }) => {
  return (
    <Box 
      sx={{
        display: 'flex',
        flexDirection: 'column',
        alignItems: 'center',
        justifyContent: 'center',
        height: '50vh'
      }}
    >
      <CircularProgress size={60} />
      {message && (
        <Typography 
          variant="body1" 
          color="text.secondary"
          sx={{ mt: 3 }}
        >
          {message}
        </Typography>
      )}
    </Box>
  );
};

export default LoadingSpinner;
