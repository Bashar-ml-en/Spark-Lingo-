// Apply the saved theme before first paint to avoid a flash. Kept as a file
// (not inline) so the Content-Security-Policy can forbid inline scripts.
try {
  var t = (JSON.parse(localStorage.getItem('sparklingo:v2') || '{}').settings || {}).theme || 'system';
  if (t === 'dark' || (t === 'system' && matchMedia('(prefers-color-scheme: dark)').matches)) document.documentElement.dataset.theme = 'dark';
} catch (e) {}
