import React from 'react';
import { useParams, Link } from 'react-router-dom';
import JobTracker from '../components/JobTracker.jsx';
import './JobStatus.css';

export default function JobStatus() {
  const { jobId } = useParams();

  return (
    <div className="job-status-page">
      <div className="job-status-page__inner">
        <div className="job-status-page__header">
          <Link to="/create" className="job-status-page__back">← Create another</Link>
          <h1 className="job-status-page__title">Video Job Status</h1>
          <p className="job-status-page__sub">
            Your animated character video is being generated and posted to X.
            This usually takes 60–120 seconds.
          </p>
        </div>

        {jobId ? (
          <JobTracker jobId={jobId} />
        ) : (
          <div className="card" style={{ textAlign: 'center', padding: 40 }}>
            <p className="muted">No job ID provided.</p>
            <Link to="/create" className="btn-primary" style={{ marginTop: 16, display: 'inline-block' }}>
              Create a video
            </Link>
          </div>
        )}

        <div className="job-status-page__tips card">
          <h3>While you wait…</h3>
          <ul>
            <li>ElevenLabs is generating the voice audio in your selected language</li>
            <li>D-ID is animating your character with synced lip movement</li>
            <li>The video is then uploaded and posted to X/Twitter</li>
            <li>If anything fails, your payment is automatically refunded</li>
          </ul>
        </div>
      </div>
    </div>
  );
}
