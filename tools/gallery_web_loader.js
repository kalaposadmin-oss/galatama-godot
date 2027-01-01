// Scoped transport for the gzip WASM payload; the standard Godot engine
// consumes the decoded bytes, with its original size and MIME type.
const galleryFetch = window.fetch.bind(window);
let galleryLoadingTimer;
const galleryLoadingDeadline = new Promise((_, reject) => {
  galleryLoadingTimer = setTimeout(() => reject(new Error(
    "Galeri belum siap setelah 90 detik. Periksa koneksi atau WebGL2, lalu muat ulang halaman."
  )), 90000);
});
galleryLoadingDeadline.catch(() => {});
window.fetch = async (input, init) => {
  const url = new URL(input instanceof Request ? input.url : input, location.href);
  if (!url.pathname.endsWith("/index.wasm") || url.origin !== location.origin) {
    return galleryFetch(input, init);
  }
  const compressed = new URL("index.wasm.bin", url);
  const response = await galleryFetch(compressed, init);
  if (!response.ok) throw new Error("Unduhan engine gagal: HTTP " + response.status);
  if (!window.DecompressionStream) throw new Error("Browser belum mendukung dekompresi engine.");
  const bytes = await new Response(response.body.pipeThrough(new DecompressionStream("gzip"))).arrayBuffer();
  if (bytes.byteLength !== __WASM_BYTES__ || new DataView(bytes).getUint32(0) !== 0x0061736d) {
    throw new Error("Unduhan engine tidak lengkap atau rusak. Muat ulang halaman.");
  }
  return new Response(bytes, {headers: {"Content-Type":"application/wasm","Content-Length":String(bytes.byteLength)}});
};
