// menu bar: 写真一覧
// Runs in the frontmost window's process (or idle process 1): open the
// window directly, never through CALL WORKER(1; …) -- see m_SiteList.

OpenWindow("PhotoList"; "写真一覧"; New object(); False)
