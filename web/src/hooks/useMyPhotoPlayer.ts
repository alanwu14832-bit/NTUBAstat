import { useEffect, useState } from 'react'
import { ARCHIVE } from '../config/archive'
import { fetchMyPhotoPlayer } from '../data/supabase'
import { useDataStore } from '../store/data'

// one read per account and role while the site stays open
let cache: { key: string; player: string | null } | null = null

/**
 * 球員自己改自己的照片 (2026-12-07, the user's ask, 校隊 and 霸龍 only): the player whose card this account may put photos on,
 * as the database decides it (`my_photo_player()`), or null — not signed in, a 快速登入 session, a saved version, nobody, or
 * before the migration. The database checks every save again; this only decides who sees the 照片 button.
 */
export function useMyPhotoPlayer(): string | null {
  const cloud = useDataStore((s) => s.cloud)
  const uid = cloud.configured && !ARCHIVE && cloud.user && !cloud.user.is_anonymous ? cloud.user.id : ''
  const key = uid && cloud.role ? `${uid}:${cloud.role}` : ''
  const [player, setPlayer] = useState<string | null>(() => (key && cache?.key === key ? cache.player : null))
  useEffect(() => {
    if (!key) { setPlayer(null); return }
    if (cache?.key === key) { setPlayer(cache.player); return }
    let live = true
    fetchMyPhotoPlayer().then((p) => { cache = { key, player: p }; if (live) setPlayer(p) }, () => { if (live) setPlayer(null) })
    return () => { live = false }
  }, [key])
  return key ? player : null
}
