/**
 * What the host does with an address no file answers (Cloudflare). Files, and pages opened in a browser, are answered
 * without this code, so they are as quick as before and cost nothing. What is left:
 * - a chat app reading a game's address gets the page with that game's own link preview (share/preview.mjs);
 * - a missing file under /assets/ is a 404 that nobody may keep (2026-12-22). The single-page rule used to answer it
 *   with index.html, and with that folder's one-year cache: a reader who opened the site in the seconds a new version
 *   was spreading kept a page in a script's place, and a blank site, for as long as the browser held on to it.
 */
import { gameIdOf, isPreviewFetcher, previewPage } from '../share/preview.mjs'

const ASSETS = /^\/(v\/[^/]+\/)?assets\//

export default {
  async fetch(request, env) {
    const url = new URL(request.url)
    if (ASSETS.test(url.pathname)) {
      return new Response('Not found', { status: 404, headers: { 'Content-Type': 'text/plain; charset=utf-8', 'Cache-Control': 'no-store', 'X-Content-Type-Options': 'nosniff' } })
    }
    const page = await env.ASSETS.fetch(request)
    if (request.method !== 'GET' || !gameIdOf(url) || !isPreviewFetcher(request.headers.get('User-Agent'))) return page
    const db = await env.ASSETS.fetch(new URL('/version.json', url)).then((r) => r.json()).then((v) => v.supabase, () => null)
    const headers = new Headers(page.headers)
    headers.delete('ETag')
    headers.set('Cache-Control', 'no-store')
    return new Response(await previewPage(await page.text(), url, db), { status: page.status, headers })
  },
}
