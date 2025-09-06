export const idlFactory = ({ IDL }) => {
  const Result = IDL.Variant({ 'ok' : IDL.Text, 'err' : IDL.Text });
  const SubscriptionInfo = IDL.Record({
    'status' : IDL.Text,
    'nextBillingDate' : IDL.Int,
    'expiresAt' : IDL.Int,
    'plan' : IDL.Text,
    'lastPaymentTx' : IDL.Opt(IDL.Text),
    'autoRenew' : IDL.Bool,
  });
  const Result_3 = IDL.Variant({ 'ok' : SubscriptionInfo, 'err' : IDL.Text });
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
    'template' : IDL.Text,
  });
  const Result_2 = IDL.Variant({ 'ok' : Website, 'err' : IDL.Text });
  const Result_1 = IDL.Variant({ 'ok' : IDL.Bool, 'err' : IDL.Text });
  return IDL.Service({
    'createWebsite' : IDL.Func([IDL.Text, IDL.Text], [Result], []),
    'getSubscriptionStatus' : IDL.Func([], [Result_3], []),
    'getTemplates' : IDL.Func([], [IDL.Vec(Template)], []),
    'getUserWebsites' : IDL.Func([], [IDL.Vec(Website)], []),
    'getWebsite' : IDL.Func([IDL.Text], [Result_2], []),
    'publishWebsite' : IDL.Func([IDL.Text], [Result], []),
    'purchaseSubscription' : IDL.Func([IDL.Text], [Result], []),
    'updateWebsite' : IDL.Func([IDL.Text, WebsiteContent], [Result_1], []),
    'uploadAsset' : IDL.Func(
        [IDL.Text, IDL.Text, IDL.Text, IDL.Vec(IDL.Nat8)],
        [Result],
        [],
      ),
  });
};
export const init = ({ IDL }) => { return []; };
