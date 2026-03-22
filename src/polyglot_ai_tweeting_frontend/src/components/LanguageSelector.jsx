import React from 'react';
import './LanguageSelector.css';

export const LANGUAGES = [
  { code: 'en', label: 'English',    flag: '🇬🇧' },
  { code: 'es', label: 'Español',    flag: '🇪🇸' },
  { code: 'fr', label: 'Français',   flag: '🇫🇷' },
  { code: 'de', label: 'Deutsch',    flag: '🇩🇪' },
  { code: 'pt', label: 'Português',  flag: '🇧🇷' },
  { code: 'it', label: 'Italiano',   flag: '🇮🇹' },
  { code: 'ja', label: '日本語',      flag: '🇯🇵' },
  { code: 'ko', label: '한국어',      flag: '🇰🇷' },
  { code: 'zh', label: '中文',        flag: '🇨🇳' },
  { code: 'ar', label: 'العربية',    flag: '🇸🇦' },
  { code: 'hi', label: 'हिन्दी',     flag: '🇮🇳' },
  { code: 'nl', label: 'Nederlands', flag: '🇳🇱' },
  { code: 'pl', label: 'Polski',     flag: '🇵🇱' },
  { code: 'tr', label: 'Türkçe',     flag: '🇹🇷' },
  { code: 'sv', label: 'Svenska',    flag: '🇸🇪' },
  { code: 'ru', label: 'Русский',    flag: '🇷🇺' },
];

export default function LanguageSelector({ value, onChange, disabled }) {
  const selected = LANGUAGES.find((l) => l.code === value) || LANGUAGES[0];

  return (
    <div className="lang-selector">
      <label className="lang-selector__label" htmlFor="lang-select">
        🌐 Language
      </label>
      <div className="lang-selector__wrap">
        <span className="lang-selector__flag" aria-hidden="true">
          {selected.flag}
        </span>
        <select
          id="lang-select"
          value={value}
          onChange={(e) => onChange(e.target.value)}
          disabled={disabled}
          className="lang-selector__select"
        >
          {LANGUAGES.map((lang) => (
            <option key={lang.code} value={lang.code}>
              {lang.flag} {lang.label}
            </option>
          ))}
        </select>
      </div>
      <p className="muted" style={{ marginTop: 6 }}>
        The character will speak and the video will be in this language.
      </p>
    </div>
  );
}
