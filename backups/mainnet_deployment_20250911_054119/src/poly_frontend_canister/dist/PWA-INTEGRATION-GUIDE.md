# ZenSwap & ZenWallet PWA Integration Guide

## 🚀 Quick Start

### Option 1: Downloadable PWA Apps
Both ZenSwap and ZenWallet are now available as Progressive Web Apps (PWAs) that can be installed on:
- Desktop computers (Windows, macOS, Linux)
- Mobile devices (iOS, Android)
- Tablets
- As shortcuts on websites

#### Installation Links:
- **ZenSwap**: Visit `/zenswap-standalone.html` and click "Install"
- **ZenWallet**: Visit `/zenwallet-standalone.html` and click "Install"

### Option 2: Embeddable Widgets
Integrate ZenSwap functionality directly into your website or business application.

## 📱 PWA Features

### ZenSwap PWA
- **Offline Trading**: Continue viewing portfolios and preparing trades offline
- **Background Sync**: Pending transactions sync when connection returns
- **Push Notifications**: Price alerts, trade confirmations, market updates
- **Native App Feel**: Full-screen experience with custom navigation
- **Multi-Chain Support**: 8 blockchains, 14 DEX integrations

### ZenWallet PWA
- **Secure Offline Access**: View balances and prepare transactions offline
- **Biometric Security**: Face ID, Touch ID, fingerprint authentication (where supported)
- **Background Updates**: Balance updates and transaction monitoring
- **Multi-Chain Portfolio**: Unified view across all supported chains
- **DeFi Integration**: Direct access to ZenSwap and other DeFi protocols

## 🔧 Integration Options

### 1. Direct PWA Installation

#### For Users:
1. Visit the PWA URL
2. Look for the install prompt or "Add to Home Screen" option
3. Click "Install" to add the app to your device

#### For Businesses:
```html
<!-- Add to your website -->
<a href="/zenswap-standalone.html" target="_blank">
  Open ZenSwap PWA
</a>

<a href="/zenwallet-standalone.html" target="_blank">
  Open ZenWallet PWA
</a>
```

### 2. Widget Embedding

#### Basic Embed:
```html
<!-- Embed ZenSwap widget in your website -->
<iframe 
  src="/zenswap-widget.html" 
  width="400" 
  height="600" 
  frameborder="0"
  style="border-radius: 16px; box-shadow: 0 8px 32px rgba(0,0,0,0.2);">
</iframe>
```

#### Advanced Integration:
```html
<!DOCTYPE html>
<html>
<head>
  <title>Your Business - With ZenSwap Integration</title>
</head>
<body>
  <!-- Your website content -->
  <div id="trading-widget-container"></div>
  
  <!-- Load ZenSwap widget -->
  <script>
    const widgetContainer = document.getElementById('trading-widget-container');
    
    // Method 1: iframe embed
    widgetContainer.innerHTML = `
      <iframe 
        src="/zenswap-widget.html" 
        width="100%" 
        height="600"
        style="border: none; border-radius: 16px; max-width: 400px;">
      </iframe>
    `;
    
    // Method 2: Direct integration (requires hosting the widget files)
    // widgetContainer.innerHTML = '<!-- ZenSwap widget HTML content -->';
  </script>
</body>
</html>
```

### 3. Business Dashboard Integration

```html
<!-- Example: Integrate into business dashboard -->
<div class="dashboard-grid">
  <div class="dashboard-card">
    <h3>Portfolio Overview</h3>
    <iframe src="/zenwallet-standalone.html" width="100%" height="400"></iframe>
  </div>
  
  <div class="dashboard-card">
    <h3>Quick Trading</h3>
    <iframe src="/zenswap-widget.html" width="100%" height="400"></iframe>
  </div>
</div>
```

## 🎨 Customization Options

### Widget Styling
```css
/* Customize widget appearance */
.zenswap-widget {
  --primary-color: #your-brand-color;
  --background-color: #your-background;
  --border-radius: 12px;
}
```

### PWA Theming
```html
<!-- Add to your PWA manifest -->
{
  "theme_color": "#your-brand-color",
  "background_color": "#your-background",
  "display": "standalone"
}
```

## 🔒 Security Features

### Built-in Security:
- **Content Security Policy**: Prevents XSS attacks
- **HTTPS Required**: All PWA features require secure connections
- **Wallet Isolation**: Each wallet runs in isolated context
- **Auto-lock**: Wallets auto-lock after inactivity
- **Biometric Auth**: Support for device biometrics

### For Businesses:
```html
<!-- Recommend HTTPS for all integrations -->
<iframe 
  src="https://yoursite.com/zenswap-widget.html"
  sandbox="allow-scripts allow-same-origin allow-forms"
  loading="lazy">
</iframe>
```

## 📊 Analytics Integration

### Track Widget Usage:
```javascript
// Monitor widget interactions
window.addEventListener('message', (event) => {
  if (event.data.type === 'zenswap-event') {
    // Track in your analytics
    analytics.track(event.data.event, event.data.properties);
  }
});
```

### PWA Analytics:
```javascript
// Track PWA installations
window.addEventListener('appinstalled', (e) => {
  analytics.track('pwa_installed', {
    app: 'zenswap',
    timestamp: new Date().toISOString()
  });
});
```

## 🚀 Deployment Checklist

### For PWA Deployment:
- [ ] HTTPS enabled
- [ ] Service worker registered
- [ ] Manifest files configured
- [ ] Icons generated (192x192, 512x512)
- [ ] Meta tags added
- [ ] Install prompts tested

### For Widget Integration:
- [ ] iframe sandbox permissions set
- [ ] CSP headers configured
- [ ] Widget dimensions responsive
- [ ] Loading states handled
- [ ] Error boundaries implemented

## 📱 Platform Support

### Desktop:
- ✅ Chrome, Edge, Opera (full PWA support)
- ✅ Firefox (limited PWA support)
- ✅ Safari (basic PWA support)

### Mobile:
- ✅ Chrome Android (full PWA support)
- ✅ Safari iOS (PWA support with limitations)
- ✅ Samsung Internet (full PWA support)
- ✅ Opera Mobile (full PWA support)

### Widget Compatibility:
- ✅ All modern browsers
- ✅ Mobile responsive
- ✅ iframe and direct embedding

## 🔗 Useful Links

- **ZenSwap PWA**: `/zenswap-standalone.html`
- **ZenWallet PWA**: `/zenwallet-standalone.html`
- **Trading Widget**: `/zenswap-widget.html`
- **Full Trading App**: `/trading.html`
- **Documentation**: `/docs/`

## 💡 Use Cases

### For Businesses:
1. **Financial Dashboards**: Embed trading widgets in FinTech apps
2. **E-commerce**: Add crypto payment options with wallet integration
3. **Investment Platforms**: Provide DeFi trading capabilities
4. **Educational**: Integrate for blockchain/DeFi learning platforms

### For Users:
1. **Desktop Trading**: Install as native desktop application
2. **Mobile Trading**: Add to phone home screen as native app
3. **Tablet Portfolio**: Full-screen portfolio management
4. **Quick Access**: Fast trading from any device

## 🆘 Support

### Common Issues:
- **PWA won't install**: Ensure HTTPS and valid manifest
- **Widget not loading**: Check CSP and iframe permissions
- **Offline not working**: Verify service worker registration

### Contact:
- Documentation: `/docs/`
- Issues: Check browser console for errors
- Integration Support: Contact via your preferred channel

---

**Ready to integrate?** Start with the widget embed for quick testing, then move to PWA deployment for the full native app experience! 🚀
