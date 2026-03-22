import React from 'react';
import './PostingModeSelector.css';

export default function PostingModeSelector({ value, onChange, disabled }) {
  return (
    <div className="posting-mode">
      <label className="posting-mode__label">Posting destination</label>

      <div className="posting-mode__options">
        {/* Service account option */}
        <div
          className={`posting-mode__option ${value === 'service' ? 'posting-mode__option--selected' : ''}`}
          onClick={() => !disabled && onChange('service')}
          role="radio"
          aria-checked={value === 'service'}
          tabIndex={0}
          onKeyDown={(e) => e.key === 'Enter' && !disabled && onChange('service')}
        >
          <div className="posting-mode__icon">🌐</div>
          <div className="posting-mode__text">
            <strong>@PolyglotAITweet</strong>
            <span>Post to our service account · shared audience</span>
          </div>
          <div className="posting-mode__check">{value === 'service' && '✓'}</div>
        </div>

        {/* User account option */}
        <div
          className={`posting-mode__option ${value === 'own' ? 'posting-mode__option--selected' : ''}`}
          onClick={() => !disabled && onChange('own')}
          role="radio"
          aria-checked={value === 'own'}
          tabIndex={0}
          onKeyDown={(e) => e.key === 'Enter' && !disabled && onChange('own')}
        >
          <div className="posting-mode__icon">
            <svg width="20" height="20" viewBox="0 0 24 24" fill="currentColor"><path d="M18.244 2.25h3.308l-7.227 8.26 8.502 11.24H16.17l-4.714-6.231-5.401 6.231H2.747l7.73-8.835L1.254 2.25H8.08l4.259 5.63 5.905-5.63zm-1.161 17.52h1.833L7.084 4.126H5.117z"/></svg>
          </div>
          <div className="posting-mode__text">
            <strong>My Twitter account</strong>
            <span>Connect via OAuth · posts to your own feed · +$1.00</span>
          </div>
          <div className="posting-mode__check">{value === 'own' && '✓'}</div>
        </div>
      </div>

      {value === 'own' && (
        <p className="posting-mode__note">
          You'll be redirected to Twitter to authorize access before payment.
        </p>
      )}
    </div>
  );
}
