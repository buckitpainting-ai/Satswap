// Debug script - paste this in browser console
console.log("=== NFT GRID DEBUG ===");

const grid = document.getElementById('nft-grid');
if (!grid) {
  console.log("❌ NFT grid element not found");
} else {
  console.log("✅ NFT grid element found");
  console.log("Current display style:", window.getComputedStyle(grid).display);
  console.log("Current overflow-x:", window.getComputedStyle(grid).overflowX);
  console.log("Inline style:", grid.style.cssText);
  console.log("Class list:", grid.classList.toString());
  console.log("Number of child elements:", grid.children.length);
  
  // Check if NFTs are loaded
  const nftCards = grid.querySelectorAll('.nft-card');
  console.log("Number of NFT cards:", nftCards.length);
  
  // Force flex layout
  grid.style.display = 'flex';
  grid.style.overflowX = 'auto';
  grid.style.gap = '16px';
  console.log("✅ Force applied flex layout");
}
