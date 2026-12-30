import { readFile } from 'node:fs/promises';
import { existsSync } from 'node:fs';
import vm from 'node:vm';

const read = path => readFile(new URL(`../${path}`, import.meta.url), 'utf8');
const [html, storefront, catalogue, css, productsText] = await Promise.all([
  read('index.html'), read('script.js'), read('catalogue.js'), read('style.css'), read('data/products.json')
]);
const products = JSON.parse(productsText);
if (!Array.isArray(products.products)) throw new Error('products.json must contain a products array');
if (!html.includes('AVIDEZURI')) throw new Error('Brand title is missing');
if (!html.includes('href="style.css"') || !html.includes('src="script.js"') || !html.includes('src="catalogue.js"')) {
  throw new Error('A required stylesheet or script is not linked from index.html');
}
if (/LUMIÈRE|LUMIERE|NGN|₦|Nigeria/i.test(html + storefront + catalogue + productsText)) {
  throw new Error('Template brand or Nigeria demo currency content remains');
}
if (!html.includes('data-product-grid') || !html.includes('data-product-search') || !html.includes('data-product-dialog')) {
  throw new Error('Catalogue interface hooks are incomplete');
}
if (!existsSync(new URL('../docs/PRODUCT-CATALOGUE-SCHEMA.md', import.meta.url))) {
  throw new Error('Product data schema documentation is missing');
}
new vm.Script(storefront, { filename: 'script.js' });
new vm.Script(catalogue, { filename: 'catalogue.js' });
if (!css.includes('.product-grid') || !css.includes('.catalogue-empty')) {
  throw new Error('Catalogue styles are missing');
}
console.log('AVIDEZURI 3.0 static checks passed.');
console.log(`Product records: ${products.products.length}`);
