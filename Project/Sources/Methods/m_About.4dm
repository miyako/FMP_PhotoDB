// menu bar: About 現場写真管理
// Runs in the frontmost window's process (or idle process 1): open the
// window directly, never through CALL WORKER(1; …) -- see m_SiteList.
// Blocking here is safe: a modal About on top of the current form, or a
// modal About in idle process 1 (its menu loop keeps handling menus).

OpenWindow("About"; "現場写真管理 について"; New object(); True)
