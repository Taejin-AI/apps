(function () {
  const cfg = window.APP_CONFIG || {};
  const configured = cfg.SUPABASE_URL && !cfg.SUPABASE_URL.includes('YOUR-PROJECT');

  const App = {
    cfg,
    configured,
    sb: configured
      ? window.supabase.createClient(cfg.SUPABASE_URL, cfg.SUPABASE_ANON_KEY, {
          realtime: { params: { eventsPerSecond: 5 } },
        })
      : null,

    channelName(slug) { return 'room-' + slug; },

    toast(msg, ms = 1600) {
      let el = document.getElementById('toast');
      if (!el) { el = document.createElement('div'); el.id = 'toast'; document.body.appendChild(el); }
      el.textContent = msg;
      el.classList.add('show');
      clearTimeout(el._t);
      el._t = setTimeout(() => el.classList.remove('show'), ms);
    },

    async copy(text) {
      try {
        if (navigator.clipboard && window.isSecureContext) {
          await navigator.clipboard.writeText(text);
          return true;
        }
      } catch (e) { /* fall through */ }
      // 구형 브라우저/인앱 브라우저용
      const ta = document.createElement('textarea');
      ta.value = text;
      ta.setAttribute('readonly', '');
      ta.style.position = 'fixed'; ta.style.top = '0'; ta.style.left = '0';
      ta.style.opacity = '0'; ta.style.fontSize = '16px';
      document.body.appendChild(ta);
      const range = document.createRange();
      range.selectNodeContents(ta);
      const sel = window.getSelection();
      sel.removeAllRanges(); sel.addRange(range);
      ta.setSelectionRange(0, text.length);
      let ok = false;
      try { ok = document.execCommand('copy'); } catch (e) { ok = false; }
      sel.removeAllRanges();
      document.body.removeChild(ta);
      return ok;
    },

    size(n) {
      if (n == null) return '';
      if (n < 1024) return n + ' B';
      if (n < 1024 * 1024) return (n / 1024).toFixed(0) + ' KB';
      return (n / 1024 / 1024).toFixed(1) + ' MB';
    },

    ext(name) { const m = /\.([^.]+)$/.exec(name || ''); return m ? m[1].toLowerCase() : ''; },

    fileKind(name, mime) {
      const e = App.ext(name);
      if ((mime || '').startsWith('image/') || ['png', 'jpg', 'jpeg', 'gif', 'webp', 'heic'].includes(e)) return 'image';
      if (e === 'pdf') return 'pdf';
      if (['xls', 'xlsx', 'csv'].includes(e)) return 'xls';
      if (['hwp', 'hwpx'].includes(e)) return 'hwp';
      if (['doc', 'docx'].includes(e)) return 'doc';
      if (['ppt', 'pptx'].includes(e)) return 'ppt';
      if (['zip', '7z'].includes(e)) return 'zip';
      return 'file';
    },

    publicUrl(path, downloadName) {
      const opts = downloadName ? { download: downloadName } : undefined;
      return App.sb.storage.from(cfg.BUCKET).getPublicUrl(path, opts).data.publicUrl;
    },

    time(iso) {
      const d = new Date(iso);
      return d.toLocaleTimeString('ko-KR', { hour: '2-digit', minute: '2-digit' });
    },

    esc(s) {
      return String(s ?? '').replace(/[&<>"']/g, c => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]));
    },

    randomSlug(len = 16) {
      const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZabcdefghijkmnopqrstuvwxyz23456789';
      const buf = new Uint32Array(len);
      crypto.getRandomValues(buf);
      return Array.from(buf, x => chars[x % chars.length]).join('');
    },

    studentUrl(slug) {
      const base = location.href.replace(/[?#].*$/, '').replace(/[^/]*$/, '');
      return base + '?r=' + encodeURIComponent(slug);
    },
  };

  window.App = App;
})();
