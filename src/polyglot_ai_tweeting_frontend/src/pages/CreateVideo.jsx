import React, { useState, useEffect, useCallback } from 'react';
import { useNavigate } from 'react-router-dom';
import { getActor } from '../declarations/index.js';
import { useAuth } from '../context/AuthContext.jsx';
import CharacterCard from '../components/CharacterCard.jsx';
import LanguageSelector from '../components/LanguageSelector.jsx';
import PostingModeSelector from '../components/PostingModeSelector.jsx';
import PaymentModal from '../components/PaymentModal.jsx';
import BuyCreditsModal from '../components/BuyCreditsModal.jsx';
import './CreateVideo.css';

const STEPS = ['Choose Character', 'Compose Message', 'Review & Pay'];

const CHAR_TYPE_FILTERS = [
  { key: 'all',           label: 'All' },
  { key: 'Cartoon',       label: '🎨 Cartoon' },
  { key: 'Animal',        label: '🐾 Animal' },
  { key: 'Fantasy',       label: '✨ Fantasy' },
  { key: 'HistoricalStyle',label: '🏛 Historical' },
  { key: 'UserUploaded',  label: '📷 Custom' },
];

export default function CreateVideo() {
  const navigate  = useNavigate();
  const { isConnected, setShowModal } = useAuth();

  // Credit cost helper: Basic=1, Standard=2, Premium=3; +1 for own account
  const TIER_CREDITS = { Basic: 1, Standard: 2, Premium: 3 };
  const calcCreditCost = (char, mode) => {
    if (!char) return 0;
    const tier = Object.keys(char.pricingTier)[0];
    return (TIER_CREDITS[tier] ?? 1) + (mode === 'own' ? 1 : 0);
  };

  // Step state
  const [step, setStep] = useState(0);

  // Step 1 — character
  const [characters, setCharacters]     = useState([]);
  const [charsLoading, setCharsLoading] = useState(true);
  const [charsError, setCharsError]     = useState('');
  const [typeFilter, setTypeFilter]     = useState('all');
  const [selectedChar, setSelectedChar] = useState(null);

  // Custom character creation (for UserUploaded filter)
  const [customAvatarUrl,   setCustomAvatarUrl]   = useState('');
  const [customName,        setCustomName]         = useState('');
  const [customDesc,        setCustomDesc]         = useState('');
  const [customThumbUrl,    setCustomThumbUrl]     = useState('');  
  const [customFile,        setCustomFile]         = useState(null);       // File from device
  const [customFilePreview, setCustomFilePreview]  = useState(null);       // data URL for preview
  const [customUploading,   setCustomUploading]    = useState(false);
  const [customSaving,      setCustomSaving]       = useState(false);
  const [customSaveError,   setCustomSaveError]    = useState('');
  const [customSaveOk,      setCustomSaveOk]       = useState(false);

  // Credits
  const [creditBalance,  setCreditBalance]  = useState(0);
  const [showBuyCredits, setShowBuyCredits] = useState(false);

  // Compress + resize image using Canvas, return base64 JPEG string
  const _compressImage = (file) => new Promise((resolve, reject) => {
    const img = new Image();
    const url = URL.createObjectURL(file);
    img.onload = () => {
      URL.revokeObjectURL(url);
      const MAX = 512;
      let w = img.width, h = img.height;
      if (w > MAX || h > MAX) {
        if (w > h) { h = Math.round(h * MAX / w); w = MAX; }
        else       { w = Math.round(w * MAX / h); h = MAX; }
      }
      const canvas = document.createElement('canvas');
      canvas.width = w; canvas.height = h;
      canvas.getContext('2d').drawImage(img, 0, 0, w, h);
      resolve(canvas.toDataURL('image/jpeg', 0.82));
    };
    img.onerror = reject;
    img.src = url;
  });

  const handleFileSelect = useCallback(async (e) => {
    const file = e.target.files?.[0];
    if (!file) return;
    setCustomSaveError('');
    setCustomFile(file);
    try {
      const preview = await _compressImage(file);
      setCustomFilePreview(preview);
      // Auto-fill name from filename if empty
      if (!customName) setCustomName(file.name.replace(/\.[^.]+$/, '').replace(/[-_]/g, ' '));
    } catch {
      setCustomSaveError('Could not read image. Try a JPEG or PNG file.');
    }
  }, [customName]);

  const handleCreateCustomChar = useCallback(async () => {
    if (!isConnected) { setShowModal(true); return; }
    if (!customName.trim()) { setCustomSaveError('Name is required.'); return; }

    // If a file was picked, upload it first to get a URL
    let avatarUrl = customAvatarUrl.trim();
    if (customFilePreview) {
      setCustomUploading(true);
      try {
        const actor = getActor();
        // Convert base64 data URL to byte array
        const base64 = customFilePreview.split(',')[1];
        const binary = atob(base64);
        const bytes = Array.from({ length: binary.length }, (_, i) => binary.charCodeAt(i));
        const result = await actor.storeUserAvatarBlob(bytes, 'image/jpeg');
        if (result.err !== undefined) throw new Error(result.err);
        avatarUrl = result.ok;
      } catch (e) {
        setCustomSaveError('Image upload failed: ' + (e?.message || 'unknown error'));
        setCustomUploading(false);
        return;
      } finally {
        setCustomUploading(false);
      }
    }

    if (!avatarUrl.startsWith('https://')) { setCustomSaveError('Avatar URL must start with https://'); return; }
    setCustomSaving(true);
    setCustomSaveError('');
    try {
      const actor  = getActor();
      const result = await actor.registerUserCharacter(
        customName.trim(),
        customDesc.trim(),
        avatarUrl,
        customThumbUrl.trim() || avatarUrl,
      );
      if (result.ok !== undefined) {
        setCustomSaveOk(true);
        // Reload characters and switch to the newly created one
        const chars = await getActor().getCharacters();
        setCharacters(chars);
        const newChar = chars.find((c) => c.id === result.ok);
        if (newChar) setSelectedChar(newChar);
        setCustomName(''); setCustomAvatarUrl(''); setCustomDesc('');
        setCustomThumbUrl(''); setCustomFile(null); setCustomFilePreview(null);
        setTimeout(() => setCustomSaveOk(false), 4000);
      } else {
        setCustomSaveError(result.err || 'Failed to create character.');
      }
    } catch (e) {
      setCustomSaveError(e?.message || 'Unexpected error.');
    } finally {
      setCustomSaving(false);
    }
  }, [isConnected, setShowModal, customName, customDesc, customAvatarUrl, customThumbUrl, customFilePreview]);

  // Step 2 — compose
  const [message, setMessage]         = useState('');
  const [language, setLanguage]       = useState('en');
  const [postingMode, setPostingMode] = useState('service');

  // Payment modal
  const [showPayment, setShowPayment] = useState(false);
  const [submitting, setSubmitting]   = useState(false);
  const [submitError, setSubmitError] = useState('');

  // Load characters
  useEffect(() => {
    (async () => {
      try {
        const actor = getActor();
        const chars = await actor.getCharacters();
        setCharacters(chars);
      } catch (e) {
        console.error('getCharacters failed:', e);
        setCharsError(`Failed to load characters: ${e?.message || e}. Please refresh.`);
      } finally {
        setCharsLoading(false);
      }
    })();
  }, []);

  // Load credit balance whenever wallet connects
  useEffect(() => {
    if (!isConnected) return;
    getActor().getMyCredits().then((n) => setCreditBalance(Number(n))).catch(() => {});
  }, [isConnected]);

  const filteredChars = characters.filter((c) => {
    if (typeFilter === 'all') return true;
    return Object.keys(c.characterType)[0] === typeFilter;
  });

  const canAdvanceStep1 = !!selectedChar;
  const canAdvanceStep2 = message.trim().length > 0 && message.length <= 280;

  const handleSubmitJob = useCallback(async () => {
    if (!isConnected) { setShowModal(true); return; }
    setSubmitting(true);
    setSubmitError('');
    try {
      const actor    = getActor();
      const postMode = postingMode === 'own' ? { UserAccount: '' } : { ServiceAccount: null };

      const result = await actor.createJob(
        selectedChar.id,
        message.trim(),
        language,
        postMode,
        [],    // userAvatarUrl: none
      );

      if (result.ok !== undefined) {
        setShowPayment(false);
        // Refresh balance after job
        getActor().getMyCredits().then((n) => setCreditBalance(Number(n))).catch(() => {});
        navigate(`/job/${result.ok}`);
      } else {
        setSubmitError(result.err || 'Job creation failed.');
      }
    } catch (e) {
      setSubmitError(e?.message || 'Unexpected error during job creation.');
    } finally {
      setSubmitting(false);
    }
  }, [selectedChar, message, language, postingMode, navigate]);

  return (
    <div className="create-page">
      <div className="create-page__inner">
        <h1 className="create-page__title">Create Your Video</h1>

        {/* Credits banner */}
        {isConnected && (
          <div className={`create-page__credits-bar ${creditBalance === 0 ? 'create-page__credits-bar--empty' : ''}`}>
            <span className="create-page__credits-bal">
              🎫 {creditBalance} credit{creditBalance !== 1 ? 's' : ''} remaining
            </span>
            <button
              className="create-page__credits-buy"
              onClick={() => setShowBuyCredits(true)}
            >
              {creditBalance === 0 ? '⚡ Buy Credits to Start' : '+ Buy More'}
            </button>
          </div>
        )}
        {!isConnected && (
          <div className="create-page__credits-bar create-page__credits-bar--guest">
            <span>🔑 Connect your wallet to buy credits and create videos</span>
            <button className="create-page__credits-buy" onClick={() => setShowModal(true)}>
              Connect Wallet
            </button>
          </div>
        )}

        {/* Step indicators */}
        <div className="create-page__stepper" role="list">
          {STEPS.map((label, idx) => (
            <div
              key={label}
              role="listitem"
              className={`create-page__step-dot ${
                idx === step ? 'create-page__step-dot--active' :
                idx < step   ? 'create-page__step-dot--done' : ''
              }`}
            >
              <span className="create-page__step-num">{idx < step ? '✓' : idx + 1}</span>
              <span className="create-page__step-label">{label}</span>
            </div>
          ))}
        </div>

        {/* ── STEP 0 — Choose character ── */}
        {step === 0 && (
          <div className="create-page__panel">
            <div className="create-page__filter-bar">
              {CHAR_TYPE_FILTERS.map((f) => (
                <button
                  key={f.key}
                  className={`create-page__filter-btn ${typeFilter === f.key ? 'create-page__filter-btn--active' : ''}`}
                  onClick={() => setTypeFilter(f.key)}
                >
                  {f.label}
                </button>
              ))}
            </div>

            {charsLoading && (
              <div className="create-page__loading">
                <span className="spinner" /> Loading characters…
              </div>
            )}
            {charsError && <p className="error-text">{charsError}</p>}

            {!charsLoading && (
              <div className="create-page__char-grid">
                {filteredChars.map((char) => (
                  <CharacterCard
                    key={char.id}
                    character={char}
                    isSelected={selectedChar?.id === char.id}
                    onSelect={setSelectedChar}
                  />
                ))}
                {filteredChars.length === 0 && typeFilter !== 'UserUploaded' && (
                  <p className="muted" style={{ gridColumn: '1/-1', textAlign: 'center', padding: 32 }}>
                    No characters in this category yet.
                  </p>
                )}
              </div>
            )}

            {/* Custom character creation panel */}
            {typeFilter === 'UserUploaded' && !charsLoading && (
              <div className="create-page__custom-panel card">
                <h3 className="create-page__custom-title">📷 Create Your Custom Character</h3>
                <p className="muted" style={{ marginBottom: 16 }}>
                  Upload a photo or portrait from your device — D-ID will animate it to speak your message in any language.
                </p>

                {/* File upload zone */}
                <div className="create-page__upload-zone" onClick={() => document.getElementById('avatarFileInput').click()}>
                  {customFilePreview ? (
                    <img src={customFilePreview} alt="Preview" className="create-page__upload-preview" />
                  ) : (
                    <>
                      <span className="create-page__upload-icon">📁</span>
                      <span>Click to upload from your device</span>
                      <span className="muted" style={{ fontSize: 12 }}>JPEG, PNG, WebP — max ~4 MB</span>
                    </>
                  )}
                  <input
                    id="avatarFileInput"
                    type="file"
                    accept="image/jpeg,image/png,image/webp"
                    style={{ display: 'none' }}
                    onChange={handleFileSelect}
                  />
                </div>

                <p className="create-page__upload-or">— or paste a public image URL —</p>

                <div className="create-page__custom-grid">
                  <div className="create-page__field">
                    <label className="create-page__field-label" htmlFor="cname">Character name *</label>
                    <input
                      id="cname"
                      type="text"
                      className="create-page__input"
                      maxLength={60}
                      value={customName}
                      onChange={(e) => setCustomName(e.target.value)}
                      placeholder="e.g. My CEO Avatar"
                    />
                  </div>
                  <div className="create-page__field">
                    <label className="create-page__field-label" htmlFor="caurl">
                      Avatar image URL (https){customFilePreview ? ' — overrides uploaded file' : ' *'}
                    </label>
                    <input
                      id="caurl"
                      type="url"
                      className="create-page__input"
                      value={customAvatarUrl}
                      onChange={(e) => setCustomAvatarUrl(e.target.value)}
                      placeholder="https://example.com/my-photo.jpg"
                    />
                  </div>
                  <div className="create-page__field">
                    <label className="create-page__field-label" htmlFor="cdesc">Description (optional)</label>
                    <input
                      id="cdesc"
                      type="text"
                      className="create-page__input"
                      maxLength={200}
                      value={customDesc}
                      onChange={(e) => setCustomDesc(e.target.value)}
                      placeholder="Brief description of your character"
                    />
                  </div>
                  <div className="create-page__field">
                    <label className="create-page__field-label" htmlFor="cturl">Thumbnail URL (optional)</label>
                    <input
                      id="cturl"
                      type="url"
                      className="create-page__input"
                      value={customThumbUrl}
                      onChange={(e) => setCustomThumbUrl(e.target.value)}
                      placeholder="Defaults to avatar URL if left blank"
                    />
                  </div>
                </div>
                {customSaveError && <p className="error-text" style={{ marginTop: 8 }}>{customSaveError}</p>}
                {customSaveOk    && <p className="success-text" style={{ marginTop: 8 }}>✅ Character created! Select it above.</p>}
                <button
                  className="btn-primary"
                  style={{ marginTop: 16 }}
                  onClick={handleCreateCustomChar}
                  disabled={customSaving || customUploading}
                >
                  {customUploading ? <><span className="spinner" style={{ width: 14, height: 14, marginRight: 8 }} />Uploading image…</> :
                   customSaving    ? <><span className="spinner" style={{ width: 14, height: 14, marginRight: 8 }} />Saving…</> :
                   '➕ Add Custom Character'}
                </button>
              </div>
            )}

            <div className="create-page__actions">
              {selectedChar && (
                <p className="create-page__selected-hint">
                  Selected: <strong>{selectedChar.name}</strong>
                </p>
              )}
              <button
                className="btn-primary"
                disabled={!canAdvanceStep1}
                onClick={() => setStep(1)}
              >
                Next: Compose Message →
              </button>
            </div>
          </div>
        )}

        {/* ── STEP 1 — Compose ── */}
        {step === 1 && (
          <div className="create-page__panel">
            <div className="create-page__compose-layout">
              {/* Left: character reminder */}
              <div className="create-page__compose-char card">
                {selectedChar?.thumbnailUrl ? (
                  <img src={selectedChar.thumbnailUrl} alt={selectedChar.name} className="create-page__compose-thumb" />
                ) : (
                  <div className="create-page__compose-thumb-fallback">{selectedChar?.name?.charAt(0)}</div>
                )}
                <strong>{selectedChar?.name}</strong>
                <button
                  className="create-page__change-char"
                  onClick={() => { setSelectedChar(null); setStep(0); }}
                >
                  Change character
                </button>
              </div>

              {/* Right: inputs */}
              <div className="create-page__compose-form">
                <LanguageSelector value={language} onChange={setLanguage} />

                <div className="create-page__field">
                  <label className="create-page__field-label" htmlFor="msg">
                    Your message
                  </label>
                  <textarea
                    id="msg"
                    rows={5}
                    maxLength={280}
                    value={message}
                    onChange={(e) => setMessage(e.target.value)}
                    placeholder="Type the message your character will speak and tweet…"
                    className="create-page__textarea"
                  />
                  <div className={`create-page__char-count ${message.length > 270 ? 'create-page__char-count--warn' : ''}`}>
                    {message.length} / 280
                  </div>
                </div>

                <PostingModeSelector value={postingMode} onChange={setPostingMode} />
              </div>
            </div>

            {submitError && <p className="error-text" style={{ marginTop: 12 }}>{submitError}</p>}

            <div className="create-page__actions">
              <button className="btn-secondary" onClick={() => setStep(0)}>← Back</button>
              <button
                className="btn-primary"
                disabled={!canAdvanceStep2}
                onClick={() => setStep(2)}
              >
                Review & Pay →
              </button>
            </div>
          </div>
        )}

        {/* ── STEP 2 — Review ── */}
        {step === 2 && (
          <div className="create-page__panel">
            <div className="create-page__review card">
              <h3 className="create-page__review-title">Review your video request</h3>

              <div className="create-page__review-row">
                <span>Character</span>
                <strong>{selectedChar?.name}</strong>
              </div>
              <div className="create-page__review-row">
                <span>Language</span>
                <strong>{language.toUpperCase()}</strong>
              </div>
              <div className="create-page__review-row">
                <span>Post to</span>
                <strong>{postingMode === 'own' ? 'My Twitter account' : '@PolyglotAITweet'}</strong>
              </div>
              <div className="create-page__review-row create-page__review-row--message">
                <span>Message</span>
                <blockquote>"{message}"</blockquote>
              </div>
            </div>

            <p className="muted" style={{ marginTop: 16, marginBottom: 20 }}>
              Once you confirm payment, your job enters the queue. The video is usually ready within 60–120 seconds.
            </p>

            <div className="create-page__actions">
              <button className="btn-secondary" onClick={() => setStep(1)}>← Edit</button>
              {isConnected && (
                <span style={{ fontSize: 13, color: 'var(--text-muted)', alignSelf: 'center' }}>
                  🎫 Balance: {creditBalance} credit{creditBalance !== 1 ? 's' : ''}
                </span>
              )}
              <button
                className="btn-primary"
                onClick={() => {
                  if (!isConnected) { setShowModal(true); return; }
                  setShowPayment(true);
                }}
                disabled={submitting}
              >
                {isConnected ? `🎬 Confirm & Start (${calcCreditCost(selectedChar, postingMode)} credits) →` : '🔑 Connect Wallet'}
              </button>
            </div>
          </div>
        )}
      </div>

      {/* Credit confirmation modal */}
      {showPayment && (
        <PaymentModal
          character={selectedChar}
          languageCode={language}
          messageText={message}
          postingMode={postingMode}
          creditCost={calcCreditCost(selectedChar, postingMode)}
          creditBalance={creditBalance}
          onConfirm={handleSubmitJob}
          onCancel={() => { setShowPayment(false); setSubmitError(''); }}
          disabled={submitting}
          onBuyCredits={() => { setShowPayment(false); setShowBuyCredits(true); }}
        />
      )}

      {/* Buy credits modal */}
      {showBuyCredits && (
        <BuyCreditsModal
          onClose={() => setShowBuyCredits(false)}
          onSuccess={(newBalance) => {
            setCreditBalance(newBalance);
            setShowBuyCredits(false);
            setShowPayment(true);
          }}
        />
      )}
    </div>
  );
}
