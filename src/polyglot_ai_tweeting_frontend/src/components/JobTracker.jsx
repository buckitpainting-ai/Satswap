import React, { useEffect, useState, useCallback } from 'react';
import { getActor } from '../declarations/index.js';
import './JobTracker.css';

const STEPS = [
  { key: 'Queued',     label: 'Queued',          icon: '⏳', desc: 'Job received, waiting to process' },
  { key: 'Processing', label: 'Generating voice', icon: '🎙️', desc: 'ElevenLabs rendering audio in your language' },
  { key: 'VideoReady', label: 'Animating',        icon: '🎬', desc: 'D-ID animating your character' },
  { key: 'Posting',    label: 'Posting to X',     icon: '🐦', desc: 'Uploading video and creating tweet' },
  { key: 'Posted',     label: 'Posted!',          icon: '✅', desc: 'Your video is live on X/Twitter' },
];

function getStepIndex(status) {
  const idx = STEPS.findIndex((s) => s.key === status);
  return idx === -1 ? 0 : idx;
}

export default function JobTracker({ jobId }) {
  const [job, setJob]       = useState(null);
  const [loading, setLoading] = useState(true);
  const [error, setError]   = useState('');

  const fetchJob = useCallback(async () => {
    if (!jobId) return;
    try {
      const actor  = getActor();
      const result = await actor.getJob(jobId);
      if (result.length > 0) {
        setJob(result[0]);
      } else {
        setError('Job not found.');
      }
    } catch (e) {
      setError('Failed to load job status.');
    } finally {
      setLoading(false);
    }
  }, [jobId]);

  useEffect(() => {
    fetchJob();
    // Poll every 5 seconds while job is not in terminal state
    const interval = setInterval(() => {
      if (job && (job.status?.Posted !== undefined || job.status?.Failed !== undefined || job.status?.Refunded !== undefined)) {
        clearInterval(interval);
        return;
      }
      fetchJob();
    }, 5000);
    return () => clearInterval(interval);
  }, [fetchJob, job?.status]);

  if (loading) {
    return (
      <div className="job-tracker job-tracker--loading">
        <span className="spinner" />
        <span>Loading job status…</span>
      </div>
    );
  }

  if (error) {
    return <div className="job-tracker"><p className="error-text">{error}</p></div>;
  }

  if (!job) return null;

  const statusKey = Object.keys(job.status)[0];
  const isFailed   = statusKey === 'Failed' || statusKey === 'Refunded';
  const isPosted   = statusKey === 'Posted';
  const currentIdx = getStepIndex(statusKey);

  return (
    <div className="job-tracker">
      <div className="job-tracker__header">
        <span className="job-tracker__id">Job #{jobId.slice(-8)}</span>
        <span className={`job-tracker__status-badge job-tracker__status-badge--${statusKey.toLowerCase()}`}>
          {statusKey}
        </span>
      </div>

      {isFailed ? (
        <div className="job-tracker__failed">
          <div className="job-tracker__failed-icon">❌</div>
          <div>
            <strong>Job failed</strong>
            {job.failureReason?.length > 0 && (
              <p className="muted" style={{ marginTop: 4 }}>{job.failureReason[0]}</p>
            )}
            <p className="muted" style={{ marginTop: 6 }}>
              Your payment has been refunded or is being refunded shortly.
            </p>
          </div>
        </div>
      ) : (
        <ol className="job-tracker__steps">
          {STEPS.map((step, idx) => {
            const state = idx < currentIdx ? 'done'
                        : idx === currentIdx && !isPosted ? 'active'
                        : idx === currentIdx && isPosted ? 'done'
                        : 'pending';
            return (
              <li key={step.key} className={`job-tracker__step job-tracker__step--${state}`}>
                <div className="job-tracker__step-icon">
                  {state === 'done' ? '✓' : state === 'active' ? <span className="spinner" style={{ width: 14, height: 14 }} /> : step.icon}
                </div>
                <div className="job-tracker__step-text">
                  <strong>{step.label}</strong>
                  {state === 'active' && <span>{step.desc}</span>}
                </div>
              </li>
            );
          })}
        </ol>
      )}

      {isPosted && job.tweetUrl?.length > 0 && (
        <div className="job-tracker__tweet-link">
          <a
            href={job.tweetUrl[0]}
            target="_blank"
            rel="noopener noreferrer"
            className="btn-twitter"
            style={{ display: 'inline-flex', alignItems: 'center', gap: 8, textDecoration: 'none' }}
          >
            <svg width="16" height="16" viewBox="0 0 24 24" fill="currentColor"><path d="M18.244 2.25h3.308l-7.227 8.26 8.502 11.24H16.17l-4.714-6.231-5.401 6.231H2.747l7.73-8.835L1.254 2.25H8.08l4.259 5.63 5.905-5.63zm-1.161 17.52h1.833L7.084 4.126H5.117z"/></svg>
            View your tweet
          </a>
          <button
            className="btn-secondary"
            style={{ marginLeft: 12 }}
            onClick={() => navigator.clipboard?.writeText(job.tweetUrl[0])}
          >
            Copy link
          </button>
        </div>
      )}
    </div>
  );
}
