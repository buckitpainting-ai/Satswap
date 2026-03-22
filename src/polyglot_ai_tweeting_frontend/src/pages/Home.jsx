import React from 'react';
import { Link } from 'react-router-dom';
import trumpyImg from '../OIP.webp';
import './Home.css';

const FEATURES = [
  {
    icon: '🎭',
    title: '50+ Characters',
    desc: 'Cartoons, animals, fantasy creatures, historical-style figures — plus upload your own face.',
  },
  {
    icon: '🌐',
    title: '16 Languages',
    desc: 'Your character speaks in English, Spanish, Japanese, Arabic, Hindi, and 11 more — with matching lip sync.',
  },
  {
    icon: '🎬',
    title: 'AI-Animated Video',
    desc: 'D-ID animates the character. ElevenLabs voices it. The result is a talking video posted directly to X.',
  },
  {
    icon: '⚡',
    title: 'Instant Crypto Payments',
    desc: 'Pay with ckUSDC, ckBTC, ICP, ckSOL, or ckETH — settled on-chain via ZenSwap.',
  },
  {
    icon: '🐦',
    title: 'Posts to X/Twitter',
    desc: 'Publish to our @PolyglotAITweet account, or connect your own Twitter account.',
  },
  {
    icon: '🔒',
    title: 'Fully On-Chain',
    desc: 'Built on the Internet Computer. No central server. Payments, jobs, and characters all on-chain.',
  },
];

const SAMPLE_CHARACTERS = [
  { img: trumpyImg,  name: 'Trumpy',        type: 'Political', price: '2 credits' },
  { emoji: '🦊',    name: 'Lumi the Fox',  type: 'Cartoon',   price: '1 credit'  },
  { emoji: '🐉',    name: 'Drakon',        type: 'Fantasy',   price: '2 credits' },
  { emoji: '🧙',    name: 'The Sage',      type: 'Historical',price: '2 credits' },
  { emoji: '🤖',    name: 'Circuit',       type: 'Sci-Fi',    price: '2 credits' },
  { emoji: '👤',    name: 'Upload Yours',  type: 'Custom',    price: '3 credits' },
];

export default function Home() {
  return (
    <div className="home">
      {/* Hero */}
      <section className="home__hero">
        <div className="home__hero-inner">
          <div className="home__hero-badge">Powered by Internet Computer · ZenSwap Payments</div>
          <h1 className="home__hero-title">
            Turn any message into an<br />
            <span className="home__hero-gradient">AI-animated video tweet</span>
          </h1>
          <p className="home__hero-sub">
            Pick a character. Type your message in any of 16 languages.
            Pay with crypto. We generate a talking video and post it to X — in seconds.
          </p>
          <div className="home__hero-actions">
            <Link to="/create" className="btn-primary home__hero-cta">
              🎬 Create Your Video
            </Link>
            <a
              href="https://twitter.com/PolyglotAITweet"
              target="_blank"
              rel="noopener noreferrer"
              className="btn-secondary"
            >
              See example tweets →
            </a>
          </div>
          <p className="home__hero-note">From 1 credit per video · ckUSDC, ckBTC, ICP, ckSOL, ckETH</p>
        </div>
      </section>

      {/* Character showcase */}
      <section className="home__section">
        <div className="home__section-inner">
          <h2 className="home__section-title">Choose your character</h2>
          <p className="home__section-sub">
            Over 50 unique characters available at launch — or upload your own photo.
          </p>
          <div className="home__char-grid">
            {SAMPLE_CHARACTERS.map((c) => (
              <div key={c.name} className="home__char-preview">
                {c.img
                  ? <img src={c.img} alt={c.name} className="home__char-img" />
                  : <div className="home__char-emoji">{c.emoji}</div>
                }
                <strong>{c.name}</strong>
                <span className="muted">{c.type} · {c.price}</span>
              </div>
            ))}
          </div>
          <div style={{ textAlign: 'center', marginTop: 28 }}>
            <Link to="/create" className="btn-primary">Browse all characters →</Link>
          </div>
        </div>
      </section>

      {/* Features */}
      <section className="home__section home__section--alt">
        <div className="home__section-inner">
          <h2 className="home__section-title">How it works</h2>
          <div className="home__features">
            {FEATURES.map((f) => (
              <div key={f.title} className="home__feature card">
                <div className="home__feature-icon">{f.icon}</div>
                <div>
                  <strong>{f.title}</strong>
                  <p className="muted" style={{ marginTop: 4 }}>{f.desc}</p>
                </div>
              </div>
            ))}
          </div>
        </div>
      </section>

      {/* CTA banner */}
      <section className="home__cta-banner">
        <div className="home__section-inner" style={{ textAlign: 'center' }}>
          <h2>Ready to create your first video?</h2>
          <p className="home__section-sub">Takes less than 2 minutes. Starts at 1 credit.</p>
          <Link to="/create" className="btn-primary home__hero-cta" style={{ marginTop: 16 }}>
            Get Started
          </Link>
        </div>
      </section>
    </div>
  );
}
