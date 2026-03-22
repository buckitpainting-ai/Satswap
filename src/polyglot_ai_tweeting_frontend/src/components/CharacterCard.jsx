import React, { useState } from 'react';
import './CharacterCard.css';

const TYPE_LABELS = {
  Cartoon        : { label: 'Cartoon',   css: 'badge-cartoon' },
  Animal         : { label: 'Animal',    css: 'badge-animal' },
  Fantasy        : { label: 'Fantasy',   css: 'badge-fantasy' },
  HistoricalStyle: { label: 'Historical',css: 'badge-historical' },
  UserUploaded   : { label: 'Custom',    css: 'badge-user' },
};

const TIER_LABELS = {
  Basic   : { label: 'Basic',    css: 'badge-basic',    credits: 1 },
  Standard: { label: 'Standard', css: 'badge-standard', credits: 2 },
  Premium : { label: 'Premium',  css: 'badge-premium',  credits: 3 },
};

function getTypeKey(characterType) {
  return Object.keys(characterType)[0];
}
function getTierKey(pricingTier) {
  return Object.keys(pricingTier)[0];
}

export default function CharacterCard({ character, isSelected, onSelect }) {
  const [imgError, setImgError] = useState(false);
  const typeKey = getTypeKey(character.characterType);
  const tierKey = getTierKey(character.pricingTier);
  const type    = TYPE_LABELS[typeKey] || TYPE_LABELS.Cartoon;
  const tier    = TIER_LABELS[tierKey] || TIER_LABELS.Basic;
  const langCount = character.voiceMap?.length ?? 1;

  return (
    <div
      className={`char-card ${isSelected ? 'char-card--selected' : ''}`}
      onClick={() => onSelect(character)}
      role="button"
      tabIndex={0}
      onKeyDown={(e) => e.key === 'Enter' && onSelect(character)}
      aria-pressed={isSelected}
    >
      <div className="char-card__img-wrap">
        {!imgError ? (
          <img
            src={character.thumbnailUrl}
            alt={character.name}
            className="char-card__img"
            onError={() => setImgError(true)}
          />
        ) : (
          <div className="char-card__img-fallback">
            {character.name.charAt(0)}
          </div>
        )}
        {isSelected && (
          <div className="char-card__selected-badge" aria-label="Selected">✓</div>
        )}
        <div className="char-card__type-badge">
          <span className={`badge ${type.css}`}>{type.label}</span>
        </div>
      </div>

      <div className="char-card__body">
        <h3 className="char-card__name">{character.name}</h3>
        <p className="char-card__desc">{character.description}</p>

        <div className="char-card__meta">
          <span className={`badge ${tier.css}`}>{tier.label} · {tier.credits} {tier.credits === 1 ? 'credit' : 'credits'}</span>
          <span className="char-card__langs" title={`${langCount} languages`}>
            🌐 {langCount}
          </span>
        </div>
      </div>
    </div>
  );
}
