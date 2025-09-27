import React, { useRef, useEffect, useState } from 'react';
import { Box, Typography, useTheme } from '@mui/material';
import * as d3 from 'd3';

/**
 * A network graph visualization component for displaying cross-chain liquidity connections
 * 
 * @param {Object} props - Component props
 * @param {Array} props.nodes - Array of node objects with id, name, value, and type properties
 * @param {Array} props.links - Array of link objects with source, target, and value properties
 * @param {number} props.width - Width of the graph (default: 800)
 * @param {number} props.height - Height of the graph (default: 600)
 * @returns {React.ReactElement} Network graph component
 */
const NetworkGraph = ({ 
  nodes = [], 
  links = [], 
  width = 800, 
  height = 600 
}) => {
  const svgRef = useRef();
  const theme = useTheme();
  const [hoveredNode, setHoveredNode] = useState(null);
  
  // Color scheme for different node types
  const colorMap = {
    chain: theme.palette.primary.main,
    token: theme.palette.secondary.main,
    bridge: theme.palette.success.main,
    pool: theme.palette.info.main,
    default: theme.palette.grey[500]
  };
  
  useEffect(() => {
    if (!nodes.length || !links.length) return;
    
    // Clear any existing SVG content
    d3.select(svgRef.current).selectAll("*").remove();
    
    // Create the SVG container
    const svg = d3.select(svgRef.current)
      .attr('width', width)
      .attr('height', height)
      .append('g');
      
    // Add zoom functionality
    const zoom = d3.zoom()
      .scaleExtent([0.5, 5])
      .on('zoom', (event) => {
        svg.attr('transform', event.transform);
      });
      
    d3.select(svgRef.current).call(zoom);
      
    // Create a force simulation
    const simulation = d3.forceSimulation(nodes)
      .force('link', d3.forceLink(links).id(d => d.id).distance(100))
      .force('charge', d3.forceManyBody().strength(-300))
      .force('center', d3.forceCenter(width / 2, height / 2))
      .force('collision', d3.forceCollide().radius(d => Math.sqrt(d.value) + 10));
      
    // Create the links
    const link = svg.append('g')
      .selectAll('line')
      .data(links)
      .enter()
      .append('line')
      .attr('stroke', theme.palette.grey[400])
      .attr('stroke-opacity', 0.6)
      .attr('stroke-width', d => Math.sqrt(d.value) / 10);
      
    // Create the nodes
    const node = svg.append('g')
      .selectAll('circle')
      .data(nodes)
      .enter()
      .append('circle')
      .attr('r', d => 5 + Math.sqrt(d.value) / 5)
      .attr('fill', d => colorMap[d.type] || colorMap.default)
      .call(d3.drag()
        .on('start', dragstarted)
        .on('drag', dragged)
        .on('end', dragended))
      .on('mouseover', (event, d) => {
        setHoveredNode(d);
        d3.select(event.currentTarget).attr('stroke', '#fff').attr('stroke-width', 2);
      })
      .on('mouseout', (event) => {
        setHoveredNode(null);
        d3.select(event.currentTarget).attr('stroke', null);
      });
      
    // Add node labels
    const label = svg.append('g')
      .selectAll('text')
      .data(nodes)
      .enter()
      .append('text')
      .text(d => d.name)
      .attr('font-size', 10)
      .attr('dx', d => 10 + Math.sqrt(d.value) / 5)
      .attr('dy', 4)
      .style('pointer-events', 'none')
      .style('fill', theme.palette.text.primary);
      
    // Update positions on simulation tick
    simulation.on('tick', () => {
      link
        .attr('x1', d => d.source.x)
        .attr('y1', d => d.source.y)
        .attr('x2', d => d.target.x)
        .attr('y2', d => d.target.y);
        
      node
        .attr('cx', d => d.x)
        .attr('cy', d => d.y);
        
      label
        .attr('x', d => d.x)
        .attr('y', d => d.y);
    });
    
    // Drag functions
    function dragstarted(event) {
      if (!event.active) simulation.alphaTarget(0.3).restart();
      event.subject.fx = event.subject.x;
      event.subject.fy = event.subject.y;
    }
    
    function dragged(event) {
      event.subject.fx = event.x;
      event.subject.fy = event.y;
    }
    
    function dragended(event) {
      if (!event.active) simulation.alphaTarget(0);
      event.subject.fx = null;
      event.subject.fy = null;
    }
    
    // Cleanup
    return () => {
      simulation.stop();
    };
  }, [nodes, links, width, height, theme]);
  
  return (
    <Box sx={{ position: 'relative' }}>
      <svg ref={svgRef} width={width} height={height}></svg>
      
      {/* Tooltip for hovered node */}
      {hoveredNode && (
        <Box
          sx={{
            position: 'absolute',
            top: 10,
            right: 10,
            backgroundColor: 'background.paper',
            border: `1px solid ${theme.palette.divider}`,
            borderRadius: 1,
            padding: 2,
            boxShadow: 3,
            zIndex: 1000,
            maxWidth: 250
          }}
        >
          <Typography variant="subtitle1">{hoveredNode.name}</Typography>
          <Typography variant="body2" color="textSecondary">Type: {hoveredNode.type}</Typography>
          {hoveredNode.type === 'chain' && (
            <>
              <Typography variant="body2">TVL: ${hoveredNode.value.toLocaleString()}</Typography>
              <Typography variant="body2">Connected Bridges: {hoveredNode.connections || 0}</Typography>
            </>
          )}
          {hoveredNode.type === 'token' && (
            <>
              <Typography variant="body2">Liquidity: ${hoveredNode.value.toLocaleString()}</Typography>
              <Typography variant="body2">Chains: {hoveredNode.chains?.join(', ') || 'Unknown'}</Typography>
            </>
          )}
          {hoveredNode.type === 'bridge' && (
            <>
              <Typography variant="body2">TVL: ${hoveredNode.value.toLocaleString()}</Typography>
              <Typography variant="body2">Route: {hoveredNode.route || 'Unknown'}</Typography>
              <Typography variant="body2">Health Score: {hoveredNode.healthScore || 'Unknown'}</Typography>
            </>
          )}
        </Box>
      )}
      
      {/* Legend */}
      <Box
        sx={{
          position: 'absolute',
          bottom: 10,
          left: 10,
          backgroundColor: 'background.paper',
          border: `1px solid ${theme.palette.divider}`,
          borderRadius: 1,
          padding: 1,
          boxShadow: 1
        }}
      >
        <Typography variant="caption" sx={{ fontWeight: 'bold' }}>Legend</Typography>
        <Box sx={{ display: 'flex', alignItems: 'center', mt: 0.5 }}>
          <Box sx={{ width: 10, height: 10, borderRadius: '50%', backgroundColor: colorMap.chain, mr: 1 }} />
          <Typography variant="caption">Blockchain</Typography>
        </Box>
        <Box sx={{ display: 'flex', alignItems: 'center', mt: 0.5 }}>
          <Box sx={{ width: 10, height: 10, borderRadius: '50%', backgroundColor: colorMap.token, mr: 1 }} />
          <Typography variant="caption">Token</Typography>
        </Box>
        <Box sx={{ display: 'flex', alignItems: 'center', mt: 0.5 }}>
          <Box sx={{ width: 10, height: 10, borderRadius: '50%', backgroundColor: colorMap.bridge, mr: 1 }} />
          <Typography variant="caption">Bridge</Typography>
        </Box>
        <Box sx={{ display: 'flex', alignItems: 'center', mt: 0.5 }}>
          <Box sx={{ width: 10, height: 10, borderRadius: '50%', backgroundColor: colorMap.pool, mr: 1 }} />
          <Typography variant="caption">Liquidity Pool</Typography>
        </Box>
      </Box>
    </Box>
  );
};

export default NetworkGraph;
