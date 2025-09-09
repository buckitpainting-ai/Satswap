import React, { useState, useRef, useEffect } from 'react';
import {
  StyleSheet,
  Text,
  View,
  TextInput,
  TouchableOpacity,
  StatusBar,
  SafeAreaView,
  Alert,
  Dimensions,
  ActivityIndicator,
  Platform
} from 'react-native';
import { WebView } from 'react-native-webview';
import AsyncStorage from '@react-native-async-storage/async-storage';

const { width, height } = Dimensions.get('window');

// Revolutionary TLDs that we support
const REVOLUTIONARY_TLDS = [
  '.btc', '.eth', '.sol', '.zen', '.dao', '.defi', '.nft', '.web3',
  '.crypto', '.chain', '.degen', '.based', '.moon', '.diamond', 
  '.rocket', '.ape', '.pepe', '.wojak', '.chad', '.sigma',
  '.alpha', '.beta', '.gamma', '.delta', '.omega', '.prime',
  '.nova', '.flux', '.pulse', '.wave', '.beam', '.spark'
];

// IC Canister endpoint
const IC_CANISTER_URL = 'https://vzfue-giaaa-aaaao-a4oya-cai.icp0.io';

export default function App() {
  const [url, setUrl] = useState('');
  const [currentUrl, setCurrentUrl] = useState(`${IC_CANISTER_URL}/`);
  const [loading, setLoading] = useState(false);
  const [history, setHistory] = useState([]);
  const webViewRef = useRef(null);

  useEffect(() => {
    loadHistory();
  }, []);

  const loadHistory = async () => {
    try {
      const savedHistory = await AsyncStorage.getItem('browsing_history');
      if (savedHistory) {
        setHistory(JSON.parse(savedHistory));
      }
    } catch (error) {
      console.log('Error loading history:', error);
    }
  };

  const saveToHistory = async (domain) => {
    try {
      const newHistory = [domain, ...history.filter(h => h !== domain)].slice(0, 50);
      setHistory(newHistory);
      await AsyncStorage.setItem('browsing_history', JSON.stringify(newHistory));
    } catch (error) {
      console.log('Error saving history:', error);
    }
  };

  const isRevolutionaryDomain = (domain) => {
    return REVOLUTIONARY_TLDS.some(tld => domain.includes(tld));
  };

  const navigateToUrl = (inputUrl) => {
    let targetUrl = inputUrl.trim();
    
    // Add protocol if missing
    if (!targetUrl.startsWith('http://') && !targetUrl.startsWith('https://')) {
      targetUrl = 'https://' + targetUrl;
    }

    // Extract domain for revolutionary domain check
    const domain = targetUrl.replace(/^https?:\/\//, '').split('/')[0];

    if (isRevolutionaryDomain(domain)) {
      // Route through IC canister for revolutionary domains
      const routedUrl = `${IC_CANISTER_URL}/?domain=${encodeURIComponent(domain)}`;
      setCurrentUrl(routedUrl);
      saveToHistory(domain);
      
      Alert.alert(
        '🚀 Revolutionary Domain Detected!',
        `Accessing ${domain} through decentralized Internet Computer infrastructure`,
        [{ text: 'Continue', style: 'default' }]
      );
    } else {
      // Regular domain - direct access
      setCurrentUrl(targetUrl);
    }
  };

  const handleSearch = () => {
    if (url.trim()) {
      navigateToUrl(url);
      setUrl('');
    }
  };

  const handleQuickAccess = (domain) => {
    setUrl(domain);
    navigateToUrl(domain);
  };

  const goBack = () => {
    if (webViewRef.current) {
      webViewRef.current.goBack();
    }
  };

  const goForward = () => {
    if (webViewRef.current) {
      webViewRef.current.goForward();
    }
  };

  const refresh = () => {
    if (webViewRef.current) {
      webViewRef.current.reload();
    }
  };

  return (
    <SafeAreaView style={styles.container}>
      <StatusBar barStyle="light-content" backgroundColor="#000000" />
      
      {/* Header */}
      <View style={styles.header}>
        <Text style={styles.headerTitle}>🚀 Revolutionary Internet</Text>
        <Text style={styles.headerSubtitle}>956+ Decentralized Domains</Text>
      </View>

      {/* URL Input */}
      <View style={styles.urlContainer}>
        <TextInput
          style={styles.urlInput}
          value={url}
          onChangeText={setUrl}
          placeholder="Enter domain (e.g., polyglot.btc, defi.eth, gaming.zen)"
          placeholderTextColor="#666666"
          onSubmitEditing={handleSearch}
          autoCapitalize="none"
          autoCorrect={false}
          keyboardType="url"
        />
        <TouchableOpacity style={styles.goButton} onPress={handleSearch}>
          <Text style={styles.goButtonText}>GO</Text>
        </TouchableOpacity>
      </View>

      {/* Navigation Controls */}
      <View style={styles.controls}>
        <TouchableOpacity style={styles.controlButton} onPress={goBack}>
          <Text style={styles.controlButtonText}>◀</Text>
        </TouchableOpacity>
        <TouchableOpacity style={styles.controlButton} onPress={goForward}>
          <Text style={styles.controlButtonText}>▶</Text>
        </TouchableOpacity>
        <TouchableOpacity style={styles.controlButton} onPress={refresh}>
          <Text style={styles.controlButtonText}>⟲</Text>
        </TouchableOpacity>
      </View>

      {/* Quick Access Buttons */}
      <View style={styles.quickAccess}>
        <TouchableOpacity 
          style={[styles.quickButton, styles.btcButton]} 
          onPress={() => handleQuickAccess('polyglot.btc')}
        >
          <Text style={styles.quickButtonText}>polyglot.btc</Text>
        </TouchableOpacity>
        <TouchableOpacity 
          style={[styles.quickButton, styles.ethButton]} 
          onPress={() => handleQuickAccess('defi.eth')}
        >
          <Text style={styles.quickButtonText}>defi.eth</Text>
        </TouchableOpacity>
        <TouchableOpacity 
          style={[styles.quickButton, styles.zenButton]} 
          onPress={() => handleQuickAccess('gaming.zen')}
        >
          <Text style={styles.quickButtonText}>gaming.zen</Text>
        </TouchableOpacity>
      </View>

      {/* WebView */}
      <View style={styles.webViewContainer}>
        <WebView
          ref={webViewRef}
          source={{ uri: currentUrl }}
          style={styles.webView}
          onLoadStart={() => setLoading(true)}
          onLoadEnd={() => setLoading(false)}
          javaScriptEnabled={true}
          domStorageEnabled={true}
          startInLoadingState={true}
          scalesPageToFit={true}
          allowsInlineMediaPlayback={true}
          mediaPlaybackRequiresUserAction={false}
          mixedContentMode="compatibility"
          onError={(error) => {
            console.log('WebView error:', error);
            Alert.alert('Navigation Error', 'Failed to load the requested page');
          }}
          renderLoading={() => (
            <View style={styles.loadingContainer}>
              <ActivityIndicator size="large" color="#FF6B35" />
              <Text style={styles.loadingText}>Loading Revolutionary Domain...</Text>
            </View>
          )}
        />
        
        {loading && (
          <View style={styles.loadingOverlay}>
            <ActivityIndicator size="large" color="#FF6B35" />
            <Text style={styles.loadingText}>🚀 Accessing Decentralized Domain...</Text>
          </View>
        )}
      </View>

      {/* Status Bar */}
      <View style={styles.statusBar}>
        <Text style={styles.statusText}>
          {isRevolutionaryDomain(currentUrl) ? '🚀 Revolutionary Domain Active' : '🌐 Regular Domain'}
        </Text>
      </View>
    </SafeAreaView>
  );
}

const styles = StyleSheet.create({
  container: {
    flex: 1,
    backgroundColor: '#000000',
  },
  header: {
    backgroundColor: '#1A1A1A',
    paddingHorizontal: 20,
    paddingVertical: 15,
    borderBottomWidth: 1,
    borderBottomColor: '#333333',
  },
  headerTitle: {
    fontSize: 18,
    fontWeight: 'bold',
    color: '#FFFFFF',
    textAlign: 'center',
  },
  headerSubtitle: {
    fontSize: 12,
    color: '#FF6B35',
    textAlign: 'center',
    marginTop: 2,
  },
  urlContainer: {
    flexDirection: 'row',
    backgroundColor: '#1A1A1A',
    paddingHorizontal: 15,
    paddingVertical: 10,
    borderBottomWidth: 1,
    borderBottomColor: '#333333',
  },
  urlInput: {
    flex: 1,
    backgroundColor: '#333333',
    color: '#FFFFFF',
    paddingHorizontal: 15,
    paddingVertical: 12,
    borderRadius: 25,
    fontSize: 14,
    marginRight: 10,
  },
  goButton: {
    backgroundColor: '#FF6B35',
    paddingHorizontal: 20,
    paddingVertical: 12,
    borderRadius: 25,
    justifyContent: 'center',
  },
  goButtonText: {
    color: '#FFFFFF',
    fontWeight: 'bold',
    fontSize: 14,
  },
  controls: {
    flexDirection: 'row',
    backgroundColor: '#1A1A1A',
    paddingHorizontal: 15,
    paddingVertical: 8,
    borderBottomWidth: 1,
    borderBottomColor: '#333333',
    justifyContent: 'center',
  },
  controlButton: {
    backgroundColor: '#333333',
    width: 40,
    height: 40,
    borderRadius: 20,
    justifyContent: 'center',
    alignItems: 'center',
    marginHorizontal: 8,
  },
  controlButtonText: {
    color: '#FFFFFF',
    fontSize: 16,
    fontWeight: 'bold',
  },
  quickAccess: {
    flexDirection: 'row',
    backgroundColor: '#1A1A1A',
    paddingHorizontal: 10,
    paddingVertical: 8,
    borderBottomWidth: 1,
    borderBottomColor: '#333333',
  },
  quickButton: {
    flex: 1,
    paddingVertical: 8,
    paddingHorizontal: 8,
    borderRadius: 15,
    marginHorizontal: 3,
    justifyContent: 'center',
    alignItems: 'center',
  },
  btcButton: {
    backgroundColor: '#F7931A',
  },
  ethButton: {
    backgroundColor: '#627EEA',
  },
  zenButton: {
    backgroundColor: '#9B59B6',
  },
  quickButtonText: {
    color: '#FFFFFF',
    fontSize: 11,
    fontWeight: 'bold',
  },
  webViewContainer: {
    flex: 1,
    position: 'relative',
  },
  webView: {
    flex: 1,
  },
  loadingContainer: {
    position: 'absolute',
    top: 0,
    left: 0,
    right: 0,
    bottom: 0,
    backgroundColor: '#000000',
    justifyContent: 'center',
    alignItems: 'center',
  },
  loadingOverlay: {
    position: 'absolute',
    top: '45%',
    left: 0,
    right: 0,
    alignItems: 'center',
    backgroundColor: 'rgba(0,0,0,0.8)',
    paddingVertical: 20,
    borderRadius: 10,
    marginHorizontal: 50,
  },
  loadingText: {
    color: '#FF6B35',
    fontSize: 14,
    marginTop: 10,
    textAlign: 'center',
  },
  statusBar: {
    backgroundColor: '#1A1A1A',
    paddingHorizontal: 20,
    paddingVertical: 8,
    borderTopWidth: 1,
    borderTopColor: '#333333',
  },
  statusText: {
    color: '#FF6B35',
    fontSize: 12,
    textAlign: 'center',
    fontWeight: '500',
  },
});
