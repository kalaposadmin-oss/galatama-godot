// Godot 4.8 preview: no independent PCK request or persistent user filesystem.
async function startArena() {
  const label = document.getElementById("arena-stage");
  const progress = document.getElementById("status-progress");
  progress.removeAttribute("value");
  label.textContent = "Memeriksa paket arena…";
  const packed = document.getElementById("arena-data");
  const decoded = atob(packed.textContent.trim());
  packed.remove();
  if (decoded.length !== GODOT_CONFIG.fileSizes["index.pck"] || decoded.slice(0,4) !== "GDPC") {
    throw new Error("Paket arena tidak lengkap. Muat ulang halaman.");
  }
  const bytes = new Uint8Array(decoded.length);
  for (let i = 0; i < bytes.length; i++) bytes[i] = decoded.charCodeAt(i);
  label.textContent = "Mengunduh engine Godot…";
  await engine.preloadFile(bytes, "index.pck");
  await engine.init("index");
  label.textContent = "Menyiapkan 30 lapak…";
  await engine.start({args:["--main-pack", "index.pck"]});
}
