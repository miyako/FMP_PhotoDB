#DECLARE($params : Object) -> $out : Text
// smoke test: menu item methods called the way a menu click calls them --
// directly, in the current process, with no window open yet. They must open
// their windows without any CALL WORKER hop (that hop deadlocks behind a
// displayed dialog and never runs from idle process 1). DIALOG(...; *)
// returns at once, so this method ends with both windows open.

m_SiteList
m_PhotoList

ARRAY LONGINT($wins; 0)
WINDOW LIST($wins)
LOG EVENT(Into system standard outputs; "menuSmoke done, windows="+String(Size of array($wins)))
