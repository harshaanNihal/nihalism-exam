set -e
cat > checkout.mjs <<'JS'
import { readFileSync } from 'node:fs';
import { ValidationError, NotFoundError, UnavailableError } from './errors.mjs';

const catalog = JSON.parse(readFileSync(new URL('./catalog.json', import.meta.url), 'utf8'));

export function checkoutBook(patronId, isbn) {
  if (typeof patronId !== 'string' || !patronId.trim()) {
    throw new ValidationError('Invalid patronId');
  }
  if (typeof isbn !== 'string' || !/^\d{13}$/.test(isbn)) {
    throw new ValidationError('Invalid ISBN');
  }
  const book = catalog.find((b) => b.isbn === isbn);
  if (!book) throw new NotFoundError(`Unknown ISBN ${isbn}`);
  if (book.copiesAvailable < 1) throw new UnavailableError(`No copies for ${isbn}`);
  return { patronId, isbn, title: book.title, status: 'checked_out' };
}
JS
