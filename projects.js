// Loads projects from Supabase (when configured) and replaces the built-in cards.
// If anything fails, the cards already written in index.html stay on the page.
(function () {
    var cfg = window.PORTFOLIO_CONFIG || {};
    if (!cfg.SUPABASE_URL || !cfg.SUPABASE_ANON_KEY) return;
    var grid = document.querySelector('.projects-grid');
    if (!grid) return;

    function el(tag, cls, text) {
        var e = document.createElement(tag);
        if (cls) e.className = cls;
        if (text !== undefined) e.textContent = text;
        return e;
    }
    function safeUrl(u) {
        return /^https?:\/\//i.test(u || '') ? u : '';
    }
    function link(href, iconCls, label) {
        var a = el('a');
        a.href = href; a.target = '_blank'; a.rel = 'noopener';
        var i = el('i', iconCls);
        a.appendChild(i); a.appendChild(document.createTextNode(' ' + label));
        return a;
    }
    function card(p) {
        var c = el('div', 'project-card reveal');
        var imgBox = el('div', 'project-image');
        var img = el('img'); img.src = p.image_url || ''; img.alt = p.title;
        var live = safeUrl(p.live_url);
        if (live) {
            var a = el('a'); a.href = live; a.target = '_blank'; a.rel = 'noopener';
            a.appendChild(img); imgBox.appendChild(a);
        } else { imgBox.appendChild(img); }
        var ov = el('div', 'overlay-icon'); ov.appendChild(el('i', 'fas fa-arrow-up-right-from-square'));
        imgBox.appendChild(ov);
        var body = el('div', 'project-content');
        body.appendChild(el('h3', '', p.title));
        body.appendChild(el('p', '', p.description || ''));
        var tags = el('div', 'project-tags');
        (p.tags || []).forEach(function (t) { tags.appendChild(el('span', 'project-tag', t)); });
        body.appendChild(tags);
        var links = el('div', 'project-links');
        if (live) links.appendChild(link(live, 'fas fa-external-link-alt', 'Live Demo'));
        var l2 = safeUrl(p.link2_url);
        if (l2) links.appendChild(link(l2, 'fas fa-link', p.link2_label || 'More'));
        body.appendChild(links);
        c.appendChild(imgBox); c.appendChild(body);
        return c;
    }

    fetch(cfg.SUPABASE_URL.replace(/\/$/, '') + '/rest/v1/projects?select=*&order=position.asc', {
        headers: { apikey: cfg.SUPABASE_ANON_KEY, Authorization: 'Bearer ' + cfg.SUPABASE_ANON_KEY }
    })
    .then(function (r) { if (!r.ok) throw new Error(r.status); return r.json(); })
    .then(function (rows) {
        if (!Array.isArray(rows) || !rows.length) return;
        grid.textContent = '';
        rows.forEach(function (p) {
            var c = card(p);
            grid.appendChild(c);
            if (typeof revealObserver !== 'undefined') revealObserver.observe(c);
            else c.classList.add('active');
        });
    })
    .catch(function () { /* keep the built-in cards */ });
})();
