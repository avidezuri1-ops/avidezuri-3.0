(() => {
  const grid = document.querySelector('[data-product-grid]');
  if (!grid) return;
  const search = document.querySelector('[data-product-search]');
  const category = document.querySelector('[data-product-category]');
  const status = document.querySelector('[data-catalogue-status]');
  let products = [];

  const escapeHtml = value => String(value ?? '').replace(/[&<>"']/g, char => ({
    '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;'
  }[char]));

  function render() {
    if (category) {
      const current = category.value || 'all';
      const categories = [...new Set(products.filter(item => item.active !== false).map(item => item.category).filter(Boolean))].sort();
      category.innerHTML = '<option value="all">All fragrances</option>' + categories.map(value => `<option value="${escapeHtml(value)}">${escapeHtml(value)}</option>`).join('');
      category.value = categories.includes(current) ? current : 'all';
    }
    const term = (search?.value || '').trim().toLowerCase();
    const selectedCategory = category?.value || 'all';
    const visible = products.filter(product => {
      const matchesTerm = [product.name, product.description, product.category, ...(product.notes || [])]
        .filter(Boolean).join(' ').toLowerCase().includes(term);
      const matchesCategory = selectedCategory === 'all' || product.category === selectedCategory;
      return matchesTerm && matchesCategory && product.active !== false;
    });

    grid.innerHTML = visible.length ? visible.map(product => {
      const image = product.image ? `<img src="${escapeHtml(product.image)}" alt="${escapeHtml(product.name)}" loading="lazy">` : '<div class="product-image-placeholder" aria-hidden="true">AVIDEZURI</div>';
      const price = Number.isFinite(product.price) ? `<span class="product-price">Rs. ${product.price.toLocaleString('en-PK')}</span>` : '';
      return `<article class="product-card">
        <div class="product-card-image">${image}</div>
        <div class="product-card-copy"><p class="eyebrow">${escapeHtml(product.category || 'FRAGRANCE')}</p>
        <h3>${escapeHtml(product.name)}</h3><p>${escapeHtml(product.description || '')}</p>
        <div class="product-card-bottom">${price}<button type="button" class="product-detail-button" data-product-id="${escapeHtml(product.id)}">Discover <span>↗</span></button></div></div>
      </article>`;
    }).join('') : '<div class="catalogue-empty"><span class="empty-mark">✳</span><h3>A considered collection is coming.</h3><p>Our fragrance catalogue is being curated. Please check back soon.</p></div>';

    if (status) status.textContent = products.length ? `${visible.length} fragrance${visible.length === 1 ? '' : 's'}` : 'Collection in preparation';
  }

  async function load() {
    try {
      const response = await fetch('data/products.json', { headers: { Accept: 'application/json' } });
      if (!response.ok) throw new Error('Catalogue unavailable');
      const payload = await response.json();
      products = Array.isArray(payload.products) ? payload.products : [];
    } catch {
      products = [];
      if (status) status.textContent = 'Catalogue temporarily unavailable';
    }
    render();
  }

  search?.addEventListener('input', render);
  category?.addEventListener('change', render);
  grid.addEventListener('click', event => {
    const button = event.target.closest('[data-product-id]');
    if (!button) return;
    const product = products.find(item => String(item.id) === button.dataset.productId);
    if (!product) return;
    const dialog = document.querySelector('[data-product-dialog]');
    if (!dialog) return;
    const title = dialog.querySelector('[data-dialog-title]');
    const description = dialog.querySelector('[data-dialog-description]');
    const notes = dialog.querySelector('[data-dialog-notes]');
    if (title) title.textContent = product.name || 'Fragrance';
    if (description) description.textContent = product.description || '';
    if (notes) notes.textContent = Array.isArray(product.notes) ? product.notes.join(' · ') : '';
    if (typeof dialog.showModal === 'function') dialog.showModal();
  });
  document.querySelector('[data-dialog-close]')?.addEventListener('click', () => document.querySelector('[data-product-dialog]')?.close());
  load();
})();
