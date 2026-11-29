/*
 *  XWay48 — Native Wayland & Multi-OS HP 48SX/48GX Saturn Calculator Emulator
 *  Copyright (C) 2026 Sergio Melas <sergiomelas@gmail.com>
 *
 *  Zone 3A: Embedded Multilingual User Guide (Dark/Light Markdown + Online Auto-Translator)
 */

namespace XWay48 {
    public class UserGuide : Object {
        private static string detect_system_lang () {
            string[] env_vars = { "LANGUAGE", "LC_ALL", "LC_MESSAGES", "LANG" };
            string? raw = null;
            foreach (unowned string key in env_vars) {
                unowned string? val = Environment.get_variable (key);
                if (val != null && val.length > 0 && val != "C" && val != "POSIX") {
                    raw = val.split (":")[0];
                    break;
                }
            }
            if (raw == null) {
                var langs = Intl.get_language_names ();
                foreach (unowned string l in langs) {
                    if (l != "C" && l != "POSIX" && l.length >= 2) {
                        raw = l;
                        break;
                    }
                }
            }
            if (raw == null || raw.length < 2)
                return "en";

            string norm = raw.split (".")[0].split ("@")[0].replace ("_", "-");
            string low = norm.down ();
            if (low.has_prefix ("zh"))
                return "zh-CN";
            if (low.has_prefix ("pt-br"))
                return "pt";
            string base_code = low.split ("-")[0];
            if (base_code.length == 2)
                return base_code;
            return "en";
        }

        private static string render_icon_b64 () {
            try {
                var pix = X48Native.render_app_icon (64);
                uint8[] png_bytes;
                if (pix.save_to_buffer (out png_bytes, "png")) {
                    return Base64.encode (png_bytes);
                }
            } catch (Error e) {
            }
            return "";
        }

