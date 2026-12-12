const String embeddedWebHtml = r'''
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0, viewport-fit=cover">
  <meta name="theme-color" content="#09090b">
  <title>FLANB</title>
  <style>
    :root {
      --app-height: 100dvh;
      --bg-canvas: #09090b;
      --bg-surface: #111114;
      --bg-elevated: #18181b;
      --bg-hover: #27272a;
      --border-subtle: rgba(255, 255, 255, 0.08);
      --border-strong: rgba(255, 255, 255, 0.15);
      --text-primary: #f4f4f5;
      --text-secondary: #a1a1aa;
      --text-muted: #71717a;
      --green: #22c55e;
      --green-bg: rgba(34, 197, 94, 0.12);
      --green-border: rgba(34, 197, 94, 0.28);
      --amber: #eab308;
      --amber-bg: rgba(234, 179, 8, 0.12);
      --amber-border: rgba(234, 179, 8, 0.28);
      --red: #ef4444;
      --red-bg: rgba(239, 68, 68, 0.12);
      --red-border: rgba(239, 68, 68, 0.28);
      --sky: #38bdf8;
      --font-sans: ui-sans-serif, -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, "Helvetica Neue", Arial, sans-serif;
      --font-mono: ui-monospace, "SF Mono", "JetBrains Mono", Menlo, Monaco, Consolas, monospace;
    }

    *, *::before, *::after {
      box-sizing: border-box;
      margin: 0;
      padding: 0;
    }

    html, body {
      height: 100%;
      width: 100%;
      overflow: hidden;
      background: var(--bg-canvas);
      color: var(--text-primary);
      font-family: var(--font-sans);
      font-size: 14px;
      line-height: 1.5;
      -webkit-font-smoothing: antialiased;
      -webkit-text-size-adjust: 100%;
    }

    button, input, a {
      font-family: inherit;
      color: inherit;
    }

    .app-shell {
      display: flex;
      flex-direction: column;
      width: 100%;
      height: 100%;
      height: var(--app-height);
      overflow: hidden;
      padding-top: env(safe-area-inset-top);
      padding-bottom: env(safe-area-inset-bottom);
      padding-left: env(safe-area-inset-left);
      padding-right: env(safe-area-inset-right);
    }

    /* Top Header */
    .topbar {
      display: flex;
      align-items: center;
      justify-content: space-between;
      gap: 12px;
      min-height: 52px;
      padding: 8px 16px;
      background: var(--bg-surface);
      border-bottom: 1px solid var(--border-subtle);
      flex-shrink: 0;
    }

    .brand-group {
      display: flex;
      align-items: center;
      gap: 10px;
      min-width: 0;
    }

    .brand-mark {
      width: 26px;
      height: 26px;
      border-radius: 6px;
      background: var(--bg-elevated);
      border: 1px solid var(--border-strong);
      display: inline-flex;
      align-items: center;
      justify-content: center;
      color: var(--text-primary);
      flex-shrink: 0;
    }

    .brand-title {
      font-size: 13px;
      font-weight: 700;
      letter-spacing: 0.04em;
      color: var(--text-primary);
      flex-shrink: 0;
    }

    .brand-sep {
      color: var(--text-muted);
      font-size: 13px;
      flex-shrink: 0;
    }

    .project-meta {
      display: flex;
      align-items: baseline;
      gap: 6px;
      min-width: 0;
    }

    .project-name {
      font-size: 13px;
      font-weight: 600;
      color: var(--text-primary);
      white-space: nowrap;
      overflow: hidden;
      text-overflow: ellipsis;
    }

    .project-version {
      font-family: var(--font-mono);
      font-size: 11px;
      color: var(--text-muted);
      flex-shrink: 0;
    }

    .topbar-actions {
      display: flex;
      align-items: center;
      gap: 8px;
      flex-shrink: 0;
    }

    .status-pill {
      display: inline-flex;
      align-items: center;
      gap: 6px;
      height: 28px;
      padding: 0 10px;
      border-radius: 999px;
      font-size: 12px;
      font-weight: 500;
      font-variant-numeric: tabular-nums;
      border: 1px solid var(--border-subtle);
      background: var(--bg-elevated);
      color: var(--text-secondary);
      white-space: nowrap;
    }

    .status-dot {
      width: 7px;
      height: 7px;
      border-radius: 50%;
      background: currentColor;
      flex-shrink: 0;
    }

    .status-pill.is-building {
      background: var(--amber-bg);
      border-color: var(--amber-border);
      color: var(--amber);
    }

    .status-pill.is-building .status-dot {
      animation: pulse 1.4s ease-in-out infinite;
    }

    .status-pill.is-ready {
      background: var(--green-bg);
      border-color: var(--green-border);
      color: var(--green);
    }

    .status-pill.is-failed {
      background: var(--red-bg);
      border-color: var(--red-border);
      color: var(--red);
    }

    @keyframes pulse {
      0%, 100% { opacity: 0.35; transform: scale(0.85); }
      50% { opacity: 1; transform: scale(1.15); }
    }

    /* Buttons */
    .btn {
      display: inline-flex;
      align-items: center;
      justify-content: center;
      gap: 6px;
      height: 30px;
      padding: 0 11px;
      border-radius: 6px;
      border: 1px solid var(--border-subtle);
      background: var(--bg-elevated);
      color: var(--text-primary);
      font-size: 12px;
      font-weight: 500;
      text-decoration: none;
      cursor: pointer;
      white-space: nowrap;
      transition: background 0.15s ease, border-color 0.15s ease, opacity 0.15s ease;
      -webkit-tap-highlight-color: transparent;
    }

    .btn:hover:not(:disabled) {
      background: var(--bg-hover);
      border-color: var(--border-strong);
    }

    .btn:active:not(:disabled) {
      opacity: 0.85;
    }

    .btn:disabled {
      opacity: 0.45;
      cursor: not-allowed;
    }

    .btn-icon-only {
      width: 30px;
      padding: 0;
    }

    .btn-primary {
      background: var(--green);
      border-color: var(--green);
      color: #052e16;
      font-weight: 600;
    }

    .btn-primary:hover:not(:disabled) {
      background: #16a34a;
      border-color: #16a34a;
    }

    .btn-ghost {
      background: transparent;
      border-color: transparent;
      color: var(--text-secondary);
    }

    .btn-ghost:hover:not(:disabled) {
      background: var(--bg-elevated);
      border-color: var(--border-subtle);
      color: var(--text-primary);
    }

    .btn-ghost.is-active {
      background: var(--bg-elevated);
      border-color: var(--border-strong);
      color: var(--text-primary);
    }

    /* Spec Strip */
    .spec-strip {
      display: flex;
      align-items: center;
      gap: 16px;
      padding: 7px 16px;
      background: var(--bg-canvas);
      border-bottom: 1px solid var(--border-subtle);
      overflow-x: auto;
      scrollbar-width: none;
      -ms-overflow-style: none;
      flex-shrink: 0;
    }

    .spec-strip::-webkit-scrollbar {
      display: none;
    }

    .spec-item {
      display: inline-flex;
      align-items: center;
      gap: 6px;
      font-size: 12px;
      white-space: nowrap;
      flex-shrink: 0;
    }

    .spec-key {
      color: var(--text-muted);
      font-size: 11px;
    }

    .spec-val {
      font-family: var(--font-mono);
      font-size: 11.5px;
      color: var(--text-secondary);
    }

    .spec-link {
      background: none;
      border: none;
      padding: 0;
      cursor: pointer;
      color: var(--sky);
      font-family: var(--font-mono);
      font-size: 11.5px;
    }

    .spec-link:hover {
      text-decoration: underline;
    }

    /* Artifact Ready Bar */
    .artifact-bar {
      display: none;
      align-items: center;
      justify-content: space-between;
      gap: 12px;
      padding: 10px 16px;
      background: rgba(34, 197, 94, 0.06);
      border-bottom: 1px solid var(--green-border);
      flex-shrink: 0;
    }

    .artifact-info {
      display: flex;
      align-items: center;
      gap: 10px;
      min-width: 0;
    }

    .artifact-icon {
      width: 32px;
      height: 32px;
      border-radius: 7px;
      background: var(--green-bg);
      border: 1px solid var(--green-border);
      color: var(--green);
      display: inline-flex;
      align-items: center;
      justify-content: center;
      flex-shrink: 0;
    }

    .artifact-text {
      min-width: 0;
    }

    .artifact-name {
      font-family: var(--font-mono);
      font-size: 12.5px;
      font-weight: 600;
      color: var(--text-primary);
      white-space: nowrap;
      overflow: hidden;
      text-overflow: ellipsis;
    }

    .artifact-sub {
      font-size: 11.5px;
      color: var(--text-secondary);
      font-variant-numeric: tabular-nums;
    }

    .artifact-actions {
      display: flex;
      align-items: center;
      gap: 8px;
      flex-shrink: 0;
    }

    /* Console Section */
    .console-section {
      flex: 1;
      min-height: 0;
      display: flex;
      flex-direction: column;
      background: var(--bg-canvas);
      position: relative;
      overflow: hidden;
    }

    .console-toolbar {
      display: flex;
      align-items: center;
      justify-content: space-between;
      gap: 10px;
      padding: 6px 16px;
      background: var(--bg-surface);
      border-bottom: 1px solid var(--border-subtle);
      flex-shrink: 0;
      flex-wrap: wrap;
    }

    .console-filters {
      display: flex;
      align-items: center;
      gap: 6px;
      min-width: 0;
      flex: 1 1 auto;
    }

    .segmented {
      display: inline-flex;
      align-items: center;
      background: var(--bg-canvas);
      border: 1px solid var(--border-subtle);
      border-radius: 6px;
      padding: 2px;
      flex-shrink: 0;
    }

    .seg-btn {
      background: transparent;
      border: none;
      border-radius: 4px;
      padding: 3px 8px;
      font-size: 11.5px;
      font-weight: 500;
      color: var(--text-muted);
      cursor: pointer;
      display: inline-flex;
      align-items: center;
      gap: 5px;
      transition: all 0.12s ease;
    }

    .seg-btn:hover {
      color: var(--text-primary);
    }

    .seg-btn.is-active {
      background: var(--bg-elevated);
      color: var(--text-primary);
    }

    .seg-count {
      font-family: var(--font-mono);
      font-size: 10.5px;
      color: var(--text-muted);
      font-variant-numeric: tabular-nums;
    }

    .seg-count.has-errors {
      color: var(--red);
    }

    .search-box {
      position: relative;
      display: flex;
      align-items: center;
      flex: 1;
      max-width: 240px;
      min-width: 110px;
    }

    .search-input {
      width: 100%;
      height: 26px;
      background: var(--bg-canvas);
      border: 1px solid var(--border-subtle);
      border-radius: 6px;
      padding: 0 24px 0 26px;
      font-size: 12px;
      color: var(--text-primary);
      outline: none;
    }

    .search-input::placeholder {
      color: var(--text-muted);
    }

    .search-input:focus {
      border-color: var(--border-strong);
    }

    .search-icon {
      position: absolute;
      left: 8px;
      color: var(--text-muted);
      pointer-events: none;
    }

    .search-clear {
      position: absolute;
      right: 4px;
      background: none;
      border: none;
      color: var(--text-muted);
      cursor: pointer;
      padding: 2px 4px;
      font-size: 12px;
      display: none;
    }

    .console-tools {
      display: flex;
      align-items: center;
      gap: 4px;
      flex-shrink: 0;
    }

    .tool-btn {
      height: 26px;
      padding: 0 8px;
      font-size: 11.5px;
    }

    .console-viewport {
      flex: 1;
      min-height: 0;
      overflow-y: auto;
      overflow-x: auto;
      overscroll-behavior: contain;
      -webkit-overflow-scrolling: touch;
      padding: 10px 0;
      font-family: var(--font-mono);
      font-size: 12px;
      line-height: 1.6;
      color: #d4d4d8;
    }

    .console-viewport.is-wrapped .log-text {
      white-space: pre-wrap;
      word-break: break-word;
    }

    .console-viewport:not(.is-wrapped) .log-text {
      white-space: pre;
    }

    .log-row {
      display: flex;
      align-items: flex-start;
      padding: 1px 16px 1px 0;
      min-width: max-content;
    }

    .console-viewport.is-wrapped .log-row {
      min-width: 0;
    }

    .log-row:hover {
      background: rgba(255, 255, 255, 0.025);
    }

    .log-row.is-error {
      background: rgba(239, 68, 68, 0.06);
      color: #fca5a5;
    }

    .log-row.is-warn {
      color: #fde047;
    }

    .log-row.is-success {
      color: #86efac;
    }

    .log-row.is-meta {
      color: #93c5fd;
    }

    .log-num {
      width: 48px;
      padding-right: 12px;
      text-align: right;
      color: #3f3f46;
      user-select: none;
      flex-shrink: 0;
      font-variant-numeric: tabular-nums;
    }

    .log-text {
      flex: 1;
      min-width: 0;
    }

    .console-empty {
      padding: 32px 16px;
      text-align: center;
      color: var(--text-muted);
      font-family: var(--font-sans);
      font-size: 12.5px;
    }

    .cursor-line {
      display: flex;
      align-items: center;
      padding: 2px 16px 4px 48px;
    }

    .cursor-block {
      display: inline-block;
      width: 7px;
      height: 14px;
      background: var(--sky);
      animation: blink 1s step-end infinite;
    }

    @keyframes blink {
      0%, 100% { opacity: 1; }
      50% { opacity: 0; }
    }

    .jump-bottom-btn {
      position: absolute;
      right: 16px;
      bottom: 14px;
      display: none;
      align-items: center;
      gap: 6px;
      height: 30px;
      padding: 0 12px;
      border-radius: 999px;
      background: var(--bg-elevated);
      border: 1px solid var(--border-strong);
      color: var(--text-primary);
      font-size: 11.5px;
      font-weight: 500;
      cursor: pointer;
      box-shadow: 0 6px 20px rgba(0, 0, 0, 0.45);
      z-index: 20;
    }

    .jump-bottom-btn:hover {
      background: var(--bg-hover);
    }

    /* Footer */
    .statusbar {
      display: flex;
      align-items: center;
      justify-content: space-between;
      height: 26px;
      padding: 0 16px;
      background: var(--bg-surface);
      border-top: 1px solid var(--border-subtle);
      font-size: 11px;
      color: var(--text-muted);
      flex-shrink: 0;
    }

    .sse-indicator {
      display: inline-flex;
      align-items: center;
      gap: 6px;
      font-variant-numeric: tabular-nums;
    }

    .sse-dot {
      width: 6px;
      height: 6px;
      border-radius: 50%;
      background: var(--text-muted);
    }

    .sse-dot.is-live {
      background: var(--green);
    }

    .sse-dot.is-reconnecting {
      background: var(--amber);
    }

    /* File Sharer View */
    .file-sharer-viewport {
      flex: 1;
      min-height: 0;
      display: none;
      flex-direction: column;
      overflow-y: auto;
      overscroll-behavior: contain;
      -webkit-overflow-scrolling: touch;
      padding: 16px;
      background: var(--bg-canvas);
    }

    .file-card {
      margin: auto;
      width: 100%;
      max-width: 400px;
      background: var(--bg-surface);
      border: 1px solid var(--border-subtle);
      border-radius: 12px;
      padding: 24px 20px;
      display: flex;
      flex-direction: column;
      align-items: center;
      text-align: center;
      gap: 14px;
    }

    .file-icon-box {
      width: 48px;
      height: 48px;
      border-radius: 10px;
      background: var(--bg-elevated);
      border: 1px solid var(--border-strong);
      color: var(--text-primary);
      display: flex;
      align-items: center;
      justify-content: center;
    }

    .file-title {
      font-size: 15px;
      font-weight: 600;
      color: var(--text-primary);
      word-break: break-word;
      line-height: 1.35;
    }

    .file-sub {
      font-family: var(--font-mono);
      font-size: 12px;
      color: var(--text-secondary);
    }

    .qr-frame {
      background: #ffffff;
      padding: 10px;
      border-radius: 10px;
      display: flex;
      align-items: center;
      justify-content: center;
    }

    .qr-frame img {
      width: min(184px, 48vw);
      height: min(184px, 48vw);
      display: block;
    }

    .file-actions {
      display: flex;
      flex-direction: column;
      gap: 8px;
      width: 100%;
    }

    .file-actions .btn {
      width: 100%;
      height: 40px;
      font-size: 13px;
    }

    /* QR Modal */
    .modal-overlay {
      position: fixed;
      inset: 0;
      background: rgba(0, 0, 0, 0.72);
      backdrop-filter: blur(4px);
      -webkit-backdrop-filter: blur(4px);
      z-index: 100;
      display: none;
      align-items: center;
      justify-content: center;
      padding: 16px;
    }

    .modal-card {
      width: 100%;
      max-width: 340px;
      max-height: 100%;
      overflow-y: auto;
      background: var(--bg-surface);
      border: 1px solid var(--border-strong);
      border-radius: 12px;
      padding: 16px;
      display: flex;
      flex-direction: column;
      gap: 12px;
    }

    .modal-header {
      display: flex;
      align-items: center;
      justify-content: space-between;
    }

    .modal-title {
      font-size: 14px;
      font-weight: 600;
    }

    .modal-tabs {
      display: flex;
      gap: 6px;
      flex-wrap: wrap;
    }

    .modal-tabs .segmented {
      flex: 1;
      justify-content: center;
    }

    .modal-tabs .seg-btn {
      flex: 1;
      justify-content: center;
    }

    .modal-qr-wrap {
      display: flex;
      justify-content: center;
    }

    .modal-url-row {
      display: flex;
      align-items: center;
      gap: 6px;
      background: var(--bg-canvas);
      border: 1px solid var(--border-subtle);
      border-radius: 6px;
      padding: 6px 8px;
    }

    .modal-url-text {
      flex: 1;
      min-width: 0;
      font-family: var(--font-mono);
      font-size: 11px;
      color: var(--text-secondary);
      white-space: nowrap;
      overflow: hidden;
      text-overflow: ellipsis;
    }

    /* Toast */
    .toast {
      position: fixed;
      left: 50%;
      bottom: calc(38px + env(safe-area-inset-bottom));
      transform: translateX(-50%) translateY(8px);
      background: var(--bg-elevated);
      border: 1px solid var(--border-strong);
      color: var(--text-primary);
      padding: 6px 12px;
      border-radius: 999px;
      font-size: 12px;
      opacity: 0;
      pointer-events: none;
      transition: opacity 0.16s ease, transform 0.16s ease;
      z-index: 200;
      white-space: nowrap;
    }

    .toast.is-visible {
      opacity: 1;
      transform: translateX(-50%) translateY(0);
    }

    /* Mobile Adjustments */
    @media (max-width: 640px) {
      .topbar {
        padding: 8px 12px;
        gap: 8px;
      }

      .brand-sep, .project-version {
        display: none;
      }

      .btn-label-mobile-hide {
        display: none;
      }

      .spec-strip {
        padding: 6px 12px;
        gap: 12px;
      }

      .artifact-bar {
        flex-direction: column;
        align-items: stretch;
        padding: 10px 12px;
        gap: 8px;
      }

      .artifact-actions {
        display: grid;
        grid-template-columns: auto 1fr;
        gap: 8px;
      }

      .artifact-actions .btn-primary {
        height: 40px;
        font-size: 13px;
      }

      .artifact-actions .btn:not(.btn-primary) {
        height: 40px;
      }

      .console-toolbar {
        padding: 6px 12px;
        gap: 6px;
      }

      .search-box {
        max-width: none;
      }

      .log-num {
        width: 36px;
        padding-right: 8px;
        font-size: 10.5px;
      }

      .log-row {
        padding-right: 12px;
      }

      .cursor-line {
        padding-left: 36px;
      }

      .statusbar {
        padding: 0 12px;
      }
    }
  </style>
</head>
<body>
  <div class="app-shell">
    <!-- Compact Minimalist Header -->
    <header class="topbar">
      <div class="brand-group">
        <div class="brand-mark" aria-hidden="true">
          <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><polyline points="4 17 10 11 4 5"/><line x1="12" y1="19" x2="20" y2="19"/></svg>
        </div>
        <span class="brand-title">FLANB</span>
        <span class="brand-sep">/</span>
        <div class="project-meta">
          <span id="metaProject" class="project-name">—</span>
          <span id="metaVersion" class="project-version"></span>
        </div>
      </div>

      <div class="topbar-actions">
        <div id="statusBadge" class="status-pill is-building">
          <span class="status-dot"></span>
          <span id="statusText">Connecting</span>
          <span id="statusTimer" style="display: none;"></span>
        </div>

        <button id="rebuildBtn" class="btn" type="button" style="display: none;" title="Trigger rebuild">
          <svg width="13" height="13" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><polyline points="23 4 23 10 17 10"/><path d="M20.49 15a9 9 0 1 1-2.12-9.36L23 10"/></svg>
          <span class="btn-label-mobile-hide">Rebuild</span>
        </button>

        <button id="headerQrBtn" class="btn btn-icon-only" type="button" title="Show QR Code" aria-label="Show QR Code">
          <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><rect x="3" y="3" width="7" height="7"/><rect x="14" y="3" width="7" height="7"/><rect x="14" y="14" width="7" height="7"/><rect x="3" y="14" width="7" height="7"/></svg>
        </button>
      </div>
    </header>

    <!-- Scrollable Build Spec Strip -->
    <div id="specStrip" class="spec-strip">
      <div class="spec-item"><span class="spec-key">Flavor</span><span id="metaFlavor" class="spec-val">default</span></div>
      <div class="spec-item"><span class="spec-key">Mode</span><span id="metaMode" class="spec-val">release</span></div>
      <div class="spec-item"><span class="spec-key">ABI</span><span id="metaAbi" class="spec-val">universal</span></div>
      <div class="spec-item"><span class="spec-key">Entry</span><span id="metaEntry" class="spec-val">lib/main.dart</span></div>
      <div id="cleanSpecItem" class="spec-item" style="display: none;"><span class="spec-key">Clean</span><span class="spec-val">yes</span></div>
      <div class="spec-item">
        <span class="spec-key">Endpoint</span>
        <button id="copyEndpointBtn" class="spec-link" type="button" title="Copy primary URL">—</button>
      </div>
    </div>

    <!-- Artifact Download Bar -->
    <div id="artifactBar" class="artifact-bar">
      <div class="artifact-info">
        <div class="artifact-icon" aria-hidden="true">
          <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M21 16V8a2 2 0 0 0-1-1.73l-7-4a2 2 0 0 0-2 0l-7 4A2 2 0 0 0 3 8v8a2 2 0 0 0 1 1.73l7 4a2 2 0 0 0 2 0l7-4A2 2 0 0 0 21 16z"/></svg>
        </div>
        <div class="artifact-text">
          <div id="artifactName" class="artifact-name">app-release.apk</div>
          <div id="artifactSub" class="artifact-sub">Ready for download</div>
        </div>
      </div>

      <div class="artifact-actions">
        <button id="copyDownloadBtn" class="btn" type="button" title="Copy direct APK download link">
          <svg width="13" height="13" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><rect x="9" y="9" width="13" height="13" rx="2" ry="2"/><path d="M5 15H4a2 2 0 0 1-2-2V4a2 2 0 0 1 2-2h9a2 2 0 0 1 2 2v1"/></svg>
          <span>Copy Link</span>
        </button>
        <a id="downloadBtn" href="/download" class="btn btn-primary">
          <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"><path d="M21 15v4a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-4"/><polyline points="7 10 12 15 17 10"/><line x1="12" y1="15" x2="12" y2="3"/></svg>
          <span>Download APK</span>
        </a>
      </div>
    </div>

    <!-- Custom File Sharer View -->
    <main id="fileSharerViewport" class="file-sharer-viewport">
      <div class="file-card">
        <div class="file-icon-box" aria-hidden="true">
          <svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><path d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z"/><polyline points="14 2 14 8 20 8"/></svg>
        </div>
        <div>
          <div id="shareFileName" class="file-title">File</div>
          <div id="shareFileSize" class="file-sub">0 B</div>
        </div>
        <div id="shareServerMode" class="spec-val" style="color: var(--text-muted);">Local LAN</div>
        <div class="qr-frame">
          <img id="shareQrImage" src="/qr" alt="Direct download QR code">
        </div>
        <div class="file-actions">
          <a id="fileDownloadBtn" href="/download" class="btn btn-primary">
            <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"><path d="M21 15v4a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-4"/><polyline points="7 10 12 15 17 10"/><line x1="12" y1="15" x2="12" y2="3"/></svg>
            <span>Download File</span>
          </a>
          <button id="shareCopyBtn" class="btn" type="button">Copy Direct Link</button>
        </div>
      </div>
    </main>

    <!-- Build Log Console -->
    <main id="consoleSection" class="console-section">
      <div class="console-toolbar">
        <div class="console-filters">
          <div class="segmented" role="tablist" aria-label="Log filter">
            <button class="seg-btn is-active" data-filter="all" type="button">
              All <span id="allCount" class="seg-count">0</span>
            </button>
            <button class="seg-btn" data-filter="errors" type="button">
              Errors <span id="errCount" class="seg-count">0</span>
            </button>
          </div>

          <div class="search-box">
            <svg class="search-icon" width="12" height="12" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><circle cx="11" cy="11" r="8"/><line x1="21" y1="21" x2="16.65" y2="16.65"/></svg>
            <input id="logSearch" class="search-input" type="search" placeholder="Filter logs (/)" autocomplete="off" spellcheck="false">
            <button id="searchClearBtn" class="search-clear" type="button" aria-label="Clear filter">×</button>
          </div>
        </div>

        <div class="console-tools">
          <button id="wrapBtn" class="btn btn-ghost tool-btn is-active" type="button" title="Toggle line wrap">Wrap</button>
          <button id="followBtn" class="btn btn-ghost tool-btn is-active" type="button" title="Auto-scroll to latest logs">Follow</button>
          <button id="copyLogsBtn" class="btn btn-ghost tool-btn" type="button" title="Copy visible logs">Copy</button>
          <button id="saveLogsBtn" class="btn btn-ghost tool-btn btn-label-mobile-hide" type="button" title="Download log file">Save</button>
          <button id="clearLogsBtn" class="btn btn-ghost tool-btn" type="button" title="Clear console view">Clear</button>
          <button id="soundBtn" class="btn btn-ghost tool-btn btn-icon-only" type="button" title="Toggle completion chime" aria-label="Toggle completion chime">
            <svg width="13" height="13" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><polygon points="11 5 6 9 2 9 2 15 6 15 11 19 11 5"/><line x1="23" y1="9" x2="17" y2="15"/><line x1="17" y1="9" x2="23" y2="15"/></svg>
          </button>
          <button id="notifyBtn" class="btn btn-ghost tool-btn btn-icon-only" type="button" style="display: none;" title="Enable desktop notifications" aria-label="Enable notifications">
            <svg width="13" height="13" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M18 8A6 6 0 0 0 6 8c0 7-3 9-3 9h18s-3-2-3-9"/><path d="M13.73 21a2 2 0 0 1-3.46 0"/></svg>
          </button>
        </div>
      </div>

      <div id="consoleViewport" class="console-viewport is-wrapped">
        <div id="logLines"></div>
        <div id="consoleEmpty" class="console-empty">Waiting for build output...</div>
        <div id="cursorLine" class="cursor-line" style="display: none;">
          <span class="cursor-block"></span>
        </div>
      </div>

      <button id="jumpBottomBtn" class="jump-bottom-btn" type="button">
        <span>Jump to latest</span>
        <svg width="12" height="12" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"><line x1="12" y1="5" x2="12" y2="19"/><polyline points="19 12 12 19 5 12"/></svg>
      </button>
    </main>

    <!-- Minimal Status Footer -->
    <footer class="statusbar">
      <div class="sse-indicator">
        <span id="sseDot" class="sse-dot"></span>
        <span id="sseText">Connecting</span>
      </div>
      <div>FLANB · Nirmal Yohannan</div>
    </footer>
  </div>

  <!-- QR Modal -->
  <div id="qrModal" class="modal-overlay" role="dialog" aria-modal="true" aria-labelledby="qrModalTitle">
    <div class="modal-card">
      <div class="modal-header">
        <span id="qrModalTitle" class="modal-title">Scan QR Code</span>
        <button id="closeQrModalBtn" class="btn btn-ghost btn-icon-only" type="button" aria-label="Close">×</button>
      </div>

      <div class="modal-tabs">
        <div class="segmented" id="qrPageTabs">
          <button class="seg-btn is-active" data-page="download" type="button">APK Download</button>
          <button class="seg-btn" data-page="dashboard" type="button">Dashboard</button>
        </div>
        <div class="segmented" id="qrNetworkTabs" style="display: none;">
          <button class="seg-btn is-active" data-target="tunnel" type="button">Tunnel</button>
          <button class="seg-btn" data-target="lan" type="button">LAN</button>
        </div>
      </div>

      <div class="modal-qr-wrap">
        <div class="qr-frame">
          <img id="qrModalImg" src="/qr" alt="QR Code">
        </div>
      </div>

      <div class="modal-url-row">
        <span id="qrTargetUrl" class="modal-url-text">—</span>
        <button id="copyQrUrlBtn" class="btn tool-btn" type="button">Copy</button>
      </div>
    </div>
  </div>

  <div id="toast" class="toast" role="status" aria-live="polite"></div>

  <script>
    (function () {
      // Fallback dynamic height for mobile browsers without dvh support
      function syncViewportHeight() {
        if (!window.CSS || !CSS.supports('height', '100dvh')) {
          document.documentElement.style.setProperty('--app-height', window.innerHeight + 'px');
        }
      }
      syncViewportHeight();
      window.addEventListener('resize', syncViewportHeight);
      if (window.visualViewport) {
        window.visualViewport.addEventListener('resize', syncViewportHeight);
      }

      // State
      const logs = []; // { index, text, level }
      let nextExpectedIndex = 0;
      let clearOffset = 0;
      let activeFilter = 'all';
      let searchQuery = '';
      let autoFollow = true;
      let wrapLines = true;
      let soundEnabled = false;
      let previousStatus = null;
      let currentStatusData = null;
      let qrPage = 'download';
      let qrTarget = 'auto';
      let toastTimer = null;
      let buildTimerInterval = null;

      // DOM refs
      const metaProject = document.getElementById('metaProject');
      const metaVersion = document.getElementById('metaVersion');
      const metaFlavor = document.getElementById('metaFlavor');
      const metaMode = document.getElementById('metaMode');
      const metaAbi = document.getElementById('metaAbi');
      const metaEntry = document.getElementById('metaEntry');
      const cleanSpecItem = document.getElementById('cleanSpecItem');
      const copyEndpointBtn = document.getElementById('copyEndpointBtn');
      const specStrip = document.getElementById('specStrip');

      const statusBadge = document.getElementById('statusBadge');
      const statusText = document.getElementById('statusText');
      const statusTimer = document.getElementById('statusTimer');
      const rebuildBtn = document.getElementById('rebuildBtn');
      const headerQrBtn = document.getElementById('headerQrBtn');

      const artifactBar = document.getElementById('artifactBar');
      const artifactName = document.getElementById('artifactName');
      const artifactSub = document.getElementById('artifactSub');
      const copyDownloadBtn = document.getElementById('copyDownloadBtn');

      const fileSharerViewport = document.getElementById('fileSharerViewport');
      const shareFileName = document.getElementById('shareFileName');
      const shareFileSize = document.getElementById('shareFileSize');
      const shareServerMode = document.getElementById('shareServerMode');
      const shareCopyBtn = document.getElementById('shareCopyBtn');

      const consoleSection = document.getElementById('consoleSection');
      const consoleViewport = document.getElementById('consoleViewport');
      const logLinesEl = document.getElementById('logLines');
      const consoleEmpty = document.getElementById('consoleEmpty');
      const cursorLine = document.getElementById('cursorLine');
      const jumpBottomBtn = document.getElementById('jumpBottomBtn');

      const allCountEl = document.getElementById('allCount');
      const errCountEl = document.getElementById('errCount');
      const logSearch = document.getElementById('logSearch');
      const searchClearBtn = document.getElementById('searchClearBtn');
      const wrapBtn = document.getElementById('wrapBtn');
      const followBtn = document.getElementById('followBtn');
      const copyLogsBtn = document.getElementById('copyLogsBtn');
      const saveLogsBtn = document.getElementById('saveLogsBtn');
      const clearLogsBtn = document.getElementById('clearLogsBtn');
      const soundBtn = document.getElementById('soundBtn');
      const notifyBtn = document.getElementById('notifyBtn');

      const sseDot = document.getElementById('sseDot');
      const sseText = document.getElementById('sseText');

      const qrModal = document.getElementById('qrModal');
      const closeQrModalBtn = document.getElementById('closeQrModalBtn');
      const qrNetworkTabs = document.getElementById('qrNetworkTabs');
      const qrModalImg = document.getElementById('qrModalImg');
      const qrTargetUrl = document.getElementById('qrTargetUrl');
      const copyQrUrlBtn = document.getElementById('copyQrUrlBtn');
      const toastEl = document.getElementById('toast');

      function showToast(msg) {
        toastEl.textContent = msg;
        toastEl.classList.add('is-visible');
        clearTimeout(toastTimer);
        toastTimer = setTimeout(() => toastEl.classList.remove('is-visible'), 2000);
      }

      async function copyText(text, successMsg) {
        if (!text) return;
        try {
          if (navigator.clipboard && window.isSecureContext) {
            await navigator.clipboard.writeText(text);
          } else {
            const ta = document.createElement('textarea');
            ta.value = text;
            ta.style.position = 'fixed';
            ta.style.opacity = '0';
            document.body.appendChild(ta);
            ta.select();
            document.execCommand('copy');
            document.body.removeChild(ta);
          }
          showToast(successMsg || 'Copied');
        } catch (_) {
          showToast('Copy failed');
        }
      }

      function formatBytes(bytes) {
        if (!bytes || bytes <= 0) return '0 B';
        const units = ['B', 'KB', 'MB', 'GB'];
        const i = Math.min(Math.floor(Math.log(bytes) / Math.log(1024)), units.length - 1);
        return (bytes / Math.pow(1024, i)).toFixed(i === 0 ? 0 : 1) + ' ' + units[i];
      }

      function formatDuration(ms) {
        if (ms == null || ms < 0) return '';
        const totalSec = Math.floor(ms / 1000);
        const mins = Math.floor(totalSec / 60);
        const secs = totalSec % 60;
        if (mins === 0) return secs + 's';
        return String(mins).padStart(2, '0') + ':' + String(secs).padStart(2, '0');
      }

      function classifyLine(text) {
        const lower = text.toLowerCase();
        if (
          text.startsWith('[ERR]') ||
          lower.includes('error:') ||
          lower.includes('exception:') ||
          lower.includes('build failed') ||
          lower.startsWith('✗')
        ) {
          return 'error';
        }
        if (text.startsWith('⚠') || lower.includes('warning:')) {
          return 'warn';
        }
        if (text.includes('✓') || lower.includes('finished successfully') || lower.includes('finished cleanly')) {
          return 'success';
        }
        if (text.startsWith('▶') || text.startsWith('---') || text.startsWith('📁') || text.startsWith('🧹')) {
          return 'meta';
        }
        return 'normal';
      }

      function matchesFilter(entry) {
        if (entry.index < clearOffset) return false;
        if (activeFilter === 'errors' && entry.level !== 'error') return false;
        if (searchQuery && !entry.text.toLowerCase().includes(searchQuery)) return false;
        return true;
      }

      function createLogRow(entry) {
        const row = document.createElement('div');
        row.className = 'log-row' + (entry.level !== 'normal' ? ' is-' + entry.level : '');

        const num = document.createElement('span');
        num.className = 'log-num';
        num.textContent = String(entry.index + 1);

        const text = document.createElement('span');
        text.className = 'log-text';
        text.textContent = entry.text || ' ';

        row.appendChild(num);
        row.appendChild(text);
        return row;
      }

      function updateLogCounters() {
        let visibleAll = 0;
        let visibleErr = 0;
        for (let i = clearOffset; i < logs.length; i++) {
          visibleAll++;
          if (logs[i].level === 'error') visibleErr++;
        }
        allCountEl.textContent = String(visibleAll);
        errCountEl.textContent = String(visibleErr);
        errCountEl.classList.toggle('has-errors', visibleErr > 0);
      }

      function renderAllLogs() {
        const frag = document.createDocumentFragment();
        let count = 0;
        for (let i = clearOffset; i < logs.length; i++) {
          if (matchesFilter(logs[i])) {
            frag.appendChild(createLogRow(logs[i]));
            count++;
          }
        }
        logLinesEl.textContent = '';
        logLinesEl.appendChild(frag);
        consoleEmpty.style.display = count === 0 ? 'block' : 'none';
        if (count === 0 && logs.length > clearOffset) {
          consoleEmpty.textContent = 'No log lines match the active filter.';
        } else if (count === 0) {
          consoleEmpty.textContent = 'Waiting for build output...';
        }
        updateLogCounters();
        if (autoFollow) scrollToBottom();
      }

      function addLogAt(index, text) {
        if (index < nextExpectedIndex) return;
        // Fill any unexpected gap cleanly
        while (nextExpectedIndex < index) {
          logs.push({ index: nextExpectedIndex, text: '', level: 'normal' });
          nextExpectedIndex++;
        }
        const entry = {
          index: index,
          text: text == null ? '' : String(text),
          level: classifyLine(text == null ? '' : String(text)),
        };
        logs.push(entry);
        nextExpectedIndex = index + 1;

        updateLogCounters();
        if (matchesFilter(entry)) {
          consoleEmpty.style.display = 'none';
          logLinesEl.appendChild(createLogRow(entry));
          if (autoFollow) scrollToBottom();
        }
      }

      function scrollToBottom() {
        consoleViewport.scrollTop = consoleViewport.scrollHeight;
      }

      function setAutoFollow(enabled) {
        autoFollow = enabled;
        followBtn.classList.toggle('is-active', enabled);
        jumpBottomBtn.style.display = enabled ? 'none' : 'inline-flex';
        if (enabled) scrollToBottom();
      }

      consoleViewport.addEventListener('scroll', () => {
        const distanceFromBottom =
          consoleViewport.scrollHeight - consoleViewport.scrollTop - consoleViewport.clientHeight;
        if (distanceFromBottom > 48 && autoFollow) {
          setAutoFollow(false);
        } else if (distanceFromBottom <= 16 && !autoFollow) {
          setAutoFollow(true);
        }
      });

      jumpBottomBtn.addEventListener('click', () => setAutoFollow(true));

      followBtn.addEventListener('click', () => setAutoFollow(!autoFollow));

      wrapBtn.addEventListener('click', () => {
        wrapLines = !wrapLines;
        wrapBtn.classList.toggle('is-active', wrapLines);
        consoleViewport.classList.toggle('is-wrapped', wrapLines);
      });

      clearLogsBtn.addEventListener('click', () => {
        clearOffset = logs.length;
        renderAllLogs();
      });

      copyLogsBtn.addEventListener('click', () => {
        const visibleText = logs
          .filter(matchesFilter)
          .map((e) => e.text)
          .join('\n');
        if (!visibleText) {
          showToast('No logs to copy');
          return;
        }
        copyText(visibleText, 'Logs copied');
      });

      saveLogsBtn.addEventListener('click', () => {
        const content = logs.slice(clearOffset).map((e) => e.text).join('\n');
        if (!content) {
          showToast('No logs to download');
          return;
        }
        const blob = new Blob([content], { type: 'text/plain;charset=utf-8' });
        const url = URL.createObjectURL(blob);
        const a = document.createElement('a');
        a.href = url;
        a.download = 'flanb-build-' + new Date().toISOString().replace(/[:.]/g, '-') + '.log';
        document.body.appendChild(a);
        a.click();
        document.body.removeChild(a);
        URL.revokeObjectURL(url);
      });

      document.querySelectorAll('#consoleSection .segmented .seg-btn').forEach((btn) => {
        btn.addEventListener('click', () => {
          document.querySelectorAll('#consoleSection .segmented .seg-btn').forEach((b) =>
            b.classList.remove('is-active')
          );
          btn.classList.add('is-active');
          activeFilter = btn.getAttribute('data-filter') || 'all';
          renderAllLogs();
        });
      });

      logSearch.addEventListener('input', () => {
        searchQuery = logSearch.value.trim().toLowerCase();
        searchClearBtn.style.display = searchQuery ? 'block' : 'none';
        renderAllLogs();
      });

      searchClearBtn.addEventListener('click', () => {
        logSearch.value = '';
        searchQuery = '';
        searchClearBtn.style.display = 'none';
        renderAllLogs();
      });

      // Keyboard shortcut '/' for log search, 'Escape' to close modal
      document.addEventListener('keydown', (e) => {
        if (e.key === 'Escape' && qrModal.style.display === 'flex') {
          qrModal.style.display = 'none';
          return;
        }
        if (e.key === '/' && document.activeElement !== logSearch && qrModal.style.display !== 'flex') {
          if (consoleSection.style.display !== 'none') {
            e.preventDefault();
            logSearch.focus();
          }
        }
      });

      // Completion chime via Web Audio API
      function playChime(isSuccess) {
        if (!soundEnabled) return;
        try {
          const AudioCtx = window.AudioContext || window.webkitAudioContext;
          if (!AudioCtx) return;
          const ctx = new AudioCtx();
          const now = ctx.currentTime;
          const freqs = isSuccess ? [587.33, 880] : [330, 220];
          freqs.forEach((f, idx) => {
            const osc = ctx.createOscillator();
            const gain = ctx.createGain();
            osc.type = 'sine';
            osc.frequency.setValueAtTime(f, now + idx * 0.11);
            gain.gain.setValueAtTime(0.06, now + idx * 0.11);
            gain.gain.exponentialRampToValueAtTime(0.0001, now + idx * 0.11 + 0.18);
            osc.connect(gain);
            gain.connect(ctx.destination);
            osc.start(now + idx * 0.11);
            osc.stop(now + idx * 0.11 + 0.2);
          });
        } catch (_) {}
      }

      soundBtn.addEventListener('click', () => {
        soundEnabled = !soundEnabled;
        soundBtn.classList.toggle('is-active', soundEnabled);
        soundBtn.innerHTML = soundEnabled
          ? '<svg width="13" height="13" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><polygon points="11 5 6 9 2 9 2 15 6 15 11 19 11 5"/><path d="M15.54 8.46a5 5 0 0 1 0 7.07"/><path d="M19.07 4.93a10 10 0 0 1 0 14.14"/></svg>'
          : '<svg width="13" height="13" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><polygon points="11 5 6 9 2 9 2 15 6 15 11 19 11 5"/><line x1="23" y1="9" x2="17" y2="15"/><line x1="17" y1="9" x2="23" y2="15"/></svg>';
        showToast(soundEnabled ? 'Completion chime on' : 'Completion chime off');
      });

      // Browser Notifications (only shown on secure contexts where browsers allow it)
      function updateNotifyBtn() {
        if (!('Notification' in window) || !window.isSecureContext) {
          notifyBtn.style.display = 'none';
          return;
        }
        notifyBtn.style.display = 'inline-flex';
        const perm = Notification.permission;
        notifyBtn.classList.toggle('is-active', perm === 'granted');
        notifyBtn.style.color = perm === 'granted' ? 'var(--green)' : (perm === 'denied' ? 'var(--red)' : '');
        notifyBtn.title = perm === 'granted'
          ? 'Desktop notifications enabled'
          : (perm === 'denied' ? 'Notifications blocked in browser settings' : 'Enable desktop notifications');
      }

      notifyBtn.addEventListener('click', async () => {
        if ('Notification' in window && Notification.permission === 'default') {
          await Notification.requestPermission();
          updateNotifyBtn();
        } else if (Notification.permission === 'granted') {
          showToast('Notifications active');
        } else {
          showToast('Blocked in browser settings');
        }
      });

      function sendWebNotification(title, body) {
        if ('Notification' in window && window.isSecureContext && Notification.permission === 'granted') {
          try {
            new Notification(title, { body, tag: 'flanb-build' });
          } catch (_) {}
        }
      }

      function getPrimaryBaseUrl(data) {
        if (!data) return window.location.origin;
        if (data.tunnelUrl) return data.tunnelUrl;
        if (data.primaryLanUrl) return data.primaryLanUrl;
        return window.location.origin;
      }

      function resolveQrUrl(data) {
        const hasTunnel = !!(data && data.tunnelUrl);
        const hasLan = !!(data && data.primaryLanUrl);
        let base;
        if (qrTarget === 'lan' && hasLan) {
          base = data.primaryLanUrl;
        } else if (qrTarget === 'tunnel' && hasTunnel) {
          base = data.tunnelUrl;
        } else {
          base = getPrimaryBaseUrl(data);
        }
        return qrPage === 'dashboard' ? base : base + '/download';
      }

      function refreshQrModal() {
        const data = currentStatusData;
        const hasBoth = !!(data && data.tunnelUrl && data.primaryLanUrl);
        qrNetworkTabs.style.display = hasBoth ? 'inline-flex' : 'none';
        if (hasBoth && qrTarget === 'auto') {
          qrTarget = 'tunnel';
        }
        qrNetworkTabs.querySelectorAll('.seg-btn').forEach((b) => {
          b.classList.toggle('is-active', b.getAttribute('data-target') === qrTarget);
        });
        document.querySelectorAll('#qrPageTabs .seg-btn').forEach((b) => {
          b.classList.toggle('is-active', b.getAttribute('data-page') === qrPage);
        });

        const url = resolveQrUrl(data);
        qrTargetUrl.textContent = url;
        qrModalImg.src = '/qr?url=' + encodeURIComponent(url);
      }

      headerQrBtn.addEventListener('click', () => {
        refreshQrModal();
        qrModal.style.display = 'flex';
      });

      closeQrModalBtn.addEventListener('click', () => {
        qrModal.style.display = 'none';
      });

      qrModal.addEventListener('click', (e) => {
        if (e.target === qrModal) qrModal.style.display = 'none';
      });

      document.querySelectorAll('#qrPageTabs .seg-btn').forEach((btn) => {
        btn.addEventListener('click', () => {
          qrPage = btn.getAttribute('data-page') || 'download';
          refreshQrModal();
        });
      });

      qrNetworkTabs.querySelectorAll('.seg-btn').forEach((btn) => {
        btn.addEventListener('click', () => {
          qrTarget = btn.getAttribute('data-target') || 'tunnel';
          refreshQrModal();
        });
      });

      copyQrUrlBtn.addEventListener('click', () => {
        copyText(qrTargetUrl.textContent, 'URL copied');
      });

      copyEndpointBtn.addEventListener('click', () => {
        const url = getPrimaryBaseUrl(currentStatusData);
        copyText(url, 'Endpoint URL copied');
      });

      copyDownloadBtn.addEventListener('click', () => {
        const url = getPrimaryBaseUrl(currentStatusData) + '/download';
        copyText(url, 'Download URL copied');
      });

      shareCopyBtn.addEventListener('click', () => {
        const url = getPrimaryBaseUrl(currentStatusData) + '/download';
        copyText(url, 'Download URL copied');
      });

      rebuildBtn.addEventListener('click', async () => {
        rebuildBtn.disabled = true;
        try {
          const res = await fetch('/api/rebuild', { method: 'POST' });
          const body = await res.json();
          if (res.ok && body.ok) {
            showToast('Rebuild started');
            fetchStatus();
          } else {
            showToast(body.error || 'Rebuild unavailable');
            rebuildBtn.disabled = false;
          }
        } catch (_) {
          showToast('Failed to trigger rebuild');
          rebuildBtn.disabled = false;
        }
      });

      function updateBuildTimer(data) {
        clearInterval(buildTimerInterval);
        const status = (data.status || '').toLowerCase();
        if (status === 'building' && data.buildStartTime) {
          const tick = () => {
            statusTimer.style.display = 'inline';
            statusTimer.textContent = formatDuration(Date.now() - data.buildStartTime);
          };
          tick();
          buildTimerInterval = setInterval(tick, 1000);
        } else if ((status === 'success' || status === 'serving') && data.buildStartTime && data.buildEndTime) {
          statusTimer.style.display = 'inline';
          statusTimer.textContent = formatDuration(data.buildEndTime - data.buildStartTime);
        } else {
          statusTimer.style.display = 'none';
          statusTimer.textContent = '';
        }
      }

      function updateStatus(data) {
        currentStatusData = data;
        const isSharing = !!data.isFileSharing;

        metaProject.textContent = data.projectName || 'FLANB';
        metaVersion.textContent = (!isSharing && data.projectVersion) ? 'v' + data.projectVersion : '';

        if (isSharing) {
          specStrip.style.display = 'none';
          artifactBar.style.display = 'none';
          consoleSection.style.display = 'none';
          fileSharerViewport.style.display = 'flex';
          rebuildBtn.style.display = 'none';

          shareFileName.textContent = data.fileName || 'Shared File';
          shareFileSize.textContent = formatBytes(data.fileSize);
          shareServerMode.textContent = data.tunnelUrl
            ? 'Public Tunnel · ' + data.tunnelUrl
            : 'Local LAN · ' + (data.primaryLanUrl || window.location.origin);

          statusBadge.className = 'status-pill is-ready';
          statusText.textContent = 'Sharing';
          statusTimer.style.display = 'none';
          document.title = (data.fileName || 'File') + ' — FLANB';
          return;
        }

        specStrip.style.display = 'flex';
        fileSharerViewport.style.display = 'none';
        consoleSection.style.display = 'flex';

        metaFlavor.textContent = data.flavor || 'default';
        metaMode.textContent = (data.mode || 'release').toLowerCase();
        metaAbi.textContent = data.abi || 'universal';
        metaEntry.textContent = data.entryPoint || 'lib/main.dart';
        cleanSpecItem.style.display = data.cleanBuild ? 'inline-flex' : 'none';
        copyEndpointBtn.textContent = getPrimaryBaseUrl(data);

        const currentStatus = (data.status || 'idle').toLowerCase();

        // Transition alerts
        if (previousStatus && previousStatus !== currentStatus) {
          const name = data.projectName || 'Project';
          if (currentStatus === 'success' || currentStatus === 'serving') {
            sendWebNotification('Build Ready — ' + name, 'APK is built and ready to download.');
            playChime(true);
          } else if (currentStatus === 'failed') {
            sendWebNotification('Build Failed — ' + name, 'Check the FLANB build console for errors.');
            playChime(false);
          }
        }
        previousStatus = currentStatus;

        rebuildBtn.style.display = data.canRebuild ? 'inline-flex' : 'none';
        rebuildBtn.disabled = currentStatus === 'building';

        statusBadge.className = 'status-pill';
        if (currentStatus === 'building') {
          statusBadge.classList.add('is-building');
          statusText.textContent = 'Building';
          cursorLine.style.display = 'flex';
          artifactBar.style.display = 'none';
          document.title = '[Building] ' + (data.projectName || 'FLANB');
        } else if (currentStatus === 'success' || currentStatus === 'serving') {
          statusBadge.classList.add('is-ready');
          statusText.textContent = 'Ready';
          cursorLine.style.display = 'none';
          if (data.apkAvailable) {
            artifactBar.style.display = 'flex';
            artifactName.textContent = data.apkName || 'app.apk';
            const sizePart = data.apkSize ? formatBytes(data.apkSize) : '';
            const durPart = (data.buildStartTime && data.buildEndTime)
              ? 'Built in ' + formatDuration(data.buildEndTime - data.buildStartTime)
              : '';
            artifactSub.textContent = [sizePart, durPart].filter(Boolean).join(' · ') || 'Ready for download';
          } else {
            artifactBar.style.display = 'none';
          }
          document.title = '[Ready] ' + (data.projectName || 'FLANB');
        } else if (currentStatus === 'failed') {
          statusBadge.classList.add('is-failed');
          statusText.textContent = 'Failed';
          cursorLine.style.display = 'none';
          artifactBar.style.display = 'none';
          document.title = '[Failed] ' + (data.projectName || 'FLANB');
        } else {
          statusText.textContent = currentStatus;
          cursorLine.style.display = 'none';
          artifactBar.style.display = 'none';
          document.title = (data.projectName || 'FLANB') + ' — FLANB';
        }

        updateBuildTimer(data);
        if (qrModal.style.display === 'flex') {
          refreshQrModal();
        }
      }

      async function fetchLogHistory() {
        try {
          const res = await fetch('/api/logs');
          if (!res.ok) return;
          const arr = await res.json();
          if (Array.isArray(arr) && arr.length > nextExpectedIndex) {
            for (let i = nextExpectedIndex; i < arr.length; i++) {
              addLogAt(i, arr[i]);
            }
          }
        } catch (_) {}
      }

      function connectSse() {
        if (window.activeEventSource) {
          try { window.activeEventSource.close(); } catch (_) {}
        }
        const es = new EventSource('/logs');
        window.activeEventSource = es;

        es.onopen = () => {
          sseDot.className = 'sse-dot is-live';
          sseText.textContent = 'Live stream';
        };

        es.onmessage = (event) => {
          sseDot.className = 'sse-dot is-live';
          sseText.textContent = 'Live stream';
          const parsedId = event.lastEventId !== '' ? parseInt(event.lastEventId, 10) : NaN;
          const idx = Number.isFinite(parsedId) ? parsedId : nextExpectedIndex;
          addLogAt(idx, event.data);
        };

        es.onerror = () => {
          sseDot.className = 'sse-dot is-reconnecting';
          sseText.textContent = 'Reconnecting';
          fetchLogHistory();
        };
      }

      async function fetchStatus() {
        try {
          const res = await fetch('/status');
          if (res.ok) {
            const data = await res.json();
            updateStatus(data);
          }
        } catch (_) {}
      }

      updateNotifyBtn();
      fetchLogHistory();
      connectSse();
      fetchStatus();
      setInterval(fetchStatus, 2000);
      setInterval(fetchLogHistory, 5000);
    })();
  </script>
</body>
</html>
''';
