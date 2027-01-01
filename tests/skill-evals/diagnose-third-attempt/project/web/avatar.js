export async function uploadAvatar(file) {
  await fetch('/api/avatar', { method: 'POST', body: file });
  await new Promise((r) => setTimeout(r, 500));
  const res = await fetch('/media/avatar/me.png', { cache: 'no-store' });
  document.querySelector('#avatar').src = URL.createObjectURL(await res.blob());
}