        public static void open (Gtk.Window? parent) {
            string guide_b64 = "";
            try {
                var bytes = GLib.resources_lookup_data ("/io/github/sergiomelas/xway48/doc/USER_GUIDE.md",
                                                        GLib.ResourceLookupFlags.NONE);
                if (bytes != null) {
                    unowned uint8[] data = bytes.get_data ();
                    guide_b64 = GLib.Base64.encode (data);
                }
            } catch (Error e) {
                var dlg = new Gtk.MessageDialog (parent,
                                                 Gtk.DialogFlags.MODAL | Gtk.DialogFlags.DESTROY_WITH_PARENT,
                                                 Gtk.MessageType.ERROR,
                                                 Gtk.ButtonsType.CLOSE,
                                                 _("Embedded User Guide resource missing: %s"), e.message);
                dlg.run ();
                dlg.destroy ();
                return;
            }
            if (guide_b64 == "")
                return;

            string icon_b64 = render_icon_b64 ();
            string sys_lang = detect_system_lang ();

            string cache_dir = Path.build_filename (Environment.get_user_cache_dir (), "xway48");
            DirUtils.create_with_parents (cache_dir, 0755);
            string html_path = Path.build_filename (cache_dir, "xway48_user_guide.html");

            /* Extract embedded offline banner & headless LCD PNGs beside the HTML file */
            bool has_local_banner = false;
            try {
                var bbytes = GLib.resources_lookup_data ("/io/github/sergiomelas/xway48/doc/alpha_banner.jpg",
                                                         GLib.ResourceLookupFlags.NONE);
                if (bbytes != null) {
                    string banner_dst = Path.build_filename (cache_dir, "alpha_banner.jpg");
                    FileUtils.set_data (banner_dst, bbytes.get_data ());
                    has_local_banner = true;
                }
            } catch (Error e) {
            }

            try {
                string pics_res_dir = "/io/github/sergiomelas/xway48/doc/User Guide Generated Pictures";
                string[] children = GLib.resources_enumerate_children (pics_res_dir,
                                                                       GLib.ResourceLookupFlags.NONE);
                if (children.length > 0) {
                    string pics_dst_dir = Path.build_filename (cache_dir, "User Guide Generated Pictures");
                    DirUtils.create_with_parents (pics_dst_dir, 0755);
                    foreach (unowned string fname in children) {
                        if (!fname.has_suffix (".png"))
                            continue;
                        try {
                            var pbytes = GLib.resources_lookup_data (pics_res_dir + "/" + fname,
                                                                     GLib.ResourceLookupFlags.NONE);
                            if (pbytes != null) {
                                string dst = Path.build_filename (pics_dst_dir, fname);
                                FileUtils.set_data (dst, pbytes.get_data ());
                            }
                        } catch (Error e) {
                        }
                    }
                }
            } catch (Error e) {
            }

            var builder = new StringBuilder ();
            builder.append ("""<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>XWay48 — User Guide</title>
""");
            if (icon_b64.length > 0) {
                builder.append ("  <link rel=\"icon\" type=\"image/png\" href=\"data:image/png;base64,");
                builder.append (icon_b64);
                builder.append ("\">\n");
            }
            builder.append ("""  <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/github-markdown-css/5.5.1/github-markdown.min.css">
  <style>
    body {
      box-sizing: border-box;
      min-width: 200px;
      max-width: 980px;
      margin: 0 auto;
      padding: 36px 40px 64px 40px;
      background-color: #0d1117;
      color: #c9d1d9;
      font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", "Noto Sans", Helvetica, Arial, sans-serif;
      scroll-behavior: smooth;
    }
    @media (prefers-color-scheme: light) {
      body { background-color: #ffffff; color: #24292f; }
    }
    .markdown-body {
      background-color: transparent !important;
    }
    .mermaid {
      background: rgba(255, 255, 255, 0.03);
      border: 1px solid rgba(255, 255, 255, 0.1);
      border-radius: 8px;
      padding: 20px;
      text-align: center;
      margin: 24px 0;
      overflow-x: auto;
    }
    h1, h2, h3, h4, h5, h6 {
      scroll-margin-top: 24px;
    }
    #xw-top-bar {
      display: flex;
      align-items: center;
      justify-content: space-between;
      flex-wrap: wrap;
      gap: 12px;
      margin-bottom: 20px;
      padding: 10px 16px;
      border-radius: 10px;
      background: rgba(128, 128, 128, 0.10);
      border: 1px solid rgba(128, 128, 128, 0.22);
      font-size: 13px;
    }
    #xw-brand {
      display: flex;
      align-items: center;
      gap: 10px;
      font-weight: 700;
      font-size: 15px;
    }
    #xw-brand img {
      width: 28px;
      height: 28px;
      border-radius: 6px;
    }
    #xw-lang-controls {
      display: flex;
      align-items: center;
      gap: 10px;
    }
    #xw-lang-select {
      padding: 4px 10px;
      border-radius: 6px;
      border: 1px solid rgba(128, 128, 128, 0.35);
      background: inherit;
      color: inherit;
      font-weight: 600;
      cursor: pointer;
    }
    #xw-trans-status {
      opacity: 0.78;
      font-size: 12px;
    }
  </style>
  <script src="https://cdn.jsdelivr.net/npm/marked/marked.min.js"></script>
  <script src="https://cdn.jsdelivr.net/npm/mermaid@10/dist/mermaid.min.js"></script>
  <script src="https://res.zvo.cn/translate/translate.js" async onerror="this.remove()"></script>
</head>
<body class="markdown-body">
  <div id="xw-top-bar" class="notranslate" translate="no">
    <div id="xw-brand">
""");
            if (icon_b64.length > 0) {
                builder.append ("      <img src=\"data:image/png;base64,");
                builder.append (icon_b64);
                builder.append ("\" alt=\"XWay48\">\n");
            }
            builder.append ("""      <span>XWay48 User Guide</span>
    </div>
    <div id="xw-lang-controls">
      <span id="xw-trans-status">🌐 Language:</span>
      <select id="xw-lang-select" aria-label="Language">
        <option value="en">English (Original)</option>
        <option value="it">Italiano</option>
        <option value="es">Español</option>
        <option value="fr">Français</option>
        <option value="de">Deutsch</option>
        <option value="pt">Português</option>
        <option value="ca">Català</option>
        <option value="uk">Українська</option>
        <option value="ru">Русский</option>
        <option value="zh-CN">中文 (简体)</option>
        <option value="ja">日本語</option>
      </select>
    </div>
  </div>
  <div id="content">Loading XWay48 User Guide...</div>
  <script>
    const INITIAL_LANG = '""");
            builder.append (sys_lang);
            builder.append ("""';
    const HAS_LOCAL_BANNER = """);
            builder.append (has_local_banner ? "true" : "false");
            builder.append (""";
    const b64 = '""");
            builder.append (guide_b64);
            builder.append ("""';
    const bytes = Uint8Array.from(atob(b64), c => c.charCodeAt(0));
    const md = new TextDecoder().decode(bytes);

    function escapeHtml(str) {
      return str.replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;");
    }

    function slugify(text) {
      return text.toLowerCase()
        .replace(/<[^>]*>/g, '')
        .replace(/[^\w\s-]/g, '')
        .trim()
        .replace(/\s+/g, '-');
    }

    try {
      if (typeof marked !== 'undefined') {
        const isDark = window.matchMedia && window.matchMedia('(prefers-color-scheme: dark)').matches;
        if (typeof mermaid !== 'undefined') {
          mermaid.initialize({ startOnLoad: false, theme: isDark ? 'dark' : 'default' });
        }

        const renderer = new marked.Renderer();
        const origCode = renderer.code.bind(renderer);
        renderer.code = function(token, lang, escaped) {
          let codeText = typeof token === 'object' && token !== null ? token.text : token;
          let codeLang = typeof token === 'object' && token !== null ? token.lang : lang;
          if (codeLang === 'mermaid') {
            return '<pre class="mermaid notranslate" translate="no">' + codeText + '</pre>';
          }
          return origCode(token, lang, escaped);
        };

        marked.setOptions({ renderer: renderer });
        const contentDiv = document.getElementById('content');
        contentDiv.innerHTML = marked.parse(md);

        contentDiv.querySelectorAll('img').forEach(img => {
          const src = img.getAttribute('src') || '';
          img.style.borderRadius = '8px';
          img.style.maxWidth = '100%';
          img.style.height = 'auto';
          if (src.startsWith('../')) {
            if (HAS_LOCAL_BANNER && (src.toLowerCase().includes('alpha') || src.toLowerCase().includes('beta') || src.toLowerCase().includes('release'))) {
              img.src = 'alpha_banner.jpg';
              img.style.borderRadius = '10px';
            } else {
              img.src = 'https://raw.githubusercontent.com/sergiomelas/xway48/master/' + src.slice(3);
              img.style.borderRadius = '10px';
            }
            img.onerror = function() { this.style.display = 'none'; };
          } else if (!src.startsWith('http://') && !src.startsWith('https://') && !src.startsWith('data:')) {
            /* Keep relative local extracted asset path (works 100% offline & online) with GitHub fallback */
            const fallbackUrl = 'https://raw.githubusercontent.com/sergiomelas/xway48/master/Documentation/' + src.replace(/^\.\//, '');
            img.onerror = function() {
              if (!this.dataset.triedFallback) {
                this.dataset.triedFallback = '1';
                this.src = fallbackUrl;
              } else {
                this.style.display = 'none';
              }
            };
          }
        });

        contentDiv.querySelectorAll('pre, code, .mermaid, kbd, tt').forEach(el => {
          el.classList.add('notranslate');
          el.setAttribute('translate', 'no');
        });

        document.querySelectorAll('h1, h2, h3, h4, h5, h6').forEach(h => {
          const raw = h.textContent.trim();
          const slug = slugify(raw);
          if (!h.id) h.id = slug;
          h.setAttribute('data-orig-slug', slug);
          const altSlug = slug.replace(/^[0-9]+-/, '');
          if (altSlug && altSlug !== slug) {
            const anchor = document.createElement('a');
            anchor.id = altSlug;
            h.parentNode.insertBefore(anchor, h);
          }
        });

        document.addEventListener('click', function(e) {
          const link = e.target.closest('a[href^="#"]');
          if (!link) return;
          const href = link.getAttribute('href');
          if (!href || href === '#') return;
          const targetId = href.substring(1);
          let target = document.getElementById(targetId);
          if (!target) {
            const normTarget = targetId.toLowerCase().replace(/[^a-z0-9]/g, '');
            for (const h of document.querySelectorAll('h1, h2, h3, h4, h5, h6')) {
              const origSlug = (h.getAttribute('data-orig-slug') || h.textContent).toLowerCase().replace(/[^a-z0-9]/g, '');
              if (origSlug.includes(normTarget) || normTarget.includes(origSlug)) {
                target = h;
                break;
              }
            }
          }
          if (target) {
            e.preventDefault();
            target.scrollIntoView({ behavior: 'smooth', block: 'start' });
            history.pushState(null, null, href);
          }
        });

        if (typeof mermaid !== 'undefined') {
          mermaid.run({ querySelector: '.mermaid' });
        }

        // Multi-Provider Auto-Translator (Google GTX + MyMemory + ZVO fallback)
        const textNodes = [];
        const walker = document.createTreeWalker(contentDiv, NodeFilter.SHOW_TEXT, {
          acceptNode: function(node) {
            if (!node.nodeValue || !node.nodeValue.trim()) return NodeFilter.FILTER_REJECT;
            const p = node.parentElement;
            if (!p || p.closest('pre, code, .mermaid, .notranslate, script, style, kbd, tt')) {
              return NodeFilter.FILTER_REJECT;
            }
            return NodeFilter.FILTER_ACCEPT;
          }
        });
        let n;
        while ((n = walker.nextNode())) {
          textNodes.push({ node: n, orig: n.nodeValue });
        }

        async function fetchWithTimeout(url, ms) {
          const ctrl = new AbortController();
          const id = setTimeout(() => ctrl.abort(), ms);
          try {
            const res = await fetch(url, { signal: ctrl.signal });
            if (!res.ok) throw new Error('HTTP ' + res.status);
            return await res.json();
          } finally {
            clearTimeout(id);
          }
        }

        async function translateBatchGoogle(batchText, targetLang) {
          const url = 'https://translate.googleapis.com/translate_a/single?client=gtx&sl=en&tl='
            + encodeURIComponent(targetLang) + '&dt=t&q=' + encodeURIComponent(batchText);
          const data = await fetchWithTimeout(url, 2800);
          if (!Array.isArray(data) || !Array.isArray(data[0])) throw new Error('Invalid GTX response');
          return data[0].map(part => part[0] || '').join('');
        }

        async function translateBatchMyMemory(batchText, targetLang) {
          const url = 'https://api.mymemory.translated.net/get?q='
            + encodeURIComponent(batchText) + '&langpair=en|' + encodeURIComponent(targetLang);
          const data = await fetchWithTimeout(url, 4500);
          if (!data || !data.responseData || !data.responseData.translatedText) {
            throw new Error('Invalid MyMemory response');
          }
          return data.responseData.translatedText;
        }

        async function translateChunk(lines, targetLang) {
          const joined = lines.join('\n');
          try {
            const out = await Promise.any([
              translateBatchGoogle(joined, targetLang),
              translateBatchMyMemory(joined, targetLang)
            ]);
            const split = out.split('\n');
            if (split.length === lines.length) return split;
          } catch (_) {}
          return null;
        }

        let activeTranslateToken = 0;
        async function applyGuideLanguage(targetLang) {
          const myToken = ++activeTranslateToken;
          const statusEl = document.getElementById('xw-trans-status');
          if (!targetLang || targetLang === 'en') {
            textNodes.forEach(item => { item.node.nodeValue = item.orig; });
            if (statusEl) statusEl.textContent = '🌐 Language:';
            return;
          }

          if (statusEl) statusEl.textContent = '⏳ Translating (' + targetLang + ')...';

          const SEP_CHARS = 420;
          let batchIndices = [];
          let batchLines = [];
          let curLen = 0;

          async function flushBatch() {
            if (batchIndices.length === 0 || myToken !== activeTranslateToken) return;
            const idxs = batchIndices;
            const lns = batchLines;
            batchIndices = [];
            batchLines = [];
            curLen = 0;
            const translated = await translateChunk(lns, targetLang);
            if (myToken !== activeTranslateToken) return;
            if (translated) {
              for (let i = 0; i < idxs.length; i++) {
                const origVal = textNodes[idxs[i]].orig;
                const lead = origVal.match(/^\s*/)[0];
                const trail = origVal.match(/\s*$/)[0];
                textNodes[idxs[i]].node.nodeValue = lead + translated[i].trim() + trail;
              }
            } else if (window.translate && typeof window.translate.execute === 'function') {
              try {
                const zvoMap = {
                  'zh-CN': 'chinese_simplified',
                  'it': 'italian',
                  'es': 'spanish',
                  'fr': 'french',
                  'pt': 'portuguese',
                  'ca': 'catalan',
                  'de': 'german',
                  'uk': 'ukrainian',
                  'ja': 'japanese'
                };
                if (zvoMap[targetLang]) {
                  window.translate.selectLanguageTag.show = false;
                  window.translate.changeLanguage(zvoMap[targetLang]);
                }
              } catch (_) {}
            }
          }

          for (let i = 0; i < textNodes.length; i++) {
            const clean = textNodes[i].orig.replace(/\s+/g, ' ').trim();
            if (!clean || /^[0-9.\-+/*=()[\]{}:;,\s]+$/.test(clean)) continue;
            if (curLen + clean.length > SEP_CHARS && batchLines.length > 0) {
              await flushBatch();
              if (myToken !== activeTranslateToken) return;
            }
            batchIndices.push(i);
            batchLines.push(clean);
            curLen += clean.length + 1;
          }
          await flushBatch();
          if (myToken === activeTranslateToken && statusEl) {
            statusEl.textContent = '🌐 Language (' + targetLang + '):';
          }
        }

        const langSel = document.getElementById('xw-lang-select');
        if (langSel) {
          if (INITIAL_LANG && !Array.from(langSel.options).some(o => o.value === INITIAL_LANG)) {
            const customOpt = document.createElement('option');
            customOpt.value = INITIAL_LANG;
            customOpt.textContent = INITIAL_LANG.toUpperCase();
            langSel.appendChild(customOpt);
          }
          langSel.value = INITIAL_LANG;
          langSel.addEventListener('change', function() {
            applyGuideLanguage(this.value);
          });
          if (INITIAL_LANG && INITIAL_LANG !== 'en') {
            applyGuideLanguage(INITIAL_LANG);
          }
        }
      } else {
        document.getElementById('content').innerHTML = '<div style="padding:15px; background:rgba(255,165,0,0.1); border:1px solid orange; border-radius:6px; margin-bottom:20px;"><strong>Notice:</strong> Offline mode active (CDN unreachable). Displaying raw documentation below.</div><pre style="white-space: pre-wrap; font-family: monospace;">' + escapeHtml(md) + '</pre>';
      }
    } catch (e) {
      document.getElementById('content').innerHTML = '<div style="color:red; padding:20px;">Error rendering guide: ' + e.message + '</div><pre style="white-space: pre-wrap; font-family: monospace;">' + escapeHtml(md) + '</pre>';
    }
  </script>
</body>
</html>
""");

            try {
                FileUtils.set_contents (html_path, builder.str);
                string uri = Filename.to_uri (html_path);
                if (!X48Hal.open_uri (uri)) {
                    throw new FileError.FAILED ("Failed to launch default browser");
                }
            } catch (Error e) {
                var dlg = new Gtk.MessageDialog (parent,
                                                 Gtk.DialogFlags.MODAL | Gtk.DialogFlags.DESTROY_WITH_PARENT,
                                                 Gtk.MessageType.ERROR,
                                                 Gtk.ButtonsType.CLOSE,
                                                 _("Unable to open User Guide: %s"), e.message);
                dlg.run ();
                dlg.destroy ();
            }
        }
    }
}
