export const idlFactory = ({ IDL }) => {
  const Result = IDL.Variant({ 'ok' : IDL.Text, 'err' : IDL.Text });
  const DomainProcessingRequest = IDL.Record({
    'voiceData' : IDL.Opt(IDL.Text),
    'context' : IDL.Text,
    'language' : IDL.Opt(IDL.Text),
    'useAI' : IDL.Bool,
    'input' : IDL.Text,
  });
  const SmartDomainResult = IDL.Record({
    'tld' : IDL.Text,
    'suggestions' : IDL.Vec(IDL.Text),
    'domain' : IDL.Text,
    'source' : IDL.Text,
    'processingTimeMs' : IDL.Nat,
    'confidence' : IDL.Float64,
  });
  const Result_6 = IDL.Variant({
    'ok' : IDL.Record({
      'websiteId' : IDL.Text,
      'domainResult' : SmartDomainResult,
    }),
    'err' : IDL.Text,
  });
  const SubscriptionInfo = IDL.Record({
    'status' : IDL.Text,
    'nextBillingDate' : IDL.Int,
    'expiresAt' : IDL.Int,
    'plan' : IDL.Text,
    'lastPaymentTx' : IDL.Opt(IDL.Text),
    'autoRenew' : IDL.Bool,
  });
  const Result_5 = IDL.Variant({ 'ok' : SubscriptionInfo, 'err' : IDL.Text });
  const Template = IDL.Record({
    'id' : IDL.Text,
    'js' : IDL.Text,
    'css' : IDL.Text,
    'thumbnail' : IDL.Text,
    'isPremium' : IDL.Bool,
    'html' : IDL.Text,
    'name' : IDL.Text,
    'category' : IDL.Text,
    'web3Features' : IDL.Vec(IDL.Text),
  });
  const UserPreferences = IDL.Record({
    'preferredLanguage' : IDL.Text,
    'aiConfidenceThreshold' : IDL.Float64,
    'voiceInputEnabled' : IDL.Bool,
    'fallbackBehavior' : IDL.Text,
    'enableAI' : IDL.Bool,
  });
  const Result_4 = IDL.Variant({ 'ok' : UserPreferences, 'err' : IDL.Text });
  const Asset = IDL.Record({
    'id' : IDL.Text,
    'contentType' : IDL.Text,
    'data' : IDL.Vec(IDL.Nat8),
    'size' : IDL.Nat,
    'filename' : IDL.Text,
  });
  const WebsiteContent = IDL.Record({
    'js' : IDL.Text,
    'css' : IDL.Text,
    'html' : IDL.Text,
    'assets' : IDL.Vec(Asset),
  });
  const WebsiteSettings = IDL.Record({
    'seoTitle' : IDL.Text,
    'favicon' : IDL.Text,
    'customCode' : IDL.Text,
    'seoDescription' : IDL.Text,
  });
  const PerformanceStats = IDL.Record({
    'bandwidth24hMB' : IDL.Nat,
    'lastAccessed' : IDL.Int,
    'cyclesConsumed' : IDL.Nat,
    'peakConcurrentUsers' : IDL.Nat,
    'uptimePercentage' : IDL.Float64,
    'averageResponseTimeMs' : IDL.Nat,
    'requests24h' : IDL.Nat,
  });
  const VPSFeature = IDL.Variant({
    'SSLCertificate' : IDL.Null,
    'PrioritySupport' : IDL.Null,
    'DatabaseStorage' : IDL.Null,
    'StaticHosting' : IDL.Null,
    'BackupStorage' : IDL.Null,
    'APIHosting' : IDL.Null,
    'WhiteLabel' : IDL.Null,
    'RealTimeAnalytics' : IDL.Null,
    'CustomDomain' : IDL.Null,
    'GlobalCDN' : IDL.Null,
  });
  const VPSPlan = IDL.Variant({
    'Starter' : IDL.Null,
    'Enterprise' : IDL.Null,
    'Professional' : IDL.Null,
  });
  const ICVPSConfig = IDL.Record({
    'features' : IDL.Vec(VPSFeature),
    'customDomainEnabled' : IDL.Bool,
    'corsEnabled' : IDL.Bool,
    'cyclesPerSecond' : IDL.Nat,
    'cacheEnabled' : IDL.Bool,
    'plan' : VPSPlan,
    'databaseEnabled' : IDL.Bool,
    'bandwidthGB' : IDL.Nat,
    'storageMB' : IDL.Nat,
    'memoryMB' : IDL.Nat,
    'apiHostingEnabled' : IDL.Bool,
    'cdnEnabled' : IDL.Bool,
    'httpsOnly' : IDL.Bool,
    'compressionEnabled' : IDL.Bool,
    'rateLimitRPS' : IDL.Opt(IDL.Nat),
  });
  const Website = IDL.Record({
    'id' : IDL.Text,
    'content' : WebsiteContent,
    'isPublished' : IDL.Bool,
    'domain' : IDL.Text,
    'subscription' : SubscriptionInfo,
    'owner' : IDL.Principal,
    'createdAt' : IDL.Int,
    'updatedAt' : IDL.Int,
    'settings' : WebsiteSettings,
    'performance' : PerformanceStats,
    'template' : IDL.Text,
    'vpsConfig' : ICVPSConfig,
  });
  const Result_3 = IDL.Variant({ 'ok' : Website, 'err' : IDL.Text });
  const Result_2 = IDL.Variant({
    'ok' : IDL.Record({
      'vpsId' : IDL.Text,
      'price' : IDL.Nat,
      'transactionId' : IDL.Text,
    }),
    'err' : IDL.Text,
  });
  const Result_1 = IDL.Variant({ 'ok' : IDL.Bool, 'err' : IDL.Text });
  return IDL.Service({
    'checkAIAvailability' : IDL.Func([], [IDL.Bool], []),
    'createWebsite' : IDL.Func([IDL.Text, IDL.Text], [Result], []),
    'createWebsiteWithSmartDomain' : IDL.Func(
        [IDL.Text, DomainProcessingRequest],
        [Result_6],
        [],
      ),
    'getSubscriptionStatus' : IDL.Func([], [Result_5], []),
    'getTemplates' : IDL.Func([], [IDL.Vec(Template)], []),
    'getUserPreferences' : IDL.Func([], [Result_4], []),
    'getUserWebsites' : IDL.Func([], [IDL.Vec(Website)], []),
    'getWebsite' : IDL.Func([IDL.Text], [Result_3], []),
    'http_request' : IDL.Func(
        [
          IDL.Record({
            'url' : IDL.Text,
            'method' : IDL.Text,
            'body' : IDL.Vec(IDL.Nat8),
            'headers' : IDL.Vec(IDL.Tuple(IDL.Text, IDL.Text)),
          }),
        ],
        [
          IDL.Record({
            'body' : IDL.Vec(IDL.Nat8),
            'headers' : IDL.Vec(IDL.Tuple(IDL.Text, IDL.Text)),
            'streaming_strategy' : IDL.Opt(
              IDL.Record({ 'callback' : IDL.Func([], [], []) })
            ),
            'status_code' : IDL.Nat16,
          }),
        ],
        [],
      ),
    'publishWebsite' : IDL.Func([IDL.Text], [Result], []),
    'purchaseICVPS' : IDL.Func([IDL.Text, IDL.Text, IDL.Text], [Result_2], []),
    'purchaseSubscription' : IDL.Func([IDL.Text, IDL.Text], [Result], []),
    'setUserPreferences' : IDL.Func([UserPreferences], [Result_1], []),
    'updateWebsite' : IDL.Func([IDL.Text, WebsiteContent], [Result_1], []),
    'uploadAsset' : IDL.Func(
        [IDL.Text, IDL.Text, IDL.Text, IDL.Vec(IDL.Nat8)],
        [Result],
        [],
      ),
  });
};
export const init = ({ IDL }) => { return []; };
